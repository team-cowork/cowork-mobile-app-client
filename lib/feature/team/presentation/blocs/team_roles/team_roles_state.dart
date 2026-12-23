part of 'team_roles_bloc.dart';

typedef TeamRolesState = AsyncState<TeamRolesData>;

/// 역할 목록 화면이 그리는 데이터.
final class TeamRolesData extends Equatable {
  const TeamRolesData({
    required this.roles,
    this.creating = false,
    this.errorMessage,
  });

  /// 상위 역할부터. 기본 역할은 맨 아래.
  final List<TeamRole> roles;

  /// 새 역할을 만드는 중인지. 그동안 만들기 버튼을 잠근다.
  final bool creating;

  /// 직전 작업이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  TeamRolesData copyWith({
    List<TeamRole>? roles,
    bool? creating,
    String? errorMessage,
  }) => TeamRolesData(
    roles: roles ?? this.roles,
    creating: creating ?? this.creating,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [roles, creating, errorMessage];
}
