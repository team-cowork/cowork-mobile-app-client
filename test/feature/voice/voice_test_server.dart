import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/voice/data/repositories/voice_repository.dart';
import 'package:cowork_app/feature/voice/data/voice_room.dart';
import 'package:dio/dio.dart';

/// 음성 채널 테스트용 가짜 게이트웨이.
///
/// voice 서비스의 입장·퇴장·참여자 조회와 user 서비스의 이름 조회만 흉내 낸다. 채널 10
/// 에 사용자 2(도윤)가 이미 들어가 있다. 모르는 경로는 404 로 답해 엉뚱한 요청을 드러낸다.
class FakeVoiceGateway implements HttpClientAdapter {
  /// 받은 요청 (`메서드 경로`).
  final List<String> calls = [];

  /// `GET /voice/channels/10/participants` 가 돌려줄 사용자 id.
  List<int> participants = [2];

  /// 사용자 id → 이름. 없는 id 는 빈 이름이다.
  final users = <int, String>{1: '나', 2: '도윤', 3: '서연'};

  /// 입장 응답 본문. 테스트에서 바꿔 빠진 필드를 본다.
  Map<String, dynamic> joinBody = {
    'token': 'lk-token',
    'livekit_url': 'wss://livekit.test',
    'session_id': 's1',
    'room_name': 'voice-10',
    'bitrate': 32000,
  };

  /// 걸어 두면 해당 요청을 이 (상태 코드, 사유)로 거절한다.
  (int, String)? failJoin;
  (int, String)? failLeave;
  (int, String)? failParticipants;
  (int, String)? failNames;

  /// 걸어 두면 끝낼 때까지 입장 응답을 붙잡아 둔다.
  Completer<void>? holdJoin;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    final path = uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    return switch (call) {
      'POST /voice/voice/channels/10/join' => await _join(),
      'POST /voice/voice/channels/10/leave' => _fail(failLeave) ?? _empty(),
      'GET /voice/voice/channels/10/participants' =>
        _fail(failParticipants) ??
            _ok({
              'data': {
                'channel_id': 10,
                'room_name': 'voice-10',
                'participants': [
                  for (final id in participants)
                    {'user_id': id, 'joined_at': '2026-12-22T01:00:00Z'},
                ],
              },
            }),
      'GET /user/users/batch' =>
        _fail(failNames) ??
            _ok({
              'users': [
                for (final id in uri.queryParameters['ids']!.split(','))
                  {'id': int.parse(id), 'name': users[int.parse(id)] ?? ''},
              ],
            }),
      _ => ResponseBody.fromString('', 404),
    };
  }

  Future<ResponseBody> _join() async {
    await holdJoin?.future;
    return _fail(failJoin) ?? _ok(joinBody);
  }

  ResponseBody? _fail((int, String)? failure) => failure == null
      ? null
      : ResponseBody.fromString(
          jsonEncode({'message': failure.$2}),
          failure.$1,
          headers: _jsonHeaders,
        );

  ResponseBody _ok(Object body) =>
      ResponseBody.fromString(jsonEncode(body), 200, headers: _jsonHeaders);

  ResponseBody _empty() => ResponseBody.fromString('', 204);

  static const _jsonHeaders = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  @override
  void close({bool force = false}) {}
}

Dio _dio(FakeVoiceGateway gateway, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = gateway;

VoiceRepository voiceRepositoryOf(FakeVoiceGateway gateway) =>
    VoiceRepository.withDio(_dio(gateway, 'voice'));

ProfileRepository voiceProfileRepositoryOf(FakeVoiceGateway gateway) =>
    ProfileRepository.withDio(_dio(gateway, 'user'));

/// LiveKit 대신 쓰는 가짜 음성 방. 들어가면 나(사용자 1)와 [others] 가 방에 있다.
class FakeVoiceRoom implements VoiceRoom {
  FakeVoiceRoom({List<int>? others, this.canSpeak = true})
    : others = others ?? [2];

  /// 나 말고 방에 있는 사용자 id.
  final List<int> others;

  /// 서버가 말하기 권한을 줬는지.
  bool canSpeak;

  /// connect 에 넘어온 (주소, 토큰, 비트레이트).
  (String, String, int?)? connectedWith;

  /// 걸어 두면 connect 가 이 오류로 실패한다.
  Object? connectError;

  /// 걸어 두면 끝낼 때까지 connect 를 붙잡아 둔다.
  Completer<void>? holdConnect;

  /// 걸어 두면 마이크를 켜고 끌 때 이 오류로 실패한다.
  Object? micError;

  /// 걸어 두면 끝낼 때까지 마이크 전환을 붙잡아 둔다.
  Completer<void>? holdMic;

  bool micEnabled = false;
  bool disconnected = false;

  /// connect 가 끝나기 전에 disconnect 가 불렸는지. 실제 LiveKit 은 이때 서버에 퇴장
  /// 신호를 보내지 않아, 서버에 참여자가 한동안 남는다.
  bool disconnectedWhileConnecting = false;
  bool _connecting = false;

  /// 걸어 두면 disconnect 할 때 부른다. 퇴장 알림과의 순서를 볼 때 쓴다.
  void Function()? onDisconnect;

  /// 지금 말하는 사용자 id.
  final speaking = <int>{};

  /// 마이크를 끈 다른 사용자 id.
  final mutedOthers = <int>{};

  final _changes = StreamController<VoiceRoomSnapshot>.broadcast();

  @override
  Future<void> connect(String url, String token, {int? bitrate}) async {
    connectedWith = (url, token, bitrate);
    _connecting = true;
    try {
      await holdConnect?.future;
    } finally {
      _connecting = false;
    }
    if (connectError case final error?) throw error;
  }

  @override
  VoiceRoomSnapshot get snapshot => disconnected
      ? const VoiceRoomSnapshot()
      : VoiceRoomSnapshot(
          members: [
            VoiceRoomMember(
              userId: 1,
              speaking: speaking.contains(1),
              muted: !micEnabled,
              isLocal: true,
            ),
            for (final id in others)
              VoiceRoomMember(
                userId: id,
                speaking: speaking.contains(id),
                muted: mutedOthers.contains(id),
              ),
          ],
          canSpeak: canSpeak,
        );

  @override
  Stream<VoiceRoomSnapshot> get changes => _changes.stream;

  /// 방에 무언가 바뀌었다고 알린다.
  void notify() => _changes.add(snapshot);

  /// 내가 나가지 않았는데 연결이 끊긴다.
  Future<void> drop() => _changes.close();

  /// setMicrophoneEnabled 를 부른 횟수.
  int micCalls = 0;

  @override
  Future<void> setMicrophoneEnabled(bool enabled) async {
    micCalls++;
    await holdMic?.future;
    if (micError case final error?) throw error;
    micEnabled = enabled;
  }

  @override
  Future<void> disconnect() async {
    if (_connecting) disconnectedWhileConnecting = true;
    onDisconnect?.call();
    disconnected = true;
    if (!_changes.isClosed) await _changes.close();
  }
}
