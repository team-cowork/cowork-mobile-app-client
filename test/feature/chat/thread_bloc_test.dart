import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/chat/domain/chat_message.dart';
import 'package:cowork_app/feature/chat/domain/message_thread.dart';
import 'package:cowork_app/feature/chat/presentation/blocs/thread/thread_bloc.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../channel/chat_test_server.dart';
import 'channel_message_test_server.dart';

/// 부모 메시지 `m1`(서연, "첫 번째") 의 스레드. 답글은 민재 → 도윤 순으로 최신순이다.
FakeMessageGateway _gateway() => FakeMessageGateway(
  replies: [
    messageJson('r2', 4, '두 번째 답글', parentMessageId: 'm1'),
    messageJson('r1', 2, '첫 번째 답글', parentMessageId: 'm1'),
  ],
);

ThreadBloc _bloc(
  FakeMessageGateway gateway,
  FakeChatSocket socket, {
  Duration confirmTimeout = const Duration(seconds: 10),
}) => ThreadBloc(
  channelId: 10,
  parentMessageId: 'm1',
  channelRepository: ChannelRepository.withDio(messageDio(gateway, 'channel')),
  messageRepository: MessageRepository.withDio(
    chat: messageDio(gateway, 'chat'),
  ),
  profileRepository: ProfileRepository.withDio(messageDio(gateway, 'user')),
  socket: socket,
  confirmTimeout: confirmTimeout,
);

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<ThreadBloc> _loaded(
  FakeMessageGateway gateway,
  FakeChatSocket socket, {
  Duration confirmTimeout = const Duration(seconds: 10),
}) async {
  final bloc = _bloc(gateway, socket, confirmTimeout: confirmTimeout)
    ..add(const ThreadEvent.requested());
  await bloc.stream.firstWhere((s) => s is AsyncSuccess<ThreadConversation>);
  await pumpEventQueue();
  gateway.calls.clear();
  return bloc;
}

ThreadConversation _conversation(ThreadBloc bloc) =>
    (bloc.state as AsyncSuccess<ThreadConversation>).data;

MessageThread _data(ThreadBloc bloc) => _conversation(bloc).thread;

List<String> _replyTexts(ThreadBloc bloc) => [
  for (final reply in _data(bloc).replies) reply.text,
];

Map<String, dynamic> _reply(
  String id,
  int authorId,
  String content, {
  String? clientMessageId,
  String? parentMessageId = 'm1',
  int channelId = 10,
}) => messageJson(
  id,
  authorId,
  content,
  channelId: channelId,
  clientMessageId: clientMessageId,
  parentMessageId: parentMessageId,
);

void main() {
  test('부모 메시지와 답글을 오래된 순으로 작성자 이름과 함께 보여 준다', () async {
    final gateway = _gateway();
    final socket = FakeChatSocket();
    final bloc = _bloc(gateway, socket)..add(const ThreadEvent.requested());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s is AsyncSuccess<ThreadConversation>);
    await pumpEventQueue();

    final thread = _data(bloc);
    expect(thread.channelName, '백엔드');
    expect(thread.rootMessage.text, '첫 번째');
    expect(thread.rootMessage.author.name, '서연');
    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글']);
    expect([for (final r in thread.replies) r.author.name], ['도윤', '민재']);
    expect(socket.joinedChannels, {10});
    expect(
      gateway.calls,
      containsAll([
        'GET /channel/channels/10',
        'GET /chat/chat/channels/10/messages?around=m1',
        'GET /chat/chat/channels/10/messages?parentMessageId=m1',
      ]),
    );
  });

  test('답글이 없어도 부모 메시지는 보여 준다', () async {
    final bloc = await _loaded(FakeMessageGateway(), FakeChatSocket());
    addTearDown(bloc.close);

    expect(_data(bloc).rootMessage.text, '첫 번째');
    expect(_data(bloc).replies, isEmpty);
  });

  test('답글은 부모 메시지 id 와 함께 보내고, 소켓으로 저장돼 오면 한 번만 보여 준다', () async {
    final gateway = _gateway();
    final socket = FakeChatSocket();
    final bloc = await _loaded(gateway, socket);
    addTearDown(bloc.close);

    bloc.add(const ThreadEvent.replySent('  새 답글  '));
    await pumpEventQueue();

    final sent = gateway.bodies['POST /chat/chat/channels/10/messages']!;
    expect(sent['content'], '새 답글');
    expect(sent['parentMessageId'], 'm1');
    // 서버가 큐에 넣고 돌아오므로 소켓으로 올 때까지는 목록에 없다.
    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글']);

    socket.push(
      'message',
      _reply(
        'r3',
        1,
        '새 답글',
        clientMessageId: sent['clientMessageId'] as String,
      ),
    );
    await pumpEventQueue();

    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글', '새 답글']);
    expect(_data(bloc).replies.last.id, 'r3');
    expect(_data(bloc).replies.last.author.name, '나');
  });

  test('같은 답글이 소켓으로 두 번 와도 한 번만 남긴다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);
    addTearDown(bloc.close);

    socket
      ..push('message', _reply('r3', 2, '중복'))
      ..push('message', _reply('r3', 2, '중복'));
    await pumpEventQueue();

    expect(_replyTexts(bloc).where((t) => t == '중복'), hasLength(1));
  });

  test('전송이 실패하면 사유를 싣고 목록은 그대로 둔다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);
    gateway.failing = 'POST /chat/chat/channels/10/messages';

    bloc.add(const ThreadEvent.replySent('실패할 답글'));
    await pumpEventQueue();

    expect(_conversation(bloc).errorMessage, isNotNull);
    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글']);
  });

  test('같은 사유로 연달아 실패해도 매번 알린다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);
    gateway.failing = 'POST /chat/chat/channels/10/messages';
    final failures = <String>[];
    final sub = bloc.stream.listen((s) {
      if (s case AsyncSuccess(:final data) when data.errorMessage != null) {
        failures.add(data.errorMessage!);
      }
    });
    addTearDown(sub.cancel);

    bloc.add(const ThreadEvent.replySent('실패할 답글'));
    await pumpEventQueue();
    bloc.add(const ThreadEvent.replySent('실패할 답글'));
    await pumpEventQueue();

    expect(failures, hasLength(2));
  });

  test('공백뿐인 답글은 보내지 않는다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);

    bloc.add(const ThreadEvent.replySent('   '));
    await pumpEventQueue();

    expect(gateway.calls, isEmpty);
  });

  test('모르는 사람의 새 답글은 이름을 받아 와 바꾼다', () async {
    final gateway = _gateway();
    final socket = FakeChatSocket();
    final bloc = await _loaded(gateway, socket);
    addTearDown(bloc.close);

    socket.push('message', _reply('r3', 1, '새 답글'));
    await pumpEventQueue();

    expect(_data(bloc).replies.last.author.name, '나');
    expect(gateway.calls, contains('GET /user/users/batch?ids=1'));
  });

  test('다른 스레드·다른 채널·최상위 메시지는 넣지 않는다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);
    addTearDown(bloc.close);

    socket
      ..push('message', _reply('x1', 2, '다른 스레드', parentMessageId: 'm2'))
      ..push('message', _reply('x2', 2, '다른 채널', channelId: 11))
      ..push('message', _reply('x3', 2, '최상위', parentMessageId: null));
    await pumpEventQueue();

    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글']);
  });

  test('답글과 부모 메시지의 수정, 답글의 삭제를 반영한다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);
    addTearDown(bloc.close);

    socket
      ..push('message:edited', {'messageId': 'r1', 'content': '고친 답글'})
      ..push('message:edited', {'messageId': 'm1', 'content': '고친 부모'})
      ..push('message:deleted', {'messageId': 'r2'});
    await pumpEventQueue();

    expect(_replyTexts(bloc), ['고친 답글']);
    expect(_data(bloc).rootMessage.text, '고친 부모');
  });

  test('부모 메시지와 답글의 반응 수, 고정 여부를 반영하고 다른 채널 것은 거른다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);
    addTearDown(bloc.close);

    socket
      ..push('message:reaction:added', {
        'messageId': 'm1',
        'channelId': 10,
        'emoji': '👍',
        'userId': 3,
        'count': 2,
      })
      ..push('message:reaction:added', {
        'messageId': 'r1',
        'channelId': 10,
        'emoji': '🎉',
        'userId': 3,
        'count': 1,
      })
      ..push('message:reaction:added', {
        'messageId': 'r2',
        'channelId': 11,
        'emoji': '👀',
        'userId': 3,
        'count': 1,
      })
      ..push('message:pinned', {'messageId': 'm1', 'channelId': 10})
      ..push('message:pinned', {'messageId': 'r2', 'channelId': 11});
    await pumpEventQueue();

    List<(String, int)> reactions(ChatMessage message) => [
      for (final reaction in message.reactions)
        (reaction.emoji, reaction.count),
    ];
    final data = _data(bloc);
    expect(reactions(data.rootMessage), [('👍', 2)]);
    expect(reactions(data.replies[0]), [('🎉', 1)]);
    expect(reactions(data.replies[1]), isEmpty);
    expect(data.rootMessage.pinned, isTrue);
    expect(data.replies[1].pinned, isFalse);

    socket
      ..push('message:reaction:removed', {
        'messageId': 'r1',
        'channelId': 10,
        'emoji': '🎉',
        'userId': 3,
        'count': 0,
      })
      ..push('message:unpinned', {'messageId': 'm1', 'channelId': 10});
    await pumpEventQueue();

    expect(reactions(_data(bloc).replies[0]), isEmpty);
    expect(_data(bloc).rootMessage.pinned, isFalse);
  });

  test('부모 메시지가 지워지면 실패 상태가 된다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);
    addTearDown(bloc.close);

    socket.push('message:deleted', {'messageId': 'm1'});
    await pumpEventQueue();

    expect(
      bloc.state,
      const AsyncFailure<ThreadConversation>('원본 메시지가 삭제됐어요.'),
    );
  });

  test('보낸 답글이 소켓으로 오지 않으면 다시 읽고, 없으면 알린다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(
      gateway,
      FakeChatSocket(),
      confirmTimeout: const Duration(milliseconds: 10),
    );
    addTearDown(bloc.close);

    bloc.add(const ThreadEvent.replySent('사라진 답글'));
    await bloc.stream.firstWhere(
      (s) =>
          s is AsyncSuccess<ThreadConversation> && s.data.errorMessage != null,
    );

    expect(
      gateway.calls.last,
      'GET /chat/chat/channels/10/messages?parentMessageId=m1',
    );
    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글']);
  });

  test('보낸 답글이 소켓 대신 다시 읽은 목록에 있으면 알리지 않는다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(
      gateway,
      FakeChatSocket(),
      confirmTimeout: const Duration(milliseconds: 50),
    );
    addTearDown(bloc.close);

    bloc.add(const ThreadEvent.replySent('늦게 온 답글'));
    await pumpEventQueue();
    final id =
        gateway.bodies['POST /chat/chat/channels/10/messages']!['clientMessageId']
            as String;
    gateway.replies.insert(0, _reply('r3', 1, '늦게 온 답글', clientMessageId: id));

    await bloc.stream.firstWhere(
      (s) =>
          s is AsyncSuccess<ThreadConversation> &&
          s.data.thread.replies.any((r) => r.text == '늦게 온 답글'),
    );

    expect(_conversation(bloc).errorMessage, isNull);
  });

  test('소켓이 끊김 복구 없이 다시 붙으면 답글을 다시 읽는다', () async {
    final gateway = _gateway();
    final socket = FakeChatSocket();
    final bloc = await _loaded(gateway, socket);
    addTearDown(bloc.close);
    gateway.replies.insert(0, _reply('r3', 2, '끊긴 사이 온 답글'));

    socket.reconnect();
    await bloc.stream.firstWhere(
      (s) =>
          s is AsyncSuccess<ThreadConversation> &&
          s.data.thread.replies.any((r) => r.text == '끊긴 사이 온 답글'),
    );

    expect(_replyTexts(bloc), ['첫 번째 답글', '두 번째 답글', '끊긴 사이 온 답글']);
  });

  test('불러오기가 실패하면 실패 상태가 된다', () async {
    final gateway = _gateway()..failing = 'GET /channel/channels/10';
    final bloc = _bloc(gateway, FakeChatSocket())
      ..add(const ThreadEvent.requested());
    addTearDown(bloc.close);

    await bloc.stream.firstWhere((s) => s is AsyncFailure<ThreadConversation>);
  });

  test('닫으면 채널 방에서 나간다', () async {
    final socket = FakeChatSocket();
    final bloc = await _loaded(_gateway(), socket);

    await bloc.close();

    expect(socket.joinedChannels, isEmpty);
  });

  group('스레드 소켓 이벤트', () {
    Map<String, dynamic> thread({
      String name = '배포 논의',
      bool archived = false,
      String parentMessageId = 'm1',
      int channelId = 10,
    }) => {
      'id': 5,
      'channelId': channelId,
      'name': name,
      'parentMessageId': parentMessageId,
      'isArchived': archived,
      'createdBy': 2,
    };

    Map<String, dynamic> rejected() => {
      'id': 5,
      'channelId': 10,
      'parentMessageId': 'm1',
    };

    test('다른 사람이 만들거나 바꾼 스레드의 이름·보관 여부를 반영한다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_gateway(), socket);
      addTearDown(bloc.close);
      expect(_data(bloc).name, isNull);

      socket.push('thread:created', thread());
      await pumpEventQueue();
      expect(_data(bloc).name, '배포 논의');

      socket.push('thread:updated', thread(name: '새 이름', archived: true));
      await pumpEventQueue();
      expect(_data(bloc).name, '새 이름');
      expect(_data(bloc).isArchived, isTrue);
    });

    test('다른 부모 메시지·다른 채널의 스레드는 반영하지 않는다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_gateway(), socket);
      addTearDown(bloc.close);

      socket
        ..push('thread:created', thread(parentMessageId: 'm2'))
        ..push('thread:created', thread(channelId: 11));
      await pumpEventQueue();
      expect(_data(bloc).name, isNull);

      // 이 스레드가 있을 때 다른 부모 메시지·채널의 거부가 와도 그대로 둔다.
      socket.push('thread:created', thread());
      await pumpEventQueue();
      socket
        ..push('thread:rejected', {...rejected(), 'parentMessageId': 'm2'})
        ..push('thread:rejected', {...rejected(), 'channelId': 11});
      await pumpEventQueue();
      expect(_data(bloc).name, '배포 논의');
    });

    test('만든 스레드는 확정 전에도 이름을 보이고, 확정되면 바꿀 수 있다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      expect(_data(bloc).name, '배포 논의');

      // 확정 전에는 서버가 스레드를 찾지 못하므로 보내지 않고 알린다.
      bloc.add(const ThreadEvent.archivedChanged(true));
      await pumpEventQueue();
      expect(_conversation(bloc).errorMessage, isNotNull);
      bloc.add(const ThreadEvent.renamed('다른 이름'));
      await pumpEventQueue();
      expect(_data(bloc).name, '배포 논의');
      expect(
        gateway.calls,
        isNot(contains('PATCH /channel/channels/10/threads/5')),
      );

      gateway.threads = [thread()];
      socket.push('thread:created', thread());
      await pumpEventQueue();
      bloc.add(const ThreadEvent.archivedChanged(true));
      await pumpEventQueue();

      expect(gateway.calls, contains('PATCH /channel/channels/10/threads/5'));
      expect(_data(bloc).isArchived, isTrue);
      expect(_conversation(bloc).errorMessage, isNull);
    });

    test('만든 스레드가 거부되면 이름을 거두고 알린다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_gateway(), socket);
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      socket.push('thread:rejected', rejected());
      await pumpEventQueue();

      expect(_data(bloc).name, isNull);
      expect(_conversation(bloc).errorMessage, '스레드를 만들지 못했어요.');
    });

    test('만들기 응답보다 거부가 먼저 와도 실패로 본다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);
      // 만들기 응답을 붙잡아 두고 그사이 거부가 먼저 오게 한다.
      final response = Completer<void>();
      gateway.callGates['POST /channel/channels/10/threads'] = response.future;

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      socket.push('thread:rejected', rejected());
      await pumpEventQueue();
      response.complete();
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ThreadConversation> &&
            s.data.errorMessage != null,
      );

      // 기다리다 다시 읽어서가 아니라 먼저 온 거부로 알았다.
      expect(
        gateway.calls,
        isNot(contains(startsWith('GET /channel/channels/10/threads'))),
      );
      expect(_data(bloc).name, isNull);
      expect(_conversation(bloc).errorMessage, '스레드를 만들지 못했어요.');
    });

    test('만들기 응답보다 확정이 먼저 와도 확정된 것으로 본다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await _loaded(
        gateway,
        socket,
        confirmTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(bloc.close);
      final response = Completer<void>();
      gateway.callGates['POST /channel/channels/10/threads'] = response.future;

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      socket.push('thread:created', thread());
      await pumpEventQueue();
      response.complete();
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await pumpEventQueue();

      // 기다리지 않으므로 시간이 지나도 다시 읽지 않는다.
      expect(
        gateway.calls,
        isNot(contains(startsWith('GET /channel/channels/10/threads'))),
      );
      expect(_data(bloc).name, '배포 논의');
      expect(_conversation(bloc).errorMessage, isNull);
    });

    test('만든 스레드가 확정되지 않으면 다시 읽고, 있으면 그대로 둔다', () async {
      final gateway = _gateway();
      final bloc = await _loaded(
        gateway,
        FakeChatSocket(),
        confirmTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      gateway.threads = [thread()];
      // 다시 읽을 때까지 기다린다. 부하가 있어도 흔들리지 않게 시간 대신 호출을 본다.
      while (!gateway.calls.any(
        (c) => c.startsWith('GET /channel/channels/10/threads'),
      )) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await pumpEventQueue();

      expect(
        gateway.calls,
        contains(startsWith('GET /channel/channels/10/threads')),
      );
      expect(_data(bloc).name, '배포 논의');
      expect(_conversation(bloc).errorMessage, isNull);
    });

    test('만든 스레드가 확정되지 않고 다시 읽어도 없으면 이름을 거두고 알린다', () async {
      final bloc = await _loaded(
        _gateway(),
        FakeChatSocket(),
        confirmTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ThreadConversation> &&
            s.data.errorMessage != null,
      );

      expect(_data(bloc).name, isNull);
      expect(_conversation(bloc).errorMessage, '스레드를 만들지 못했어요.');
    });

    test('소켓이 끊김 복구 없이 다시 붙으면 스레드 이름도 다시 읽는다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);
      gateway.threads = [thread(name: '끊긴 사이 붙인 이름')];

      socket.reconnect();
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ThreadConversation> &&
            s.data.thread.name == '끊긴 사이 붙인 이름',
      );
    });

    test('확정을 기다리다 다시 읽지 못하면 이름은 두고 확인하지 못했다고 알린다', () async {
      final gateway = _gateway();
      final bloc = await _loaded(
        gateway,
        FakeChatSocket(),
        confirmTimeout: const Duration(milliseconds: 10),
      );
      addTearDown(bloc.close);
      gateway.failing = 'GET /channel/channels/10/threads';

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ThreadConversation> &&
            s.data.errorMessage != null,
      );

      expect(_data(bloc).name, '배포 논의');
      expect(_conversation(bloc).errorMessage, '스레드를 만들었는지 확인하지 못했어요.');
    });

    test('확정을 기다리는 중 다시 붙어 목록에 없어도 이름을 둔다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_gateway(), socket);
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();
      socket.reconnect();
      await pumpEventQueue();

      expect(_data(bloc).name, '배포 논의');
    });

    test('이름 바꾸기를 연달아 해도 스레드는 한 번만 만든다', () async {
      final gateway = _gateway();
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);

      bloc
        ..add(const ThreadEvent.renamed('배포 논의'))
        ..add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();

      expect(
        gateway.calls.where((c) => c == 'POST /channel/channels/10/threads'),
        hasLength(1),
      );
    });

    test('공백뿐인 이름으로는 바꾸지 않는다', () async {
      final gateway = _gateway();
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('   '));
      await pumpEventQueue();

      expect(gateway.calls, isEmpty);
      expect(_data(bloc).name, isNull);
    });

    test('확정된 스레드는 이름을 거듭 바꿀 수 있다', () async {
      final gateway = _gateway()..threads = [thread()];
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);
      expect(_data(bloc).name, '배포 논의');

      bloc.add(const ThreadEvent.renamed('첫 이름'));
      await pumpEventQueue();
      expect(_data(bloc).name, '첫 이름');
      bloc.add(const ThreadEvent.renamed('두 번째 이름'));
      await pumpEventQueue();

      expect(_data(bloc).name, '두 번째 이름');
      expect(
        gateway.calls.where((c) => c == 'PATCH /channel/channels/10/threads/5'),
        hasLength(2),
      );
      expect(
        gateway.calls,
        isNot(contains('POST /channel/channels/10/threads')),
      );
    });

    test('스레드를 읽지 못한 채 열었으면 이름을 바꿀 때 다시 읽어 있는 스레드를 바꾼다', () async {
      final gateway = _gateway()..threads = [thread()];
      gateway.failingOnce.add('GET /channel/channels/10/threads');
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);
      expect(_data(bloc).name, isNull);

      bloc.add(const ThreadEvent.renamed('새 이름'));
      await pumpEventQueue();

      // 이미 있는 스레드를 새로 만들면 서버가 거절하므로 만들지 않고 바꾼다.
      expect(gateway.calls, contains('PATCH /channel/channels/10/threads/5'));
      expect(
        gateway.calls,
        isNot(contains('POST /channel/channels/10/threads')),
      );
      expect(_data(bloc).name, '새 이름');
      expect(_conversation(bloc).errorMessage, isNull);
    });

    /// 이름을 붙여 만들었지만 확정도 거부도 받지 못하고, 다시 읽기도 실패해 만들었는지
    /// 모르는 채로 둔 Bloc.
    Future<ThreadBloc> unconfirmed(
      FakeMessageGateway gateway,
      FakeChatSocket socket,
    ) async {
      final bloc = await _loaded(
        gateway,
        socket,
        confirmTimeout: const Duration(milliseconds: 10),
      );
      gateway.failing = 'GET /channel/channels/10/threads';
      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ThreadConversation> &&
            s.data.errorMessage == '스레드를 만들었는지 확인하지 못했어요.',
      );
      gateway
        ..failing = null
        ..calls.clear();
      return bloc;
    }

    test('만들었는지 모르는 스레드가 다시 읽어도 없으면 이름을 바꿀 때 새로 만든다', () async {
      final gateway = _gateway();
      final bloc = await unconfirmed(gateway, FakeChatSocket());
      addTearDown(bloc.close);

      bloc.add(const ThreadEvent.renamed('다시 붙인 이름'));
      await pumpEventQueue();

      // 서버에 없는 스레드를 바꾸려 하지 않고, 다시 읽어 없음을 확인한 뒤 새로 만든다.
      expect(
        gateway.calls.first,
        startsWith('GET /channel/channels/10/threads'),
      );
      expect(gateway.calls, contains('POST /channel/channels/10/threads'));
      expect(
        gateway.calls,
        isNot(contains('PATCH /channel/channels/10/threads/5')),
      );
      expect(_data(bloc).name, '다시 붙인 이름');
    });

    test('만들었는지 모르는 스레드를 다시 읽는 사이 확정되면 빈 결과로 덮지 않는다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await unconfirmed(gateway, socket);
      addTearDown(bloc.close);
      final read = Completer<void>();
      final patch = Completer<void>();
      gateway
        ..callGates['GET /channel/channels/10/threads'] = read.future
        ..callGates['PATCH /channel/channels/10/threads/5'] = patch.future;

      bloc.add(const ThreadEvent.renamed('새 이름'));
      await pumpEventQueue();
      // 서버가 확정했지만 앞서 시작한 읽기에는 아직 없다.
      socket.push('thread:created', thread());
      await pumpEventQueue();
      read.complete();
      await pumpEventQueue();
      gateway.threads = [thread()];
      patch.complete();
      await pumpEventQueue();

      expect(gateway.calls, contains('PATCH /channel/channels/10/threads/5'));
      expect(
        gateway.calls,
        isNot(contains('POST /channel/channels/10/threads')),
      );
      expect(_data(bloc).name, '새 이름');
    });

    test('다시 붙어 스레드를 읽는 사이 소켓으로 바뀐 이름·보관 여부를 덮지 않는다', () async {
      final gateway = _gateway()..threads = [thread()];
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);
      final read = Completer<void>();
      gateway.callGates['GET /channel/channels/10/threads'] = read.future;

      socket.reconnect();
      await pumpEventQueue();
      socket.push('thread:updated', thread(name: '새 이름', archived: true));
      await pumpEventQueue();
      expect(_data(bloc).name, '새 이름');
      // 읽기를 시작할 때의 옛 값이 늦게 돌아온다.
      read.complete();
      await pumpEventQueue();

      expect(
        gateway.calls,
        contains(startsWith('GET /channel/channels/10/threads')),
      );
      expect(_data(bloc).name, '새 이름');
      expect(_data(bloc).isArchived, isTrue);
    });

    test('다시 붙어 스레드를 읽는 사이 내가 바꾼 보관 여부를 덮지 않는다', () async {
      final gateway = _gateway()..threads = [thread()];
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);
      final read = Completer<void>();
      gateway.callGates['GET /channel/channels/10/threads'] = read.future;

      socket.reconnect();
      await pumpEventQueue();
      bloc.add(const ThreadEvent.archivedChanged(true));
      await pumpEventQueue();
      expect(_data(bloc).isArchived, isTrue);
      // 읽기를 시작할 때의 옛 값이 늦게 돌아온다.
      gateway.threads = [thread()];
      read.complete();
      await pumpEventQueue();

      expect(_data(bloc).isArchived, isTrue);
    });

    test('스레드를 읽지 못한 채 열었어도 다시 붙어 없음을 확인하면 이름을 바꿀 때 바로 만든다', () async {
      final gateway = _gateway();
      gateway.failingOnce.add('GET /channel/channels/10/threads');
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      socket.reconnect();
      await pumpEventQueue();
      gateway.calls.clear();
      bloc.add(const ThreadEvent.renamed('배포 논의'));
      await pumpEventQueue();

      // 다시 붙을 때 없음을 확인했으니 또 읽지 않는다.
      expect(gateway.calls, ['POST /channel/channels/10/threads']);
      expect(_data(bloc).name, '배포 논의');
    });
  });

  group('링크 미리보기 갱신은', () {
    const embed = {
      'url': 'https://example.com/a',
      'siteName': null,
      'title': '가',
      'description': null,
      'imageUrl': null,
      'color': null,
    };

    test('부모 메시지와 답글에 붙인다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_gateway(), socket);
      addTearDown(bloc.close);

      socket
        ..push('message:embeds:updated', {
          'messageId': 'm1',
          'embeds': [embed],
        })
        ..push('message:embeds:updated', {
          'messageId': 'r1',
          'embeds': [embed],
        });
      await pumpEventQueue();

      expect(_data(bloc).rootMessage.embeds.single.title, '가');
      expect(
        _data(bloc).replies.firstWhere((r) => r.id == 'r1').embeds.single.url,
        'https://example.com/a',
      );
    });

    test('답글을 다시 읽는 사이 온 것도 다시 읽은 답글에 남긴다', () async {
      final gateway = _gateway();
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      final gate = Completer<void>();
      gateway.listGate = gate.future;
      socket.reconnect();
      await pumpEventQueue();
      socket.push('message:embeds:updated', {
        'messageId': 'r2',
        'embeds': [embed],
      });
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();

      expect(
        _data(bloc).replies.firstWhere((r) => r.id == 'r2').embeds,
        hasLength(1),
      );
    });
  });
}
