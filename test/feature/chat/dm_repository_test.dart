import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dm_test_server.dart';

void main() {
  test('대화 목록은 서버가 준 순서대로 마지막 메시지와 읽지 않은 수를 담는다', () async {
    final gateway = FakeDmGateway(
      conversations: [
        dmJson(11, 2, content: '두 번째', unreadCount: 3),
        dmJson(12, 3, content: null),
      ],
    );

    final conversations = await dmRepositoryOf(gateway).fetchConversations();

    expect(gateway.calls, ['GET /chat/chat/dms']);
    expect(conversations.map((c) => c.channelId), [11, 12]);
    expect(conversations.first.otherUserId, 2);
    expect(conversations.first.unreadCount, 3);
    expect(conversations.first.lastMessage?.content, '두 번째');
    expect(conversations.last.lastMessage, isNull);
  });

  test('상대를 알 수 없는 대화도 읽는다', () async {
    final gateway = FakeDmGateway(
      conversations: [
        {'channelId': 13, 'otherUserId': null, 'unreadCount': 0},
      ],
    );

    final conversations = await dmRepositoryOf(gateway).fetchConversations();

    expect(conversations.single.otherUserId, isNull);
  });

  test('숨기기는 대화 채널 경로로 DELETE 를 보낸다', () async {
    final gateway = FakeDmGateway();

    await dmRepositoryOf(gateway).hideConversation(11);

    expect(gateway.calls, ['DELETE /chat/chat/dms/11']);
  });

  test('열기는 상대 id 를 보내고 DM 채널 id 를 돌려준다', () async {
    final gateway = FakeDmGateway();

    final channelId = await dmRepositoryOf(gateway).openConversation(2);

    expect(gateway.bodies['POST /channel/dms'], {'targetUserId': 2});
    expect(channelId, 77);
  });

  test('차단 목록은 감싼 응답의 id 배열을 읽는다', () async {
    final gateway = FakeDmGateway()..blockedIds.addAll([2, 5]);

    final ids = await dmRepositoryOf(gateway).fetchBlockedUserIds();

    expect(gateway.calls, ['GET /chat/chat/block']);
    expect(ids, {2, 5});
  });

  test('차단 목록이 비어 있으면 빈 집합이다', () async {
    final ids = await dmRepositoryOf(FakeDmGateway()).fetchBlockedUserIds();

    expect(ids, isEmpty);
  });

  test('차단과 해제는 상대 id 경로로 POST·DELETE 를 보낸다', () async {
    final gateway = FakeDmGateway();
    final repository = dmRepositoryOf(gateway);

    await repository.blockUser(2);
    await repository.unblockUser(2);

    expect(gateway.calls, [
      'POST /chat/chat/block/2',
      'DELETE /chat/chat/block/2',
    ]);
  });

  test('서버가 차단을 거절하면 던진다', () async {
    final gateway = FakeDmGateway()..failing = 'POST /chat/chat/block/2';

    await expectLater(
      dmRepositoryOf(gateway).blockUser(2),
      throwsA(isA<DioException>()),
    );
  });
}
