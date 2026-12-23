part of 'project_settings_bloc.dart';

sealed class ProjectSettingsEvent extends Equatable {
  const ProjectSettingsEvent();

  /// 설정을 처음 불러온다. 다시 시도에도 쓴다.
  const factory ProjectSettingsEvent.requested() = ProjectSettingsRequested;

  /// 프로젝트 이름을 바꾼다. 앞뒤 공백을 떼고 비면 무시한다.
  const factory ProjectSettingsEvent.nameChanged(String name) =
      ProjectSettingsNameChanged;

  /// 프로젝트 설명을 바꾼다. 비우는 것도 바꾸는 것이다.
  const factory ProjectSettingsEvent.descriptionChanged(String description) =
      ProjectSettingsDescriptionChanged;

  @override
  List<Object?> get props => [];
}

final class ProjectSettingsRequested extends ProjectSettingsEvent {
  const ProjectSettingsRequested();
}

final class ProjectSettingsNameChanged extends ProjectSettingsEvent {
  const ProjectSettingsNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class ProjectSettingsDescriptionChanged extends ProjectSettingsEvent {
  const ProjectSettingsDescriptionChanged(this.description);

  final String description;

  @override
  List<Object?> get props => [description];
}

/// 이 프로젝트를 더는 볼 수 없게 됐다는 소켓 이벤트가 왔다. 화면이 아니라 Bloc 이
/// 스스로 넣는다.
final class _ProjectSettingsAccessLost extends ProjectSettingsEvent {
  const _ProjectSettingsAccessLost({this.projectId, this.teamId});

  /// `project:deleted` 로 지워진 프로젝트.
  final int? projectId;

  /// `team:access:revoked` 로 내가 빠진 팀.
  final int? teamId;

  @override
  List<Object?> get props => [projectId, teamId];
}
