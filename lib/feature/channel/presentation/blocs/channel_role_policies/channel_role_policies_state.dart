part of 'channel_role_policies_bloc.dart';

typedef ChannelRolePoliciesState = AsyncState<ChannelRolePoliciesData>;

/// 채널 권한 화면이 그리는 데이터.
final class ChannelRolePoliciesData extends Equatable {
  const ChannelRolePoliciesData({
    required this.roles,
    required this.groups,
    this.savingRoleIds = const {},
    this.errorMessage,
  });

  /// 팀 역할과 이 채널에서 덮어쓴 권한. 서버 순서 그대로다.
  final List<ChannelRolePolicy> roles;

  /// 이 채널 종류에서 덮어쓸 수 있는 권한.
  final List<ChannelPermissionGroup> groups;

  /// 정책을 저장하는 중인 역할. 끝날 때까지 그 역할은 바꿀 수 없다.
  final Set<int> savingRoleIds;

  /// 직전 변경이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  ChannelRolePolicy? roleOf(int roleId) =>
      roles.where((role) => role.roleId == roleId).firstOrNull;

  ChannelRolePoliciesData copyWith({
    List<ChannelRolePolicy>? roles,
    Set<int>? savingRoleIds,
  }) => ChannelRolePoliciesData(
    roles: roles ?? this.roles,
    groups: groups,
    savingRoleIds: savingRoleIds ?? this.savingRoleIds,
  );

  ChannelRolePoliciesData withError(String message) => ChannelRolePoliciesData(
    roles: roles,
    groups: groups,
    savingRoleIds: savingRoleIds,
    errorMessage: message,
  );

  @override
  List<Object?> get props => [roles, groups, savingRoleIds, errorMessage];
}
