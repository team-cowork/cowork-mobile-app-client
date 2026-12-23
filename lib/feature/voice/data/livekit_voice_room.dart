import 'dart:async';

import 'package:livekit_client/livekit_client.dart';

import 'voice_room.dart';

/// LiveKit 으로 만든 [VoiceRoom].
///
/// 방 이벤트를 받을 때마다 [snapshot] 을 다시 읽어 [changes] 로 보낸다. 어떤 이벤트가
/// 무엇을 바꾸는지 따로 따지지 않고 늘 방 전체를 다시 읽는다. 음성 방은 사람이 적어
/// 그 편이 단순하고 틀릴 곳이 적다.
///
/// 네이티브 WebRTC 가 있어야 돌아 단위 테스트로는 검증하지 않는다. 실기기에서 확인한다.
class LiveKitVoiceRoom implements VoiceRoom {
  Room? _room;
  EventsListener<RoomEvent>? _listener;
  final _changes = StreamController<VoiceRoomSnapshot>.broadcast();

  @override
  Future<void> connect(String url, String token, {int? bitrate}) async {
    final room = _room = Room(
      roomOptions: RoomOptions(
        defaultAudioPublishOptions: AudioPublishOptions(
          encoding: bitrate == null ? null : AudioEncoding(maxBitrate: bitrate),
        ),
      ),
    );
    _listener = room.createListener()
      ..listen((event) {
        if (_changes.isClosed) return;
        // 끊긴 방은 여기서 놓지 않는다. 이 이벤트를 보내는 중인 방이라, 정리는
        // 쓰는 쪽이 [disconnect] 를 불러 한다.
        if (event is RoomDisconnectedEvent) {
          unawaited(_changes.close());
        } else {
          _changes.add(snapshot);
        }
      });
    await room.connect(url, token);
    // 들어가는 사이 [disconnect] 가 불렸으면 LiveKit 이 연결을 끝까지 맺을 수 있다.
    // 아무도 쥐지 않은 방이 소리를 계속 받지 않게 여기서 닫는다.
    if (_room != room) {
      await room.disconnect();
      await room.dispose();
      throw StateError('음성 방에 들어가는 중에 나갔다.');
    }
  }

  @override
  VoiceRoomSnapshot get snapshot {
    final room = _room;
    final local = room?.localParticipant;
    if (room == null || local == null) return const VoiceRoomSnapshot();
    return VoiceRoomSnapshot(
      members: [
        for (final Participant participant in [
          local,
          ...room.remoteParticipants.values,
        ])
          if (int.tryParse(participant.identity) case final userId?)
            VoiceRoomMember(
              userId: userId,
              speaking: participant.isSpeaking,
              muted: !participant.isMicrophoneEnabled(),
              isLocal: participant == local,
            ),
      ],
      canSpeak: _canPublishMicrophone(local.permissions),
    );
  }

  /// 서버는 말하기 권한이 있을 때만 토큰 송출 목록에 마이크를 넣는다. 목록이 비어
  /// 있으면서 송출이 허용되면 LiveKit 은 모든 종류를 허용한다.
  static bool _canPublishMicrophone(ParticipantPermissions permissions) =>
      permissions.canPublish &&
      (permissions.canPublishSources.isEmpty ||
          permissions.canPublishSources.any(
            (source) => source.name == 'MICROPHONE',
          ));

  @override
  Stream<VoiceRoomSnapshot> get changes => _changes.stream;

  @override
  Future<void> setMicrophoneEnabled(bool enabled) async {
    await _room?.localParticipant?.setMicrophoneEnabled(enabled);
  }

  @override
  Future<void> disconnect() async {
    final room = _room;
    final listener = _listener;
    _room = null;
    _listener = null;
    await room?.disconnect();
    await listener?.dispose();
    await room?.dispose();
    if (!_changes.isClosed) await _changes.close();
  }
}
