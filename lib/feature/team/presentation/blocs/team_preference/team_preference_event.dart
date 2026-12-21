part of 'team_preference_bloc.dart';

sealed class TeamPreferenceEvent extends Equatable {
  const TeamPreferenceEvent();

  /// 설정을 처음 불러온다. 다시 시도에도 쓴다.
  const factory TeamPreferenceEvent.requested() = TeamPreferenceRequested;

  /// 태그 스팸 차단을 켜거나 끈다.
  const factory TeamPreferenceEvent.tagSpamBlockToggled(bool enabled) =
      TeamPreferenceTagSpamBlockToggled;

  /// 닉네임 형식 안내를 켜거나 끈다. 켤 때 [example] 을 넘기면 예시도 함께 바꾼다.
  const factory TeamPreferenceEvent.nicknameFormatToggled(
    bool enabled, {
    String? example,
  }) = TeamPreferenceNicknameFormatToggled;

  /// 닉네임 형식 예시를 바꾼다. 앞뒤 공백을 떼고 비면 무시한다.
  const factory TeamPreferenceEvent.nicknameExampleChanged(String example) =
      TeamPreferenceNicknameExampleChanged;

  @override
  List<Object?> get props => [];
}

final class TeamPreferenceRequested extends TeamPreferenceEvent {
  const TeamPreferenceRequested();
}

final class TeamPreferenceTagSpamBlockToggled extends TeamPreferenceEvent {
  const TeamPreferenceTagSpamBlockToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class TeamPreferenceNicknameFormatToggled extends TeamPreferenceEvent {
  const TeamPreferenceNicknameFormatToggled(this.enabled, {this.example});

  final bool enabled;
  final String? example;

  @override
  List<Object?> get props => [enabled, example];
}

final class TeamPreferenceNicknameExampleChanged extends TeamPreferenceEvent {
  const TeamPreferenceNicknameExampleChanged(this.example);

  final String example;

  @override
  List<Object?> get props => [example];
}
