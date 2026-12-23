import 'package:equatable/equatable.dart';

import 'enums/permission_override.dart';

/// 팀 역할 하나와, 이 채널에서 그 역할에 덮어쓴 권한.
class ChannelRolePolicy extends Equatable {
  const ChannelRolePolicy({
    required this.roleId,
    required this.roleName,
    required this.basePermissions,
    required this.overrides,
  });

  final int roleId;
  final String roleName;

  /// 팀 역할에 켜진 권한. 채널에서 덮어쓰지 않으면 이 값을 따른다.
  final Map<String, bool> basePermissions;

  /// 이 채널에서 덮어쓴 권한. true 는 허용, false 는 거부. 없는 키는 [basePermissions] 를 따른다.
  final Map<String, bool> overrides;

  /// 관리자 역할인지. 서버는 채널에서 덮어쓴 값과 관계없이 모든 권한을 허용한다.
  bool get isAdministrator => basePermissions['administrator'] == true;

  PermissionOverride overrideOf(String key) =>
      PermissionOverride.of(overrides[key]);

  /// [key] 를 [value] 로 둔 정책 맵. [PermissionOverride.inherit] 면 키를 뺀다.
  Map<String, bool> overridesWith(String key, PermissionOverride value) => {
    for (final entry in overrides.entries)
      if (entry.key != key) entry.key: entry.value,
    if (value != PermissionOverride.inherit)
      key: value == PermissionOverride.allow,
  };

  ChannelRolePolicy withOverrides(Map<String, bool> overrides) =>
      ChannelRolePolicy(
        roleId: roleId,
        roleName: roleName,
        basePermissions: basePermissions,
        overrides: overrides,
      );

  @override
  List<Object?> get props => [roleId, roleName, basePermissions, overrides];
}
