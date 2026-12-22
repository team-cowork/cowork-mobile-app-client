import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/requests/update_team_role_request.dart';
import '../../../data/model/responses/role_permission_group_response.dart';
import '../../../data/model/responses/team_member_response.dart';
import '../../../data/model/responses/team_role_response.dart';
import '../../../data/model/team_role_mapping.dart';
import '../../../data/repositories/team_repository.dart';
import '../../../data/repositories/team_role_repository.dart';
import '../../../domain/role_permission_group.dart';
import '../../../domain/team_member.dart';
import '../../../domain/team_role.dart';
import '../team_role_failure_message.dart';

part 'team_role_detail_event.dart';
part 'team_role_detail_state.dart';

/// 역할 상세 화면 상태를 관리하는 Bloc.
///
/// 역할 하나만 읽는 API 가 없어 팀 역할 전체에서 고른다. 권한 목록과 멤버도 함께 읽는다.
///
/// 이름·색상·권한·멤버 변경은 먼저 화면에 반영하고 서버에 보낸다. 서버가 작업을 끝낼
/// 때까지 다른 변경은 받지 않는다(작업끼리 순서가 꼬이지 않게). 실패하면 그 값만 이전으로
/// 되돌리고 사유를 알린다. 끝났는지 모르면(시간 초과) 되돌리지 않고 알리기만 한다. 허용 여부(우선순위·내가 가진 권한 등)는 서버가 판단한다.
class TeamRoleDetailBloc
    extends Bloc<TeamRoleDetailEvent, TeamRoleDetailState> {
  TeamRoleDetailBloc({
    required this.teamId,
    required this.roleId,
    required TeamRoleRepository teamRoleRepository,
    required TeamRepository teamRepository,
    required ProfileRepository profileRepository,
  }) : _roles = teamRoleRepository,
       _teams = teamRepository,
       _profiles = profileRepository,
       super(const TeamRoleDetailState.initial()) {
    on<TeamRoleDetailRequested>(_onLoad);
    on<TeamRoleRenamed>(_onRenamed);
    on<TeamRoleColorChanged>(_onColorChanged);
    on<TeamRolePermissionChanged>(_onPermissionChanged);
    on<TeamRoleMemberAdded>(_onMemberAdded);
    on<TeamRoleMemberRemoved>(_onMemberRemoved);
  }

  final int teamId;
  final int roleId;
  final TeamRoleRepository _roles;
  final TeamRepository _teams;
  final ProfileRepository _profiles;

  Future<void> _onLoad(
    TeamRoleDetailRequested event,
    Emitter<TeamRoleDetailState> emit,
  ) async {
    emit(const TeamRoleDetailState.loading());
    try {
      // 셋은 서로의 결과를 쓰지 않아 같이 보내고, 하나라도 실패하면 그 예외를 받는다.
      final rolesRequest = _roles.fetchRoles(teamId);
      final groupsRequest = _roles.fetchPermissionGroups();
      final membersRequest = _teams.fetchMembers(teamId);
      await Future.wait([
        rolesRequest,
        groupsRequest,
        membersRequest,
      ], eagerError: true);
      final List<TeamRoleResponse> roles = await rolesRequest;
      final List<RolePermissionGroupResponse> groups = await groupsRequest;
      final List<TeamMemberResponse> members = await membersRequest;

      final role = roles.where((role) => role.id == roleId).firstOrNull;
      if (role == null) {
        // 그 사이 다른 사람이 지웠을 수 있다.
        emit(const TeamRoleDetailState.failure('역할을 찾을 수 없어요.'));
        return;
      }
      final names = await _fetchNames([for (final m in members) m.userId]);
      if (isClosed) return;
      emit(
        TeamRoleDetailState.success(
          TeamRoleDetailData(
            role: teamRoleOf(role),
            permissionGroups: groups.map(rolePermissionGroupOf).toList(),
            members: [
              for (final member in members)
                teamMemberOf(member, names[member.userId] ?? ''),
            ],
          ),
        ),
      );
    } catch (e, s) {
      Logger.e('팀 역할 상세 조회 실패', tag: 'TeamRoleDetail', error: e, stackTrace: s);
      emit(TeamRoleDetailState.failure(failureMessageOf(e)));
    }
  }

  /// 사용자 id → 표시 이름. 못 읽으면 빈 맵이라 멤버가 이름 없이 보인다.
  Future<Map<int, String>> _fetchNames(List<int> userIds) async {
    try {
      return {
        for (final user in await _profiles.fetchDisplayNames(userIds))
          user.id: user.displayName,
      };
    } catch (e, s) {
      Logger.e(
        '팀 역할 멤버 이름 조회 실패',
        tag: 'TeamRoleDetail',
        error: e,
        stackTrace: s,
      );
      return const {};
    }
  }

  Future<void> _onRenamed(
    TeamRoleRenamed event,
    Emitter<TeamRoleDetailState> emit,
  ) {
    final name = event.name.trim();
    if (name.isEmpty || name == _data?.role.name) return Future.value();
    return _updateRole(
      emit,
      failure: '역할 이름을 바꾸지 못했어요.',
      apply: (role) => role.copyWith(name: name),
      revert: (role, before) => role.copyWith(name: before.name),
      request: UpdateTeamRoleRequest(name: name),
    );
  }

  Future<void> _onColorChanged(
    TeamRoleColorChanged event,
    Emitter<TeamRoleDetailState> emit,
  ) {
    if (event.colorHex.toUpperCase() == _data?.role.colorHex.toUpperCase()) {
      return Future.value();
    }
    return _updateRole(
      emit,
      failure: '역할 색상을 바꾸지 못했어요.',
      apply: (role) => role.copyWith(colorHex: event.colorHex),
      revert: (role, before) => role.copyWith(colorHex: before.colorHex),
      request: UpdateTeamRoleRequest(colorHex: event.colorHex),
    );
  }

  Future<void> _onPermissionChanged(
    TeamRolePermissionChanged event,
    Emitter<TeamRoleDetailState> emit,
  ) {
    final role = _data?.role;
    if (role == null || role.allows(event.key) == event.allowed) {
      return Future.value();
    }
    Map<String, bool> withKey(TeamRole role, bool allowed) => {
      ...role.permissions,
      event.key: allowed,
    };
    return _updateRole(
      emit,
      failure: '권한을 바꾸지 못했어요.',
      apply: (role) => role.copyWith(permissions: withKey(role, event.allowed)),
      revert: (role, before) =>
          role.copyWith(permissions: withKey(role, before.allows(event.key))),
      // 서버는 보낸 키만 바꾸고 나머지 권한은 둔다.
      request: UpdateTeamRoleRequest(permissions: {event.key: event.allowed}),
    );
  }

  Future<void> _onMemberAdded(
    TeamRoleMemberAdded event,
    Emitter<TeamRoleDetailState> emit,
  ) => _changeMember(
    emit,
    event.userId,
    holds: true,
    failure: '역할을 주지 못했어요.',
    request: () => _roles.assignRole(teamId, event.userId, roleId),
  );

  Future<void> _onMemberRemoved(
    TeamRoleMemberRemoved event,
    Emitter<TeamRoleDetailState> emit,
  ) => _changeMember(
    emit,
    event.userId,
    holds: false,
    failure: '역할을 빼지 못했어요.',
    request: () => _roles.revokeRole(teamId, event.userId, roleId),
  );

  /// 역할을 [apply] 한 모습으로 먼저 보이고 [request] 를 보낸다. 성공하면 서버가 돌려준
  /// 역할로 맞추고, 실패하면 [revert] 로 그 값만 되돌린다.
  Future<void> _updateRole(
    Emitter<TeamRoleDetailState> emit, {
    required String failure,
    required TeamRole Function(TeamRole role) apply,
    required TeamRole Function(TeamRole role, TeamRole before) revert,
    required UpdateTeamRoleRequest request,
  }) => _save(
    emit,
    failure: failure,
    apply: (data) => data.copyWith(role: apply(data.role)),
    revert: (data, before) =>
        data.copyWith(role: revert(data.role, before.role)),
    request: () => _roles.updateRole(teamId, roleId, request),
  );

  /// [userId] 멤버가 이 역할을 가진 모습([holds])을 먼저 보이고 [request] 를 보낸다.
  Future<void> _changeMember(
    Emitter<TeamRoleDetailState> emit,
    int userId, {
    required bool holds,
    required String failure,
    required Future<void> Function() request,
  }) {
    final member = _data?.members.where((m) => m.userId == userId).firstOrNull;
    if (member == null || member.roleIds.contains(roleId) == holds) {
      return Future.value();
    }
    TeamRoleDetailData withHolding(TeamRoleDetailData data, bool holding) =>
        data.copyWith(
          members: [
            for (final m in data.members)
              m.userId != userId
                  ? m
                  : m.copyWith(
                      roleIds: holding
                          ? {...m.roleIds, roleId}
                          : ({...m.roleIds}..remove(roleId)),
                    ),
          ],
        );
    return _save(
      emit,
      failure: failure,
      apply: (data) => withHolding(data, holds),
      revert: (data, before) => withHolding(data, !holds),
      request: () async {
        await request();
        return null;
      },
    );
  }

  /// [apply] 한 화면을 먼저 보이고 [request] 를 보낸다. [request] 가 바뀐 역할을 돌려주면
  /// 성공 뒤 그 값으로 맞춘다. 실패하면 [revert] 로 되돌리고 [failure] 를 알린다.
  Future<void> _save(
    Emitter<TeamRoleDetailState> emit, {
    required String failure,
    required TeamRoleDetailData Function(TeamRoleDetailData data) apply,
    required TeamRoleDetailData Function(
      TeamRoleDetailData data,
      TeamRoleDetailData before,
    )
    revert,
    required Future<TeamRoleResponse?> Function() request,
  }) async {
    final before = _data;
    if (before == null || before.saving) return;
    emit(TeamRoleDetailState.success(apply(before).copyWith(saving: true)));
    try {
      final updated = await request();
      final current = _data;
      if (isClosed || current == null) return;
      emit(
        TeamRoleDetailState.success(
          current.copyWith(
            role: updated == null ? null : teamRoleOf(updated),
            saving: false,
          ),
        ),
      );
    } catch (e, s) {
      Logger.e('팀 역할 변경 실패', tag: 'TeamRoleDetail', error: e, stackTrace: s);
      final current = _data;
      if (isClosed || current == null) return;
      // 결과를 모르면 서버가 나중에 반영할 수 있어 되돌리지 않고 보인 값을 둔다.
      final unknown =
          e is TeamRoleOperationFailure &&
          e.kind == TeamRoleOperationFailureKind.timedOut;
      final reverted = (unknown ? current : revert(current, before)).copyWith(
        saving: false,
      );
      // 같은 사유로 연달아 실패해도 화면이 매번 알리게 사유 없는 상태를 먼저 낸다.
      emit(TeamRoleDetailState.success(reverted));
      emit(
        TeamRoleDetailState.success(
          reverted.copyWith(errorMessage: roleFailureMessageOf(e, failure)),
        ),
      );
    }
  }

  TeamRoleDetailData? get _data => switch (state) {
    AsyncSuccess<TeamRoleDetailData>(:final data) => data,
    _ => null,
  };
}
