import 'dart:async';

import 'package:cowork_app/feature/notifications/data/model/push_message_data.dart';
import 'package:cowork_app/feature/notifications/data/repositories/push_message_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'push_test_messages.dart';

void main() {
  late FakePushMessages messages;
  late int myId;
  late PushMessageRepository repository;
  late List<PushMessageData> received;
  late List<PushMessageData> opened;

  setUp(() {
    messages = FakePushMessages();
    myId = 7;
    repository = PushMessageRepository(
      messages,
      myAccountId: () async => myId,
      maxSeenEvents: 3,
    );
    received = [];
    opened = [];
    repository.received.listen(received.add);
    repository.opened.listen(opened.add);
  });

  tearDown(() => repository.dispose());

  test('data 를 풀어 지금 계정의 푸시를 흘린다', () async {
    repository.start();

    messages.foregroundController.add(push());
    await pumpEventQueue();

    expect(received, [
      const PushMessageData(
        eventId: 'e1',
        accountId: 7,
        title: '새 메시지',
        body: '안녕하세요',
      ),
    ]);
  });

  group('계정 확인', () {
    test('accountId 가 지금 계정과 다르면 버린다', () async {
      repository.start();

      messages.foregroundController.add(push(accountId: '8'));
      messages.openedController.add(push(accountId: '8'));
      await pumpEventQueue();

      expect(received, isEmpty);
      expect(opened, isEmpty);
    });

    test('accountId 가 없거나 숫자가 아니면 버린다', () async {
      repository.start();

      messages.foregroundController
        ..add(push(accountId: null))
        ..add(push(eventId: 'e2', accountId: 'abc'));
      await pumpEventQueue();

      expect(received, isEmpty);
    });

    test('내 계정 id 를 못 읽으면 버린다', () async {
      repository = PushMessageRepository(
        messages,
        myAccountId: () async => throw StateError('모름'),
      );
      repository.received.listen(received.add);
      repository.start();

      messages.foregroundController.add(push());
      await pumpEventQueue();

      expect(received, isEmpty);
    });

    test('계정을 확인하는 동안 로그아웃했으면 버린다', () async {
      final me = Completer<int>();
      repository = PushMessageRepository(
        messages,
        myAccountId: () => me.future,
      );
      repository.received.listen(received.add);
      repository.start();

      messages.foregroundController.add(push());
      await pumpEventQueue();
      repository.stop();
      me.complete(7);
      await pumpEventQueue();

      expect(received, isEmpty);
    });

    test('로그아웃한 동안 온 푸시는 듣지 않는다', () async {
      repository
        ..start()
        ..stop();

      messages.foregroundController.add(push());
      await pumpEventQueue();

      expect(received, isEmpty);
    });
  });

  group('중복 제거', () {
    test('이미 보여 준 eventId 는 다시 흘리지 않는다', () async {
      repository.start();

      messages.foregroundController
        ..add(push())
        ..add(push())
        ..add(push(eventId: 'e2'));
      await pumpEventQueue();

      expect([for (final m in received) m.eventId], ['e1', 'e2']);
    });

    test('eventId 가 없으면 중복인지 알 수 없어 그대로 흘린다', () async {
      repository.start();

      messages.foregroundController
        ..add(push(eventId: null))
        ..add(push(eventId: null));
      await pumpEventQueue();

      expect(received, hasLength(2));
    });

    test('기억하는 eventId 수에 상한이 있어 오래된 것부터 잊는다', () async {
      repository.start();

      for (final id in ['e1', 'e2', 'e3', 'e4', 'e1']) {
        messages.foregroundController.add(push(eventId: id));
      }
      await pumpEventQueue();

      // 상한 3: e4 를 기억하면서 e1 을 잊어, 다시 온 e1 을 보여 준다.
      expect(
        [for (final m in received) m.eventId],
        ['e1', 'e2', 'e3', 'e4', 'e1'],
      );
    });

    test('로그아웃하면 기억한 eventId 를 비운다', () async {
      repository.start();
      messages.foregroundController.add(push());
      await pumpEventQueue();

      repository
        ..stop()
        ..start();
      messages.foregroundController.add(push());
      await pumpEventQueue();

      expect(received, hasLength(2));
    });
  });

  group('눌렀을 때', () {
    test('백그라운드에서 누른 내 푸시를 흘리고, 같은 이벤트는 앞에서 다시 보여 주지 않는다', () async {
      repository.start();

      messages.openedController.add(push());
      await pumpEventQueue();
      messages.foregroundController.add(push());
      await pumpEventQueue();

      expect([for (final m in opened) m.eventId], ['e1']);
      expect(received, isEmpty);
    });

    test('이미 본 이벤트를 눌러도 이동은 한다', () async {
      repository.start();

      messages.foregroundController.add(push());
      await pumpEventQueue();
      messages.openedController.add(push());
      await pumpEventQueue();

      expect(opened, hasLength(1));
    });

    test('앱을 켠 푸시는 로그인한 뒤 한 번만 흘린다', () async {
      messages.initialData = push();

      repository.start();
      await pumpEventQueue();
      repository
        ..stop()
        ..start();
      await pumpEventQueue();

      expect(messages.initialCalls, 1);
      expect([for (final m in opened) m.eventId], ['e1']);
    });

    test('앱을 켠 푸시가 opened 로도 오면 한 번만 흘린다', () async {
      messages.initialData = push();

      repository.start();
      messages.openedController.add(push());
      await pumpEventQueue();

      expect(opened, hasLength(1));
    });

    test('앱을 켠 푸시를 확인하는 동안 로그아웃했으면 다음 로그인 때 다시 처리한다', () async {
      final me = Completer<int>();
      repository = PushMessageRepository(
        messages,
        myAccountId: () => me.future,
      );
      repository.opened.listen(opened.add);
      messages.initialData = push();

      repository.start();
      await pumpEventQueue();
      repository.stop();
      me.complete(7);
      await pumpEventQueue();
      expect(opened, isEmpty);

      repository.start();
      await pumpEventQueue();

      expect(messages.initialCalls, 2);
      expect(opened, hasLength(1));
    });

    test('내 계정 id 를 못 읽어 앱을 켠 푸시를 못 정했으면 다음 로그인 때 다시 처리한다', () async {
      var fail = true;
      repository = PushMessageRepository(
        messages,
        myAccountId: () async => fail ? throw StateError('모름') : 7,
      );
      repository.opened.listen(opened.add);
      messages.initialData = push();

      repository.start();
      await pumpEventQueue();
      expect(opened, isEmpty);

      fail = false;
      repository
        ..stop()
        ..start();
      await pumpEventQueue();

      expect(opened, hasLength(1));
    });

    test('앱을 켠 푸시가 다른 계정 것이면 버린다', () async {
      messages.initialData = push(accountId: '8');

      repository.start();
      await pumpEventQueue();

      expect(opened, isEmpty);
    });
  });

  test('멈추면 stopped 를 흘리고 isRunning 이 꺼진다', () async {
    var stops = 0;
    repository.stopped.listen((_) => stops++);

    repository.start();
    expect(repository.isRunning, isTrue);
    repository.stop();
    await pumpEventQueue();

    expect(repository.isRunning, isFalse);
    expect(stops, 1);
  });
}
