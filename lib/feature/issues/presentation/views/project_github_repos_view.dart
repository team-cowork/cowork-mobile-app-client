import 'dart:async';

import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/network/http_error_message.dart';
import '../../../../shared/utils/external_url.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../../channel/data/repositories/channel_repository.dart';
import '../../../channel/domain/channel.dart';
import '../../../channel/domain/enums/channel_type.dart';
import '../../../team/data/repositories/team_github_repository.dart';
import '../../data/model/responses/github_repo_summary_response.dart';
import '../../data/model/responses/project_github_repo_response.dart';
import '../../data/model/responses/project_response.dart';
import '../../data/repositories/github_repo_repository.dart';
import '../blocs/project_github_repos/project_github_repos_bloc.dart';

/// 프로젝트 하나의 GitHub 저장소 화면. 저장소를 연결·해제하고 알림 채널을 정한다.
///
/// 연결할 저장소는 팀에 설치한 GitHub App 이 볼 수 있는 조직 저장소에서 고른다.
/// 팀에 App 이 없으면 연결 시트에서 바로 설치 페이지를 열고, 앱으로 돌아오면 목록을
/// 다시 읽어 설치가 끝났는지 확인한다.
class ProjectGithubReposView extends StatelessWidget {
  const ProjectGithubReposView({
    required this.project,
    this.openUrl = launchExternally,
    super.key,
  });

  final ProjectResponse project;

  /// 테스트에서 브라우저 대신 연 주소를 받게 바꾼다.
  final UrlOpener openUrl;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<ProjectGithubReposBloc, ProjectGithubReposData>(
      create: (context) => ProjectGithubReposBloc(
        project: project,
        repos: context.read<GithubRepoRepository>(),
        channels: context.read<ChannelRepository>(),
      )..add(const ProjectGithubReposEvent.requested()),
      errorTitle: '저장소를 불러오지 못했어요',
      onRetry: (context) => context.read<ProjectGithubReposBloc>().add(
        const ProjectGithubReposEvent.requested(),
      ),
      builder: (context, data) => _Notices(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsHeader(title: project.name, onBack: () => context.pop()),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s8,
                    AppSpacing.s16,
                    AppSpacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [
                      if (data.repos.isEmpty)
                        const CoworkEmptyState(
                          icon: Icons.link_off,
                          title: '연결된 저장소가 없어요',
                          description: '저장소를 연결하면 이슈 탭에서 이슈를 볼 수 있어요.',
                        )
                      else
                        SettingsSection(
                          title: '연결된 저장소',
                          children: [
                            for (final repo in data.repos)
                              SettingsTile(
                                label: fullNameOf(repo.githubRepoUrl),
                                trailing: SettingsTrailingValue(
                                  value: _channelLabel(repo, data.channels),
                                ),
                                onTap: data.busy
                                    ? null
                                    : () => _openRepo(context, repo, data),
                              ),
                          ],
                        ),
                      CoworkButton(
                        label: data.busy ? '처리하는 중…' : '저장소 연결',
                        size: CoworkButtonSize.medium,
                        enabled: !data.busy,
                        onPressed: () => _connect(context, data),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 저장소 행에 보일 알림 채널. 채널 목록에 없으면(볼 수 없는 채널 등) 켜져 있다고만 알린다.
  static String _channelLabel(
    ProjectGithubRepoResponse repo,
    List<Channel> channels,
  ) {
    final channelId = repo.githubWebhookChannelId;
    if (channelId == null) return '알림 꺼짐';
    for (final channel in channels) {
      if (channel.id == '$channelId') return '# ${channel.name}';
    }
    return '알림 켜짐';
  }

  Future<void> _openRepo(
    BuildContext context,
    ProjectGithubRepoResponse repo,
    ProjectGithubReposData data,
  ) async {
    final bloc = context.read<ProjectGithubReposBloc>();
    final action = await _RepoActionSheet.show(
      context,
      title: fullNameOf(repo.githubRepoUrl),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _RepoAction.webhookChannel:
        final choice = await _WebhookChannelSheet.show(
          context,
          channels: data.channels,
          selected: repo.githubWebhookChannelId,
        );
        if (choice == null ||
            bloc.isClosed ||
            choice.channelId == repo.githubWebhookChannelId) {
          return;
        }
        bloc.add(
          ProjectGithubReposEvent.webhookChannelChanged(
            repo.id,
            choice.channelId,
          ),
        );
      case _RepoAction.disconnect:
        final confirmed = await CoworkDialog.show(
          context,
          title: '저장소 연결을 해제할까요?',
          message:
              '"${fullNameOf(repo.githubRepoUrl)}" 의 이슈와 GitHub 알림을 이 프로젝트에서 더 이상 볼 수 없어요.',
          confirmLabel: '해제',
          cancelLabel: '취소',
          confirmColor: CoworkButtonColor.danger,
        );
        if (confirmed == true && !bloc.isClosed) {
          bloc.add(ProjectGithubReposEvent.disconnected(repo.id));
        }
    }
  }

  Future<void> _connect(
    BuildContext context,
    ProjectGithubReposData data,
  ) async {
    final bloc = context.read<ProjectGithubReposBloc>();
    final url = await _ConnectRepoSheet.show(
      context,
      project: project,
      linkedUrls: [for (final repo in data.repos) repo.githubRepoUrl],
      openUrl: openUrl,
    );
    if (url != null && !bloc.isClosed) {
      bloc.add(ProjectGithubReposEvent.connected(url));
    }
  }
}

/// 저장소 주소의 `owner/repo`. 모양이 다르면 주소를 그대로 돌려준다.
@visibleForTesting
String fullNameOf(String githubRepoUrl) {
  final segments = [
    for (final segment in Uri.tryParse(githubRepoUrl)?.pathSegments ?? [])
      if (segment.isNotEmpty) segment,
  ];
  if (segments.length < 2) return githubRepoUrl;
  final repo = segments[1].endsWith('.git')
      ? segments[1].substring(0, segments[1].length - 4)
      : segments[1];
  return '${segments[0]}/$repo';
}

/// Bloc 의 결과 문구를 SnackBar 로 띄운다.
class _Notices extends StatefulWidget {
  const _Notices({required this.child});

  final Widget child;

  @override
  State<_Notices> createState() => _NoticesState();
}

class _NoticesState extends State<_Notices> {
  StreamSubscription<String>? _notices;

  @override
  void initState() {
    super.initState();
    _notices = context.read<ProjectGithubReposBloc>().notices.listen(_show);
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _notices?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

enum _RepoAction { webhookChannel, disconnect }

/// 연결된 저장소를 눌렀을 때 고르는 동작.
class _RepoActionSheet extends StatelessWidget {
  const _RepoActionSheet({required this.title});

  final String title;

  static Future<_RepoAction?> show(
    BuildContext context, {
    required String title,
  }) => showModalBottomSheet<_RepoAction>(
    context: context,
    backgroundColor: AppColors.neutral800,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _RepoActionSheet(title: title),
  );

  @override
  Widget build(BuildContext context) {
    return _SheetBody(
      title: title,
      children: [
        _SheetOption(
          label: '알림 채널',
          onTap: () => Navigator.of(context).pop(_RepoAction.webhookChannel),
        ),
        _SheetOption(
          label: '연결 해제',
          destructive: true,
          onTap: () => Navigator.of(context).pop(_RepoAction.disconnect),
        ),
      ],
    );
  }
}

/// 알림 채널 시트가 돌려주는 선택. [channelId] 가 null 이면 `알림 끄기` 를 골랐다는
/// 뜻이라, 시트를 그냥 닫은 경우(결과 자체가 null)와 구분한다.
typedef _ChannelChoice = ({int? channelId});

/// GitHub 알림을 받을 프로젝트 채널을 고르는 시트.
class _WebhookChannelSheet extends StatelessWidget {
  const _WebhookChannelSheet({required this.channels, required this.selected});

  final List<Channel> channels;
  final int? selected;

  static Future<_ChannelChoice?> show(
    BuildContext context, {
    required List<Channel> channels,
    required int? selected,
  }) => showModalBottomSheet<_ChannelChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.neutral800,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) =>
        _WebhookChannelSheet(channels: channels, selected: selected),
  );

  @override
  Widget build(BuildContext context) {
    return _SheetBody(
      title: '알림 채널',
      description: '이 저장소의 GitHub 알림을 받을 채널을 골라 주세요. 이 프로젝트의 채널만 고를 수 있어요.',
      children: [
        if (channels.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: Text(
              '알림을 받을 수 있는 채널이 없어요.',
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
          ),
        for (final channel in channels)
          if (int.tryParse(channel.id) case final channelId?)
            _SheetOption(
              label: channel.type == ChannelType.webhook
                  ? '# ${channel.name} · 웹훅'
                  : '# ${channel.name}',
              checked: channelId == selected,
              onTap: () => Navigator.of(context).pop((channelId: channelId)),
            ),
        if (selected != null)
          _SheetOption(
            label: '알림 끄기',
            destructive: true,
            onTap: () => Navigator.of(context).pop((channelId: null)),
          ),
      ],
    );
  }
}

/// 연결할 저장소를 읽는 [CommandBloc]. 결과가 null 이면 팀에 GitHub App 이 없다.
typedef _InstalledRepos = CommandBloc<void, List<GithubRepoSummaryResponse>?>;

/// 연결할 저장소를 고르는 시트. 고른 저장소 주소를 돌려준다.
///
/// 팀에 GitHub App 이 없으면 설치 페이지를 연다. 설치는 브라우저에서 끝나고 앱으로 돌아오는
/// 딥링크가 없어, 앱이 다시 앞으로 오면 목록을 다시 읽는다. 서버가 설치를 반영하기까지
/// 잠시 걸릴 수 있어 직접 다시 확인할 수도 있게 둔다.
class _ConnectRepoSheet extends StatefulWidget {
  const _ConnectRepoSheet({
    required this.project,
    required this.linkedUrls,
    required this.openUrl,
    required this.fetchInstallUrl,
  });

  final ProjectResponse project;

  /// 이미 연결된 저장소 주소. 목록에서 `연결됨` 으로 잠근다.
  final List<String> linkedUrls;

  final UrlOpener openUrl;

  /// 팀의 GitHub App 설치 페이지 주소를 받아 온다.
  final Future<Uri> Function(int teamId) fetchInstallUrl;

  static Future<String?> show(
    BuildContext context, {
    required ProjectResponse project,
    required List<String> linkedUrls,
    required UrlOpener openUrl,
  }) {
    final repos = context.read<GithubRepoRepository>();
    final github = context.read<TeamGithubRepository>();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.neutral800,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider(
        create: (_) => _InstalledRepos(
          (_) => repos.fetchInstalledRepos(project.id),
          tag: 'GithubRepo',
        )..add(const CommandEvent<void>.run(null)),
        child: _ConnectRepoSheet(
          project: project,
          linkedUrls: linkedUrls,
          openUrl: openUrl,
          fetchInstallUrl: github.fetchInstallUrl,
        ),
      ),
    );
  }

  @override
  State<_ConnectRepoSheet> createState() => _ConnectRepoSheetState();
}

class _ConnectRepoSheetState extends State<_ConnectRepoSheet> {
  late final AppLifecycleListener _lifecycle;
  String _query = '';
  bool _installing = false;
  String? _installError;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reloadIfNotReady);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// 설치하러 나갔다 돌아왔을 수 있다. 목록을 이미 읽었으면 그대로 둔다.
  void _reloadIfNotReady() {
    final bloc = context.read<_InstalledRepos>();
    if (bloc.state case AsyncSuccess(data: List<GithubRepoSummaryResponse>())) {
      return;
    }
    _reload();
  }

  void _reload() =>
      context.read<_InstalledRepos>().add(const CommandEvent<void>.run(null));

  Future<void> _install(int teamId) async {
    setState(() {
      _installing = true;
      _installError = null;
    });
    String? error;
    try {
      if (!await widget.openUrl(await widget.fetchInstallUrl(teamId))) {
        error = '브라우저를 열지 못했어요.';
      }
    } catch (e, s) {
      Logger.e(
        'GitHub App 설치 주소 조회 실패',
        tag: 'GithubRepo',
        error: e,
        stackTrace: s,
      );
      error = failureMessageOf(e) ?? 'GitHub App 설치 주소를 불러오지 못했어요.';
    }
    if (!mounted) return;
    setState(() {
      _installing = false;
      _installError = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 키보드가 올라오면 시트를 그만큼 올리고, 남은 높이 안에 맞춘다.
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final room = media.size.height - keyboard - media.viewPadding.top;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: room < media.size.height * 0.75
            ? room
            : media.size.height * 0.75,
        child:
            BlocBuilder<
              _InstalledRepos,
              AsyncState<List<GithubRepoSummaryResponse>?>
            >(
              builder: (context, state) => _SheetBody(
                title: '저장소 연결',
                expand: true,
                children: [
                  switch (state) {
                    AsyncSuccess(
                      data: final List<GithubRepoSummaryResponse> repos,
                    ) =>
                      Expanded(child: _repoList(repos)),
                    AsyncSuccess() => _notInstalled(),
                    AsyncFailure(:final message) => _Message(
                      title: '저장소를 불러오지 못했어요',
                      description: message ?? '잠시 후 다시 시도해 주세요.',
                      action: CoworkButton(
                        label: '다시 시도',
                        size: CoworkButtonSize.medium,
                        onPressed: _reload,
                      ),
                    ),
                    _ => const Expanded(child: CoworkLoadingPane()),
                  },
                ],
              ),
            ),
      ),
    );
  }

  Widget _notInstalled() {
    final teamId = widget.project.teamId;
    return _Message(
      title: '팀에 GitHub App 이 설치되어 있지 않아요',
      description: [
        '저장소를 연결하려면 먼저 팀의 GitHub 조직에 App 을 설치해 주세요. '
            '설치를 마치고 앱으로 돌아오면 목록을 다시 불러와요.',
        ?_installError,
      ].join('\n'),
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          if (teamId != null)
            CoworkButton(
              label: _installing ? '설치 페이지를 여는 중…' : 'GitHub App 설치',
              size: CoworkButtonSize.medium,
              enabled: !_installing,
              onPressed: () => _install(teamId),
            ),
          CoworkButton(
            label: '다시 확인',
            size: CoworkButtonSize.medium,
            variant: CoworkButtonVariant.weak,
            color: CoworkButtonColor.neutral,
            onPressed: _reload,
          ),
        ],
      ),
    );
  }

  Widget _repoList(List<GithubRepoSummaryResponse> repos) {
    final query = _query.trim().toLowerCase();
    final filtered = [
      for (final repo in repos)
        if (repo.fullName.toLowerCase().contains(query)) repo,
    ];
    final linked = {
      for (final url in widget.linkedUrls) fullNameOf(url).toLowerCase(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CoworkTextField(
          hintText: '저장소 이름으로 검색',
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.s8),
        Expanded(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s16),
                  child: Text(
                    repos.isEmpty ? '연결할 수 있는 저장소가 없어요.' : '검색 결과가 없어요.',
                    textAlign: TextAlign.center,
                    style: AppFont.subtextM.copyWith(
                      color: AppColors.neutral300,
                    ),
                  ),
                )
              : ListView(
                  children: [
                    for (final repo in filtered)
                      linked.contains(repo.fullName.toLowerCase())
                          ? _SheetOption(
                              label: repo.fullName,
                              trailingText: '연결됨',
                            )
                          : _SheetOption(
                              label: repo.fullName,
                              trailingText: repo.isPrivate ? '비공개' : null,
                              onTap: () =>
                                  Navigator.of(context).pop(repo.htmlUrl),
                            ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// 시트 공통 틀. 제목과 선택적 설명 아래에 [children] 을 쌓는다.
///
/// [expand] 가 true 면 높이가 정해진 부모를 채운다. 목록이 긴 시트가 쓴다.
class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.title,
    required this.children,
    this.description,
    this.expand = false,
  });

  final String title;
  final String? description;
  final List<Widget> children;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
          child: Text(
            title,
            style: AppFont.labelM.copyWith(color: AppColors.darkOnSurface),
          ),
        ),
        if (description != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Text(
              description!,
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
          ),
        ...children,
      ],
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s16,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: expand ? column : SingleChildScrollView(child: column),
      ),
    );
  }
}

/// 시트의 한 줄. [onTap] 이 없으면 눌리지 않는다.
class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    this.onTap,
    this.checked = false,
    this.destructive = false,
    this.trailingText,
  });

  final String label;
  final VoidCallback? onTap;
  final bool checked;
  final bool destructive;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppFont.subtextL.copyWith(
                color: destructive
                    ? AppColors.red400
                    : onTap == null
                    ? AppColors.neutral300
                    : AppColors.darkOnSurface,
              ),
            ),
          ),
          if (trailingText != null)
            Text(
              trailingText!,
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
          if (checked)
            const Icon(Icons.check, size: 18, color: AppColors.red400),
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// 시트 가운데에 보이는 안내와 버튼.
class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.description,
    required this.action,
  });

  final String title;
  final String description;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    // 높이가 정해진 시트 안에 놓인다. 큰 글꼴·가로 화면에서도 넘치지 않게 스크롤한다.
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: AppSpacing.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Text(
              title,
              style: AppFont.subtextL.copyWith(color: AppColors.darkOnSurface),
            ),
            Text(
              description,
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
            const SizedBox(height: AppSpacing.s8),
            action,
          ],
        ),
      ),
    );
  }
}
