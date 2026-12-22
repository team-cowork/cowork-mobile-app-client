import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../data/model/requests/create_team_role_request.dart';
import '../../../data/model/responses/team_role_response.dart';
import '../../../data/model/team_role_mapping.dart';
import '../../../data/repositories/team_role_repository.dart';
import '../../../domain/team_role.dart';
import '../team_role_failure_message.dart';

part 'team_roles_event.dart';
part 'team_roles_state.dart';

/// 팀 역할 목록 화면 상태를 관리하는 Bloc.
///
/// 역할 상세에서 돌아오면 바뀐 내용을 보이려고 다시 읽는다. 이때는 목록을 둔 채 읽고,
/// 실패하면 목록은 그대로 두고 사유만 알린다.
class TeamRolesBloc extends Bloc<TeamRolesEvent, TeamRolesState> {
  TeamRolesBloc({
    required this.teamId,
    required TeamRoleRepository teamRoleRepository,
  }) : _repository = teamRoleRepository,
       super(const TeamRolesState.initial()) {
    on<TeamRolesRequested>(_onLoad);
    on<TeamRolesCreated>(_onCreated);
  }

  final int teamId;
  final TeamRoleRepository _repository;

  Future<void> _onLoad(
    TeamRolesRequested event,
    Emitter<TeamRolesState> emit,
  ) async {
    final before = _data;
    if (before == null) emit(const TeamRolesState.loading());
    try {
      final roles = await _repository.fetchRoles(teamId);
      final current = _data;
      emit(
        TeamRolesState.success(
          TeamRolesData(
            roles: _sorted(roles),
            creating: current?.creating ?? false,
          ),
        ),
      );
    } catch (e, s) {
      Logger.e('팀 역할 조회 실패', tag: 'TeamRoles', error: e, stackTrace: s);
      final current = _data;
      if (current == null) {
        emit(TeamRolesState.failure(failureMessageOf(e)));
      } else {
        _emitError(emit, current, failureMessageOf(e) ?? '역할을 불러오지 못했어요.');
      }
    }
  }

  Future<void> _onCreated(
    TeamRolesCreated event,
    Emitter<TeamRolesState> emit,
  ) async {
    final name = event.name.trim();
    final before = _data;
    if (name.isEmpty || before == null || before.creating) return;
    emit(TeamRolesState.success(before.copyWith(creating: true)));
    try {
      final created = await _repository.createRole(
        teamId,
        CreateTeamRoleRequest(name: name),
      );
      // 서버가 만든 역할을 싣지 않았으면 목록을 새로 읽어 보인다.
      // 만드는 사이 목록을 다시 읽어 새 역할이 이미 있을 수 있어 id 로 겹치지 않게 한다.
      final roles = created == null
          ? _sorted(await _repository.fetchRoles(teamId))
          : _sorted(
              [created],
              keep: [
                for (final role in _data?.roles ?? before.roles)
                  if (role.id != created.id) role,
              ],
            );
      if (isClosed) return;
      emit(TeamRolesState.success(TeamRolesData(roles: roles)));
    } catch (e, s) {
      Logger.e('팀 역할 만들기 실패', tag: 'TeamRoles', error: e, stackTrace: s);
      final current = _data;
      if (isClosed || current == null) return;
      _emitError(
        emit,
        current.copyWith(creating: false),
        roleFailureMessageOf(e, '역할을 만들지 못했어요.'),
      );
    }
  }

  /// 상위 역할부터 늘어놓고 기본 역할은 맨 아래로 보낸다. [keep] 은 이미 보이던 역할로,
  /// [roles] 와 합쳐 늘어놓는다.
  static List<TeamRole> _sorted(
    List<TeamRoleResponse> roles, {
    List<TeamRole> keep = const [],
  }) => [...keep, ...roles.map(teamRoleOf)]
    ..sort((a, b) {
      if (a.isDefault != b.isDefault) return a.isDefault ? 1 : -1;
      final byPriority = b.priority.compareTo(a.priority);
      // 우선순위가 같으면 먼저 만든 역할부터. (정렬이 안정적이지 않아 순서를 정해 둔다)
      return byPriority != 0 ? byPriority : a.id.compareTo(b.id);
    });

  TeamRolesData? get _data => switch (state) {
    AsyncSuccess<TeamRolesData>(:final data) => data,
    _ => null,
  };

  /// 같은 사유로 연달아 실패해도 화면이 매번 알리게 사유 없는 상태를 먼저 낸다.
  void _emitError(
    Emitter<TeamRolesState> emit,
    TeamRolesData data,
    String message,
  ) {
    emit(TeamRolesState.success(data.copyWith()));
    emit(TeamRolesState.success(data.copyWith(errorMessage: message)));
  }
}
