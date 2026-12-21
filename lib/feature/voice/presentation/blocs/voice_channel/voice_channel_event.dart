part of 'voice_channel_bloc.dart';

sealed class VoiceChannelEvent extends Equatable {
  const VoiceChannelEvent();

  /// 화면을 열었다. 지금 참여자를 읽는다.
  const factory VoiceChannelEvent.started() = VoiceChannelStarted;

  /// 참여하기를 눌렀다.
  const factory VoiceChannelEvent.joinRequested() = VoiceChannelJoinRequested;

  /// 나가기를 눌렀다.
  const factory VoiceChannelEvent.leaveRequested() = VoiceChannelLeaveRequested;

  /// 마이크 버튼을 눌렀다.
  const factory VoiceChannelEvent.micToggled() = VoiceChannelMicToggled;

  @override
  List<Object?> get props => [];
}

final class VoiceChannelStarted extends VoiceChannelEvent {
  const VoiceChannelStarted();
}

final class VoiceChannelJoinRequested extends VoiceChannelEvent {
  const VoiceChannelJoinRequested();
}

final class VoiceChannelLeaveRequested extends VoiceChannelEvent {
  const VoiceChannelLeaveRequested();
}

final class VoiceChannelMicToggled extends VoiceChannelEvent {
  const VoiceChannelMicToggled();
}

/// 방 모습이 바뀌었다.
final class _VoiceRoomChanged extends VoiceChannelEvent {
  const _VoiceRoomChanged(this.snapshot);

  final VoiceRoomSnapshot snapshot;

  @override
  List<Object?> get props => [snapshot];
}

/// 내가 나가지 않았는데 방 연결이 끊겼다.
final class _VoiceRoomDisconnected extends VoiceChannelEvent {
  const _VoiceRoomDisconnected();
}
