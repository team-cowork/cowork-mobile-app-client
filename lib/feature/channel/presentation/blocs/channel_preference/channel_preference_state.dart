part of 'channel_preference_bloc.dart';

typedef ChannelPreferenceState = AsyncState<ChannelPreferenceData>;

/// 채널 세부 설정 화면이 그리는 데이터.
///
/// 음성 채널이면 [voice] 만, 그 밖의 채널이면 [text] 만 있다. 서버가 음성 채널과
/// 텍스트 채널 설정을 따로 두기 때문이다.
final class ChannelPreferenceData extends Equatable {
  const ChannelPreferenceData.text(TextChannelPreference this.text)
    : voice = null,
      errorMessage = null;

  const ChannelPreferenceData.voice(VoiceChannelPreference this.voice)
    : text = null,
      errorMessage = null;

  const ChannelPreferenceData._(this.text, this.voice, this.errorMessage);

  final TextChannelPreference? text;
  final VoiceChannelPreference? voice;

  /// 직전 변경이 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  ChannelPreferenceData withError(String message) =>
      ChannelPreferenceData._(text, voice, message);

  @override
  List<Object?> get props => [text, voice, errorMessage];
}
