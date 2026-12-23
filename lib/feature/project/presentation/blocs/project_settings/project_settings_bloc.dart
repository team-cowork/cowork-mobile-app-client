import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/chat_socket.dart';
import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/utils/chat_author.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/requests/update_project_request.dart';
import '../../../data/repositories/project_repository.dart';
import '../../../domain/project_settings.dart';

part 'project_settings_event.dart';
part 'project_settings_state.dart';

/// 따로 저장하는 설정 값.
enum _ProjectField { name, description }

/// 프로젝트 설정 화면 상태를 관리하는 Bloc.
///
/// 바꾼 값을 먼저 화면에 반영하고 서버에 차례로 보낸다. 실패하면 그 값만 서버에 저장된
/// 값으로 되돌리고 사유를 알린다. 그사이 같은 값을 또 바꿨으면 나중 것을 따른다.
///
/// 보는 동안 프로젝트가 지워지거나(`project:deleted`) 팀에서 빠지면
/// (`team:access:revoked`) 닫을 사유를 싣는다. 소켓 팀 방은 화면 아래에 있는 홈이
/// 이미 구독하고 있어 여기서는 이벤트만 듣는다.
class ProjectSettingsBloc
    extends Bloc<ProjectSettingsEvent, ProjectSettingsState> {
  ProjectSettingsBloc({
    required this.projectId,
    required ProjectRepository projectRepository,
    required ProfileRepository profileRepository,
    required ChatSocket socket,
  }) : _projectRepository = projectRepository,
       _profileRepository = profileRepository,
       super(const ProjectSettingsState.initial()) {
    on<ProjectSettingsRequested>(_onLoad);
    on<ProjectSettingsNameChanged>(_onNameChanged);
    on<ProjectSettingsDescriptionChanged>(_onDescriptionChanged);
    on<_ProjectSettingsAccessLost>(_onAccessLost);

    _socketEvents = socket.events
        .map(_accessLostOf)
        .where((event) => event != null)
        .listen((event) => add(event!));
  }

  final int projectId;
  final ProjectRepository _projectRepository;
  final ProfileRepository _profileRepository;

  late final StreamSubscription<_ProjectSettingsAccessLost?> _socketEvents;

  /// 서버에 저장된 것으로 확인된 설정. 실패하면 이 값으로 되돌린다.
  ProjectSettings? _saved;

  /// 앞선 저장이 끝나는 때. 저장을 하나씩 보내 서버에 바꾼 순서대로 닿게 한다.
  Future<void> _saving = Future.value();

  /// 값마다 마지막으로 바꾼 번호. 더 나중에 바꾼 것이 있으면 앞의 실패로 되돌리지 않는다.
  final _latest = <_ProjectField, int>{};

  /// 이 화면을 닫게 하는 소켓 이벤트만 고른다. 형식이 맞지 않으면 null.
  static _ProjectSettingsAccessLost? _accessLostOf(SocketEvent event) =>
      switch (event) {
        (name: 'project:deleted', :final data) when data['projectId'] is int =>
          _ProjectSettingsAccessLost(projectId: data['projectId'] as int),
        (name: 'team:access:revoked', :final data) when data['teamId'] is int =>
          _ProjectSettingsAccessLost(teamId: data['teamId'] as int),
        _ => null,
      };

  Future<void> _onLoad(
    ProjectSettingsRequested event,
    Emitter<ProjectSettingsState> emit,
  ) async {
    emit(const ProjectSettingsState.loading());
    try {
      final projectRequest = _projectRepository.fetchProject(projectId);
      final membersRequest = _projectRepository.fetchMembers(projectId);
      // 둘은 같이 보내고, 하나라도 실패하면 그 예외를 그대로 받는다.
      await Future.wait([projectRequest, membersRequest], eagerError: true);
      final project = await projectRequest;
      final memberIds = [
        for (final member in await membersRequest) member.userId,
      ];
      final names = await _fetchNames(memberIds);

      final settings = ProjectSettings(
        teamId: project.teamId,
        name: project.name,
        description: project.description ?? '',
        members: [
          for (final id in memberIds) chatAuthorOf(id, names[id] ?? ''),
        ],
      );
      _saved = settings;
      emit(
        ProjectSettingsState.success(ProjectSettingsData(settings: settings)),
      );
    } catch (e, s) {
      Logger.e(
        '프로젝트 설정 조회 실패',
        tag: 'ProjectSettings',
        error: e,
        stackTrace: s,
      );
      emit(ProjectSettingsState.failure(failureMessageOf(e)));
    }
  }

  Future<void> _onNameChanged(
    ProjectSettingsNameChanged event,
    Emitter<ProjectSettingsState> emit,
  ) {
    final name = event.name.trim();
    if (name.isEmpty) return Future.value();
    return _change(
      emit,
      field: _ProjectField.name,
      failure: '프로젝트 이름을 바꾸지 못했어요.',
      apply: (settings) => settings.copyWith(name: name),
      revert: (settings, saved) => settings.copyWith(name: saved.name),
      request: () => _projectRepository.updateProject(
        projectId,
        UpdateProjectRequest(name: name),
      ),
    );
  }

  /// 빈 설명도 그대로 보낸다. 서버는 null 이면 두고 빈 문자열이면 지운다.
  Future<void> _onDescriptionChanged(
    ProjectSettingsDescriptionChanged event,
    Emitter<ProjectSettingsState> emit,
  ) {
    final description = event.description.trim();
    return _change(
      emit,
      field: _ProjectField.description,
      failure: '프로젝트 설명을 바꾸지 못했어요.',
      apply: (settings) => settings.copyWith(description: description),
      revert: (settings, saved) =>
          settings.copyWith(description: saved.description),
      request: () => _projectRepository.updateProject(
        projectId,
        UpdateProjectRequest(description: description),
      ),
    );
  }

  void _onAccessLost(
    _ProjectSettingsAccessLost event,
    Emitter<ProjectSettingsState> emit,
  ) {
    final data = _data;
    if (data == null || data.closedReason != null) return;
    final reason = switch (event) {
      _ProjectSettingsAccessLost(:final projectId?)
          when projectId == this.projectId =>
        '프로젝트가 삭제됐어요.',
      _ProjectSettingsAccessLost(:final teamId?)
          when teamId == data.settings.teamId =>
        '팀에서 빠져서 이 프로젝트를 볼 수 없어요.',
      _ => null,
    };
    if (reason == null) return;
    emit(
      ProjectSettingsState.success(
        ProjectSettingsData(settings: data.settings, closedReason: reason),
      ),
    );
  }

  /// [apply] 한 설정을 먼저 보이고, 앞선 저장이 끝나면 [request] 를 보낸다. 실패하면
  /// [revert] 로 그 값만 서버에 저장된 값으로 되돌리고 [failure] 를 알린다.
  Future<void> _change(
    Emitter<ProjectSettingsState> emit, {
    required _ProjectField field,
    required String failure,
    required ProjectSettings Function(ProjectSettings settings) apply,
    required ProjectSettings Function(
      ProjectSettings settings,
      ProjectSettings saved,
    )
    revert,
    required Future<void> Function() request,
  }) async {
    final shown = _data?.settings;
    if (shown == null) return;
    final change = _latest.update(field, (n) => n + 1, ifAbsent: () => 1);
    _emit(emit, apply(shown));
    final previous = _saving;
    final done = Completer<void>();
    _saving = done.future;
    await previous;
    try {
      await request();
      _saved = apply(_saved ?? shown);
    } catch (e, s) {
      Logger.e(
        '프로젝트 설정 변경 실패',
        tag: 'ProjectSettings',
        error: e,
        stackTrace: s,
      );
      // 더 나중에 바꾼 값이 있으면 그 결과만 보인다.
      if (isClosed || change != _latest[field]) return;
      final current = _data?.settings;
      if (current == null) return;
      _emit(
        emit,
        revert(current, _saved ?? shown),
        error: failureMessageOf(e, failure),
      );
    } finally {
      done.complete();
    }
  }

  ProjectSettingsData? get _data => switch (state) {
    AsyncSuccess<ProjectSettingsData>(:final data) => data,
    _ => null,
  };

  /// 닫을 사유는 지키며 [settings] 를 낸다. [error] 가 있으면 같은 사유로 연달아
  /// 실패해도 화면이 매번 알리게 사유 없는 상태를 먼저 낸다(같은 상태는 무시되므로).
  void _emit(
    Emitter<ProjectSettingsState> emit,
    ProjectSettings settings, {
    String? error,
  }) {
    final data = ProjectSettingsData(
      settings: settings,
      closedReason: _data?.closedReason,
    );
    if (error != null) emit(ProjectSettingsState.success(data));
    emit(
      ProjectSettingsState.success(
        error == null ? data : data.withError(error),
      ),
    );
  }

  /// 사용자 id → 표시 이름. 못 읽으면 빈 맵이라 `알 수 없음` 으로 보인다.
  Future<Map<int, String>> _fetchNames(List<int> userIds) async {
    if (userIds.isEmpty) return const {};
    try {
      return {
        for (final user in await _profileRepository.fetchDisplayNames(userIds))
          user.id: user.displayName,
      };
    } catch (e, s) {
      Logger.e(
        '프로젝트 멤버 이름 조회 실패',
        tag: 'ProjectSettings',
        error: e,
        stackTrace: s,
      );
      return const {};
    }
  }

  @override
  Future<void> close() async {
    await _socketEvents.cancel();
    return super.close();
  }
}
