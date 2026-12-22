part of 'team_role_detail_bloc.dart';

typedef TeamRoleDetailState = AsyncState<TeamRoleDetailData>;

/// 역할 상세 화면이 그리는 데이터.
final class TeamRoleDetailData extends Equatable {
  const TeamRoleDetailData({
    required this.role,
    required this.permissionGroups,
    required this.members,
    this.saving = false,
    this.errorMessage,
  });

  final TeamRole role;

  /// 켜고 끌 수 있는 권한. 서버가 준 순서대로.
  final List<RolePermissionGroup> permissionGroups;

  /// 팀 멤버 전체. 이 역할을 가졌는지는 [TeamMember.roleIds] 로 가른다.
  final List<TeamMember> members;

  /// 바꾼 내용을 서버가 처리하는 중인지. 그동안 바꾸는 항목을 모두 잠근다.
  final bool saving;

  /// 직전 변경이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  /// 이 역할을 가진 멤버.
  List<TeamMember> get holders => [
    for (final member in members)
      if (member.roleIds.contains(role.id)) member,
  ];

  /// 이 역할을 아직 안 가진 멤버. 역할을 줄 사람을 고를 때 보인다.
  List<TeamMember> get candidates => [
    for (final member in members)
      if (!member.roleIds.contains(role.id)) member,
  ];

  TeamRoleDetailData copyWith({
    TeamRole? role,
    List<TeamMember>? members,
    bool? saving,
    String? errorMessage,
  }) => TeamRoleDetailData(
    role: role ?? this.role,
    permissionGroups: permissionGroups,
    members: members ?? this.members,
    saving: saving ?? this.saving,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    role,
    permissionGroups,
    members,
    saving,
    errorMessage,
  ];
}
