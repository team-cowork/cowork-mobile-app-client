import 'package:equatable/equatable.dart';

/// `GET/PUT /preferences/text-channel/{id}` 의 텍스트 채널 설정.
class TextChannelPreference extends Equatable {
  const TextChannelPreference({this.slowmodeSeconds = 0});

  factory TextChannelPreference.fromJson(Map<String, dynamic> json) {
    final seconds = json['slowmode_seconds'];
    return TextChannelPreference(slowmodeSeconds: seconds is int ? seconds : 0);
  }

  /// 슬로우 모드 간격(초). 0 이면 꺼져 있다. 정한 적 없어도 0 이다.
  final int slowmodeSeconds;

  @override
  List<Object?> get props => [slowmodeSeconds];
}

/// `GET/PUT /preferences/voice-channel/{id}` 의 음성 채널 설정.
class VoiceChannelPreference extends Equatable {
  const VoiceChannelPreference({this.bitrate, this.maxParticipants = 0});

  factory VoiceChannelPreference.fromJson(Map<String, dynamic> json) {
    final bitrate = json['bitrate'];
    final maxParticipants = json['max_participants'];
    return VoiceChannelPreference(
      bitrate: bitrate is int ? bitrate : null,
      maxParticipants: maxParticipants is int ? maxParticipants : 0,
    );
  }

  /// 오디오 송신 비트레이트(bps). 정한 적 없으면 null 이고 클라이언트 기본값을 쓴다.
  final int? bitrate;

  /// 동시 입장 최대 인원. 0 이면 제한하지 않는다. 정한 적 없어도 0 이다.
  final int maxParticipants;

  VoiceChannelPreference copyWith({int? bitrate, int? maxParticipants}) =>
      VoiceChannelPreference(
        bitrate: bitrate ?? this.bitrate,
        maxParticipants: maxParticipants ?? this.maxParticipants,
      );

  @override
  List<Object?> get props => [bitrate, maxParticipants];
}
