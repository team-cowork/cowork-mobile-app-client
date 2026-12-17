import 'package:cowork_app/feature/chat/data/model/message_socket_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('수정 이벤트에 고친 내용이 없거나 글이 아니면 버린다', () {
    for (final data in [
      {'messageId': 'm1'},
      {'messageId': 'm1', 'content': 3},
      {'content': '고친 내용'},
    ]) {
      expect(
        MessageSocketEvent.from((name: 'message:edited', data: data)),
        isNull,
        reason: '$data',
      );
    }
  });

  test('반응 이벤트는 달았는지 뗐는지와 바뀐 뒤 수를 읽는다', () {
    const data = {
      'messageId': 'm1',
      'channelId': 10,
      'emoji': '👍',
      'userId': 2,
      'count': 3,
    };

    final added = MessageSocketEvent.from((
      name: 'message:reaction:added',
      data: data,
    ));
    final removed = MessageSocketEvent.from((
      name: 'message:reaction:removed',
      data: data,
    ));

    expect(
      added,
      isA<ReactionChanged>()
          .having((e) => e.messageId, 'messageId', 'm1')
          .having((e) => e.channelId, 'channelId', 10)
          .having((e) => e.emoji, 'emoji', '👍')
          .having((e) => e.userId, 'userId', 2)
          .having((e) => e.count, 'count', 3)
          .having((e) => e.added, 'added', isTrue),
    );
    expect(
      removed,
      isA<ReactionChanged>().having((e) => e.added, 'added', false),
    );
  });

  test('반응 이벤트에 필드가 빠졌거나 타입이 다르면 버린다', () {
    for (final data in <Map<String, dynamic>>[
      {'messageId': 'm1', 'channelId': 10, 'emoji': '👍', 'userId': 2},
      {
        'messageId': 'm1',
        'channelId': '10',
        'emoji': '👍',
        'userId': 2,
        'count': 1,
      },
    ]) {
      expect(
        MessageSocketEvent.from((name: 'message:reaction:added', data: data)),
        isNull,
        reason: '$data',
      );
    }
  });

  test('고정 이벤트는 고정·해제를 구분하고, 채널 id 가 없으면 버린다', () {
    expect(
      MessageSocketEvent.from((
        name: 'message:pinned',
        data: {'messageId': 'm1', 'channelId': 10},
      )),
      isA<PinChanged>().having((e) => e.pinned, 'pinned', isTrue),
    );
    expect(
      MessageSocketEvent.from((
        name: 'message:unpinned',
        data: {'messageId': 'm1', 'channelId': 10},
      )),
      isA<PinChanged>().having((e) => e.pinned, 'pinned', isFalse),
    );
    expect(
      MessageSocketEvent.from((
        name: 'message:pinned',
        data: {'messageId': 'm1'},
      )),
      isNull,
    );
  });

  test('새 메시지 payload 의 반응은 저장된 꼴(userIds)이어도 읽는다', () {
    final event = MessageSocketEvent.from((
      name: 'message',
      data: {
        '_id': 'm1',
        'channelId': 10,
        'authorId': 2,
        'content': '안녕',
        'createdAt': '2026-10-23T05:00:00.000Z',
        'reactions': [
          {
            'emoji': '👍',
            'userIds': [1, 2],
          },
        ],
      },
    ));

    final reaction = (event! as MessageReceived).message.reactions.single;
    expect(reaction.count, 2);
    expect(reaction.myReaction, isFalse);
  });
}
