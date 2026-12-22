import 'package:cowork_app/feature/voice/data/voice_room.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'voice_test_server.dart';

void main() {
  test('입장하면 voice 서비스에서 LiveKit 토큰과 주소를 받는다', () async {
    final gateway = FakeVoiceGateway();

    final session = await voiceRepositoryOf(gateway).join(10);

    expect(gateway.calls, ['POST /voice/voice/channels/10/join']);
    expect(session.token, 'lk-token');
    expect(session.livekitUrl, 'wss://livekit.test');
    expect(session.bitrate, 32000);
  });

  test('게이트웨이가 data 로 감싸도 입장 응답을 읽는다', () async {
    final gateway = FakeVoiceGateway();
    gateway.joinBody = {'data': gateway.joinBody};

    final session = await voiceRepositoryOf(gateway).join(10);

    expect(session.token, 'lk-token');
  });

  test('비트레이트가 null 이면 null 로 둔다', () async {
    final gateway = FakeVoiceGateway()..joinBody['bitrate'] = null;

    final session = await voiceRepositoryOf(gateway).join(10);

    expect(session.bitrate, isNull);
  });

  test('토큰이나 주소가 빠진 입장 응답은 던진다', () async {
    final noToken = FakeVoiceGateway()..joinBody.remove('token');
    final noUrl = FakeVoiceGateway()..joinBody.remove('livekit_url');

    await expectLater(
      voiceRepositoryOf(noToken).join(10),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      voiceRepositoryOf(noUrl).join(10),
      throwsA(isA<FormatException>()),
    );
  });

  test('입장을 거절하면 던진다', () async {
    final gateway = FakeVoiceGateway()..failJoin = (403, '음성 채널 연결 권한이 없습니다.');

    await expectLater(
      voiceRepositoryOf(gateway).join(10),
      throwsA(isA<DioException>()),
    );
  });

  test('나가기는 voice 서비스에 퇴장을 알린다', () async {
    final gateway = FakeVoiceGateway();

    await voiceRepositoryOf(gateway).leave(10);

    expect(gateway.calls, ['POST /voice/voice/channels/10/leave']);
  });

  test('참여자는 사용자 id 만 순서대로 돌려준다', () async {
    final gateway = FakeVoiceGateway()..participants = [3, 2];

    final userIds = await voiceRepositoryOf(gateway).fetchParticipants(10);

    expect(gateway.calls, ['GET /voice/voice/channels/10/participants']);
    expect(userIds, [3, 2]);
  });

  test('아무도 없으면 빈 목록이다', () async {
    final gateway = FakeVoiceGateway()..participants = [];

    expect(await voiceRepositoryOf(gateway).fetchParticipants(10), isEmpty);
  });

  test('방 모습의 기본값은 아무도 없고 말할 수 없다', () {
    const snapshot = VoiceRoomSnapshot();

    expect(snapshot.members, isEmpty);
    expect(snapshot.canSpeak, isFalse);
  });
}
