import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../channel/data/repositories/channel_repository.dart';
import '../../../../channel/domain/channel.dart';
import '../../../../channel/domain/enums/channel_type.dart';
import '../../../data/model/responses/project_github_repo_response.dart';
import '../../../data/model/responses/project_response.dart';
import '../../../data/repositories/github_repo_repository.dart';

part 'project_github_repos_event.dart';
part 'project_github_repos_state.dart';

/// 프로젝트 하나의 연결된 GitHub 저장소와 알림 채널을 관리하는 Bloc.
///
/// 알림 채널 후보는 이 프로젝트에 속한 채널이다. 팀 채널 목록에서 골라 웹훅 채널을
/// 앞에 둔다. 연결·해제·알림 채널 변경은 한 번에 하나만 보낸다. 끝나면 목록에 바로
/// 반영하고, 결과 문구는 [notices] 로 한 번만 알린다.
class ProjectGithubReposBloc
    extends Bloc<ProjectGithubReposEvent, ProjectGithubReposState> {
  ProjectGithubReposBloc({
    required this.project,
    required GithubRepoRepository repos,
    required ChannelRepository channels,
  }) : _repos = repos,
       _channels = channels,
       super(const ProjectGithubReposState.initial()) {
    on<ProjectGithubReposRequested>(_onLoad);
    on<GithubRepoConnected>(_onConnect);
    on<GithubRepoDisconnected>(_onDisconnect);
    on<GithubWebhookChannelChanged>(_onWebhookChannel);
  }

  final ProjectResponse project;
  final GithubRepoRepository _repos;
  final ChannelRepository _channels;

  final _notices = StreamController<String>.broadcast();

  /// 요청 결과를 한 번만 알릴 문구. 화면이 SnackBar 로 띄운다.
  Stream<String> get notices => _notices.stream;

  ProjectGithubReposData? get _data => switch (state) {
    AsyncSuccess<ProjectGithubReposData>(:final data) => data,
    _ => null,
  };

  Future<void> _onLoad(
    ProjectGithubReposRequested event,
    Emitter<ProjectGithubReposState> emit,
  ) async {
    emit(const ProjectGithubReposState.loading());
    try {
      final reposRequest = _repos.fetchLinkedRepos(project.id);
      final channelsRequest = _projectChannels();
      await Future.wait([reposRequest, channelsRequest], eagerError: true);
      emit(
        ProjectGithubReposState.success(
          ProjectGithubReposData(
            repos: await reposRequest,
            channels: await channelsRequest,
          ),
        ),
      );
    } catch (e, s) {
      Logger.e('연결된 저장소 조회 실패', tag: 'GithubRepo', error: e, stackTrace: s);
      emit(ProjectGithubReposState.failure(failureMessageOf(e)));
    }
  }

  /// 이 프로젝트에 속한, 알림을 받을 수 있는 채널. 웹훅 채널을 앞에 두고, 나머지는 서버 순서
  /// 그대로다. 알림은 메시지로 오므로 메시지를 보여 주는 채팅·웹훅 채널만 고르게 한다.
  Future<List<Channel>> _projectChannels() async {
    final teamId = project.teamId;
    if (teamId == null) return const [];
    final channels = [
      for (final channel in await _channels.fetchChannels(teamId))
        if (channel.projectId == project.id &&
            const {
              ChannelType.chat,
              ChannelType.webhook,
            }.contains(channel.type))
          channel,
    ];
    return [
      ...channels.where((c) => c.type == ChannelType.webhook),
      ...channels.where((c) => c.type != ChannelType.webhook),
    ];
  }

  Future<void> _onConnect(
    GithubRepoConnected event,
    Emitter<ProjectGithubReposState> emit,
  ) => _run(
    emit,
    request: () => _repos.connect(project.id, event.githubRepoUrl),
    apply: (data, linked) => [...data.repos, linked],
    done: '저장소를 연결했어요.',
    failed: '저장소를 연결하지 못했어요.',
  );

  Future<void> _onDisconnect(
    GithubRepoDisconnected event,
    Emitter<ProjectGithubReposState> emit,
  ) => _run<void>(
    emit,
    request: () => _repos.disconnect(project.id, event.repoId),
    apply: (data, _) => [
      for (final repo in data.repos)
        if (repo.id != event.repoId) repo,
    ],
    done: '저장소 연결을 해제했어요.',
    failed: '연결을 해제하지 못했어요.',
  );

  Future<void> _onWebhookChannel(
    GithubWebhookChannelChanged event,
    Emitter<ProjectGithubReposState> emit,
  ) {
    final channelId = event.channelId;
    return _run(
      emit,
      request: () => channelId == null
          ? _repos.clearWebhookChannel(project.id, event.repoId)
          : _repos.setWebhookChannel(project.id, event.repoId, channelId),
      apply: (data, updated) => [
        for (final repo in data.repos) repo.id == updated.id ? updated : repo,
      ],
      done: channelId == null ? 'GitHub 알림을 껐어요.' : 'GitHub 알림 채널을 정했어요.',
      failed: '알림 채널을 바꾸지 못했어요.',
    );
  }

  /// [request] 를 보내는 동안 화면을 잠그고, 성공하면 [apply] 로 목록을 고친다.
  /// 실패하면 목록은 그대로 두고 사유를 알린다.
  Future<void> _run<T>(
    Emitter<ProjectGithubReposState> emit, {
    required Future<T> Function() request,
    required List<ProjectGithubRepoResponse> Function(
      ProjectGithubReposData data,
      T result,
    )
    apply,
    required String done,
    required String failed,
  }) async {
    final before = _data;
    // 보내는 중에 또 누른 것(잠기기 전 프레임의 연타)은 버린다.
    if (before == null || before.busy) return;
    emit(ProjectGithubReposState.success(before.copyWith(busy: true)));
    final T result;
    try {
      result = await request();
    } catch (e, s) {
      Logger.e(failed, tag: 'GithubRepo', error: e, stackTrace: s);
      // 기다리는 사이 화면을 떠났으면 [notices] 도 닫혀 있다.
      if (isClosed) return;
      if (_data case final data?) {
        emit(ProjectGithubReposState.success(data.copyWith(busy: false)));
      }
      _notices.add(failureMessageOf(e) ?? failed);
      return;
    }
    if (isClosed) return;
    // 기다리는 사이 목록을 다시 읽기 시작했으면 그 결과에 맡긴다.
    if (_data case final data?) {
      emit(
        ProjectGithubReposState.success(
          data.copyWith(repos: apply(data, result), busy: false),
        ),
      );
    }
    _notices.add(done);
  }

  @override
  Future<void> close() async {
    await _notices.close();
    return super.close();
  }
}
