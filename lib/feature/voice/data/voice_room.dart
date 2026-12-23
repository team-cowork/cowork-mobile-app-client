import 'package:equatable/equatable.dart';

/// 음성 방(LiveKit) 연결 하나.
///
/// Bloc 이 LiveKit 타입을 직접 다루지 않게 쓰는 기능만 좁혀 둔다. LiveKit 은 네이티브
/// WebRTC 위에서 돌아 테스트에서 띄울 수 없어, 테스트는 가짜 방을 넣는다. 실제 구현은
/// `LiveKitVoiceRoom` 이다. 한 번 나간 방은 다시 쓰지 않고 새로 만든다.
abstract interface class VoiceRoom {
  /// [url] 의 방에 [token] 으로 들어간다. 실패하면 던진다.
  ///
  /// [bitrate] 가 있으면 마이크를 그 bps 로 보낸다.
  Future<void> connect(String url, String token, {int? bitrate});

  /// 지금 방 모습.
  VoiceRoomSnapshot get snapshot;

  /// 사람이 드나들거나, 말하거나, 마이크를 끄고 켤 때마다 새 모습을 보낸다. 연결이
  /// 끊기면 닫힌다. [disconnect] 로 나가도 닫힌다.
  Stream<VoiceRoomSnapshot> get changes;

  /// 내 마이크를 켜거나 끈다. 켤 때 기기 권한을 묻고, 거절되면 던진다.
  Future<void> setMicrophoneEnabled(bool enabled);

  /// 방에서 나가고 자원을 놓는다.
  ///
  /// [connect] 가 끝나기 전에 부르면 LiveKit 은 서버에 퇴장 신호를 보내지 않는다. 서버는
  /// 그 연결을 뒤늦게 맺고 한동안 참여자로 남겨 둔다. 그래서 쓰는 쪽은 되도록
  /// [connect] 가 끝나길 기다린 뒤 부른다.
  Future<void> disconnect();
}

/// 방 안 모습.
class VoiceRoomSnapshot extends Equatable {
  const VoiceRoomSnapshot({this.members = const [], this.canSpeak = false});

  /// 방에 있는 사람. 내가 맨 앞이다.
  final List<VoiceRoomMember> members;

  /// 내가 마이크를 켤 수 있는지. 서버가 토큰에 말하기 권한을 넣었을 때만 참이다.
  final bool canSpeak;

  @override
  List<Object?> get props => [members, canSpeak];
}

/// 방에 있는 한 사람.
class VoiceRoomMember extends Equatable {
  const VoiceRoomMember({
    required this.userId,
    this.speaking = false,
    this.muted = false,
    this.isLocal = false,
  });

  /// 서버는 LiveKit identity 에 사용자 id 를 넣는다.
  final int userId;

  /// 지금 말하고 있는지.
  final bool speaking;

  /// 마이크가 꺼져 있는지.
  final bool muted;

  /// 나인지.
  final bool isLocal;

  @override
  List<Object?> get props => [userId, speaking, muted, isLocal];
}
