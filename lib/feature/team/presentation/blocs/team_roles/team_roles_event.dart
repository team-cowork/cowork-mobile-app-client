part of 'team_roles_bloc.dart';

sealed class TeamRolesEvent extends Equatable {
  const TeamRolesEvent();

  /// 역할 목록을 불러온다. 이미 보이고 있으면 목록을 둔 채 새로 읽는다.
  const factory TeamRolesEvent.requested() = TeamRolesRequested;

  /// [name] 으로 새 역할을 만든다. 앞뒤 공백을 떼고 비면 무시한다.
  const factory TeamRolesEvent.created(String name) = TeamRolesCreated;

  @override
  List<Object?> get props => [];
}

final class TeamRolesRequested extends TeamRolesEvent {
  const TeamRolesRequested();
}

final class TeamRolesCreated extends TeamRolesEvent {
  const TeamRolesCreated(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
