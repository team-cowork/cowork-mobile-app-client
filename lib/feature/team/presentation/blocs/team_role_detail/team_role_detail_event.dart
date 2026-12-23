part of 'team_role_detail_bloc.dart';

sealed class TeamRoleDetailEvent extends Equatable {
  const TeamRoleDetailEvent();

  /// 역할·권한 목록·멤버를 불러온다. 다시 시도에도 쓴다.
  const factory TeamRoleDetailEvent.requested() = TeamRoleDetailRequested;

  /// 역할 이름을 바꾼다. 앞뒤 공백을 떼고 비거나 그대로면 무시한다.
  const factory TeamRoleDetailEvent.renamed(String name) = TeamRoleRenamed;

  /// 역할 색상을 바꾼다. (`#RRGGBB`)
  const factory TeamRoleDetailEvent.colorChanged(String colorHex) =
      TeamRoleColorChanged;

  /// 권한 하나를 켜거나 끈다.
  const factory TeamRoleDetailEvent.permissionChanged(
    String key, {
    required bool allowed,
  }) = TeamRolePermissionChanged;

  /// [userId] 멤버에게 이 역할을 준다.
  const factory TeamRoleDetailEvent.memberAdded(int userId) =
      TeamRoleMemberAdded;

  /// [userId] 멤버에게서 이 역할을 뺀다.
  const factory TeamRoleDetailEvent.memberRemoved(int userId) =
      TeamRoleMemberRemoved;

  @override
  List<Object?> get props => [];
}

final class TeamRoleDetailRequested extends TeamRoleDetailEvent {
  const TeamRoleDetailRequested();
}

final class TeamRoleRenamed extends TeamRoleDetailEvent {
  const TeamRoleRenamed(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class TeamRoleColorChanged extends TeamRoleDetailEvent {
  const TeamRoleColorChanged(this.colorHex);

  final String colorHex;

  @override
  List<Object?> get props => [colorHex];
}

final class TeamRolePermissionChanged extends TeamRoleDetailEvent {
  const TeamRolePermissionChanged(this.key, {required this.allowed});

  final String key;
  final bool allowed;

  @override
  List<Object?> get props => [key, allowed];
}

final class TeamRoleMemberAdded extends TeamRoleDetailEvent {
  const TeamRoleMemberAdded(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}

final class TeamRoleMemberRemoved extends TeamRoleDetailEvent {
  const TeamRoleMemberRemoved(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}
