part of 'project_settings_bloc.dart';

typedef ProjectSettingsState = AsyncState<ProjectSettingsData>;

/// 프로젝트 설정 화면이 그리는 데이터. 설정과, 화면이 한 번 알릴 변경 실패 사유를 든다.
final class ProjectSettingsData extends Equatable {
  const ProjectSettingsData({
    required this.settings,
    this.errorMessage,
    this.closedReason,
  });

  final ProjectSettings settings;

  /// 직전 변경이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  /// 프로젝트가 지워졌거나 팀에서 빠져 화면을 닫아야 하는 사유. 화면이 알리고 닫힌다.
  final String? closedReason;

  ProjectSettingsData withError(String message) => ProjectSettingsData(
    settings: settings,
    errorMessage: message,
    closedReason: closedReason,
  );

  @override
  List<Object?> get props => [settings, errorMessage, closedReason];
}
