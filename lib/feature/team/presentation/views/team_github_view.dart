import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/utils/external_url.dart';
import '../../../../shared/widgets/base_scaffold.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../data/repositories/team_github_repository.dart';
import '../widgets/team_action_dialog.dart';

/// 설치 페이지 주소를 받아 오는 [CommandBloc].
typedef _InstallUrl = CommandBloc<void, Uri>;

/// 팀 설정 `GitHub` 화면. 팀 GitHub App 을 설치하거나 연동을 끊는다.
///
/// 설치는 외부 브라우저의 GitHub 페이지에서 이어지고, 서버가 콜백을 받아 팀에 반영한다.
/// 서버에 팀의 설치 상태를 읽는 API 가 없어 이 화면은 상태를 보여 주지 않는다. 설치가
/// 끝났는지는 이슈 탭 `저장소 관리` 의 저장소 연결 시트가 앱으로 돌아올 때 다시 읽어
/// 확인한다. 설치·해제 권한(`manage_github`)은 서버가 확인하고, 없으면 사유를 알린다.
class TeamGithubView extends StatelessWidget {
  const TeamGithubView({
    required this.teamId,
    this.openUrl = launchExternally,
    super.key,
  });

  final int teamId;

  /// 테스트에서 브라우저 대신 연 주소를 받게 바꾼다.
  final UrlOpener openUrl;

  @override
  Widget build(BuildContext context) {
    final github = context.read<TeamGithubRepository>();
    return BlocProvider(
      create: (_) =>
          _InstallUrl((_) => github.fetchInstallUrl(teamId), tag: 'TeamGithub'),
      child: BaseScaffold(
        body: BlocConsumer<_InstallUrl, AsyncState<Uri>>(
          listener: (context, state) async {
            switch (state) {
              case AsyncSuccess(:final data):
                final bool opened;
                try {
                  opened = await openUrl(data);
                } catch (e, s) {
                  Logger.e(
                    '설치 페이지 열기 실패',
                    tag: 'TeamGithub',
                    error: e,
                    stackTrace: s,
                  );
                  if (context.mounted) _showSnackBar(context, '브라우저를 열지 못했어요.');
                  return;
                }
                if (!opened && context.mounted) {
                  _showSnackBar(context, '브라우저를 열지 못했어요.');
                }
              case AsyncFailure(:final message):
                _showSnackBar(
                  context,
                  message ?? 'GitHub App 설치 주소를 불러오지 못했어요.',
                );
              default:
            }
          },
          builder: (context, state) => SafeArea(
            child: Column(
              children: [
                SettingsHeader(title: 'GitHub', onBack: () => context.pop()),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s8,
                      AppSpacing.s16,
                      AppSpacing.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20,
                      children: [
                        Text(
                          '팀의 GitHub 조직에 GitHub App 을 설치하면 프로젝트에 저장소를 '
                          '연결하고 이슈와 알림을 쓸 수 있어요.',
                          style: AppFont.subtextM.copyWith(
                            color: AppColors.neutral300,
                          ),
                        ),
                        SettingsSection(
                          title: 'GitHub App',
                          children: [
                            SettingsTile(
                              label: 'GitHub App 설치',
                              trailing: state is AsyncLoading
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.neutral300,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.open_in_new,
                                      size: 18,
                                      color: AppColors.neutral300,
                                    ),
                              onTap: state is AsyncLoading
                                  ? null
                                  : () => context.read<_InstallUrl>().add(
                                      const CommandEvent<void>.run(null),
                                    ),
                            ),
                            SettingsTile(
                              label: '연동 해제',
                              destructive: true,
                              onTap: () => _disconnect(context, github),
                            ),
                          ],
                        ),
                        Text(
                          '설치는 브라우저에서 이어져요. 끝나면 앱으로 돌아와 이슈 탭의 '
                          '저장소 관리에서 저장소를 연결해 주세요.\n'
                          '설치와 연동 해제는 GitHub 관리 권한이 있는 멤버만 할 수 있어요.',
                          style: AppFont.subtextS.copyWith(
                            color: AppColors.neutral300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _disconnect(
    BuildContext context,
    TeamGithubRepository github,
  ) async {
    final done = await TeamActionDialog.show(
      context,
      title: 'GitHub 연동을 해제할까요?',
      message: '팀 프로젝트에서 GitHub 저장소와 이슈를 더 이상 쓸 수 없어요.',
      confirmLabel: '해제',
      runningLabel: '해제하는 중…',
      failureTitle: 'GitHub 연동을 해제하지 못했어요.',
      action: () => github.disconnect(teamId),
    );
    if (done && context.mounted) _showSnackBar(context, 'GitHub 연동을 해제했어요.');
  }

  static void _showSnackBar(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
}
