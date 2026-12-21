part of 'voice_channel_bloc.dart';

/// 음성 방 연결 단계.
enum VoiceConnection { idle, connecting, connected }

/// 음성 채널 화면 상태.
///
/// 참여 전에는 서버가 알려 준 참여자를, 참여 중에는 방에서 받은 참여자를 보인다.
class VoiceChannelState extends Equatable {
  const VoiceChannelState({
    this.connection = VoiceConnection.idle,
    this.participants = const [],
    this.canSpeak = false,
    this.micEnabled = false,
    this.errorMessage,
  });

  final VoiceConnection connection;
  final List<VoiceParticipant> participants;

  /// 마이크를 켤 수 있는지. 참여 중이고 서버가 말하기 권한을 줬을 때만 참이다.
  final bool canSpeak;

  /// 내 마이크가 켜져 있는지.
  final bool micEnabled;

  /// 한 번 알릴 실패 사유. 다음 상태에서 지워진다.
  final String? errorMessage;

  VoiceChannelState copyWith({
    VoiceConnection? connection,
    List<VoiceParticipant>? participants,
    bool? canSpeak,
    bool? micEnabled,
    String? errorMessage,
  }) => VoiceChannelState(
    connection: connection ?? this.connection,
    participants: participants ?? this.participants,
    canSpeak: canSpeak ?? this.canSpeak,
    micEnabled: micEnabled ?? this.micEnabled,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    connection,
    participants,
    canSpeak,
    micEnabled,
    errorMessage,
  ];
}
