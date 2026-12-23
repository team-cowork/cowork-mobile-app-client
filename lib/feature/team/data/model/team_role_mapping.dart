import '../../domain/enums/team_permission.dart';
import '../../domain/role_permission_group.dart';
import '../../domain/team_member.dart';
import '../../domain/team_role.dart';
import 'responses/role_permission_group_response.dart';
import 'responses/team_member_response.dart';
import 'responses/team_role_response.dart';

/// [roles] 를 가진 멤버가 할 수 있는 일.
///
/// cowork-team `RolePolicy.allows` 와 같은 규칙이다. 역할 중 하나라도 권한 키가 켜져
/// 있거나 `administrator` 가 켜져 있으면 허용한다. (서버에서 `administrator` 로 대신할
/// 수 없는 건 소유권 이양 하나인데, [TeamPermission] 에는 없다.)
Set<TeamPermission> permissionsOf(Iterable<TeamRoleResponse> roles) => {
  for (final permission in TeamPermission.values)
    if (roles.any(
      (role) =>
          role.permissions[_keyOf(permission)] == true ||
          role.permissions[_administrator] == true,
    ))
      permission,
};

/// cowork-team `PermissionKeys` 의 권한 키.
String _keyOf(TeamPermission permission) => switch (permission) {
  TeamPermission.manageTeam => 'manage_team',
  TeamPermission.deleteTeam => 'delete_team',
  TeamPermission.manageRoles => 'manage_roles',
  TeamPermission.manageInvites => 'manage_invites',
  TeamPermission.manageChannels => 'manage_channels',
  TeamPermission.manageProjects => 'manage_projects',
};

const _administrator = 'administrator';

/// cowork-team `PermissionKeys.TRANSFER_TEAM_OWNERSHIP`. 서버는 이 권한이 켜진 역할을
/// 소유자 역할로 보고, 소유권을 넘길 때만 바꾼다.
const transferTeamOwnershipKey = 'transfer_team_ownership';

TeamRole teamRoleOf(TeamRoleResponse role) => TeamRole(
  id: role.id,
  name: role.name,
  colorHex: role.colorHex,
  priority: role.priority,
  isDefault: role.isDefault,
  isOwner: role.permissions[transferTeamOwnershipKey] == true,
  permissions: role.permissions,
);

RolePermissionGroup rolePermissionGroupOf(RolePermissionGroupResponse group) =>
    RolePermissionGroup(
      title: group.title,
      permissions: [
        for (final permission in group.permissions)
          RolePermission(
            key: permission.key,
            title: permission.title,
            description: permission.description,
          ),
      ],
    );

/// [member] 와 그 표시 이름([name]). 이름을 못 읽었으면 빈 문자열을 넘긴다.
TeamMember teamMemberOf(TeamMemberResponse member, String name) => TeamMember(
  userId: member.userId,
  name: name,
  roleIds: {
    for (final role in member.roles)
      if (role.id case final id?) id,
  },
);
