part of 'team_preference_bloc.dart';

typedef TeamPreferenceState = AsyncState<TeamPreferenceData>;

/// 팀 세부 설정 화면이 그리는 데이터. 설정과, 화면이 한 번 알릴 변경 실패 사유를 든다.
final class TeamPreferenceData extends Equatable {
  const TeamPreferenceData({required this.preference, this.errorMessage});

  final TeamPreference preference;

  /// 직전 변경이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  TeamPreferenceData withError(String message) =>
      TeamPreferenceData(preference: preference, errorMessage: message);

  @override
  List<Object?> get props => [preference, errorMessage];
}
