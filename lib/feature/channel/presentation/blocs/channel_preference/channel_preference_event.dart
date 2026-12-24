part of 'channel_preference_bloc.dart';

sealed class ChannelPreferenceEvent extends Equatable {
  const ChannelPreferenceEvent();

  /// 채널 종류와 설정을 처음 불러온다. 다시 시도에도 쓴다.
  const factory ChannelPreferenceEvent.requested() = ChannelPreferenceRequested;

  /// 슬로우 모드 간격(초)을 바꾼다. 0 이면 끈다. 텍스트 채널에만 있다.
  const factory ChannelPreferenceEvent.slowmodeChanged(int seconds) =
      ChannelPreferenceSlowmodeChanged;

  /// 음성 비트레이트(bps)를 바꾼다. 음성 채널에만 있다.
  const factory ChannelPreferenceEvent.bitrateChanged(int bitrate) =
      ChannelPreferenceBitrateChanged;

  /// 최대 참여 인원을 바꾼다. 0 이면 제한하지 않는다. 음성 채널에만 있다.
  const factory ChannelPreferenceEvent.maxParticipantsChanged(int count) =
      ChannelPreferenceMaxParticipantsChanged;

  @override
  List<Object?> get props => [];
}

final class ChannelPreferenceRequested extends ChannelPreferenceEvent {
  const ChannelPreferenceRequested();
}

final class ChannelPreferenceSlowmodeChanged extends ChannelPreferenceEvent {
  const ChannelPreferenceSlowmodeChanged(this.seconds);

  final int seconds;

  @override
  List<Object?> get props => [seconds];
}

final class ChannelPreferenceBitrateChanged extends ChannelPreferenceEvent {
  const ChannelPreferenceBitrateChanged(this.bitrate);

  final int bitrate;

  @override
  List<Object?> get props => [bitrate];
}

final class ChannelPreferenceMaxParticipantsChanged
    extends ChannelPreferenceEvent {
  const ChannelPreferenceMaxParticipantsChanged(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}
