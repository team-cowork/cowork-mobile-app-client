import 'dart:async';

import 'package:cowork_app/feature/chat/data/model/typing_socket_event.dart';
import 'package:cowork_app/feature/chat/presentation/blocs/channel_typing/channel_typing_bloc.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../channel/chat_test_server.dart';
import 'channel_message_test_server.dart';

void main() {
  late FakeMessageGateway gateway;
  late FakeChatSocket socket;
  late DateTime now;

  setUp(() {
    gateway = FakeMessageGateway();
    socket = FakeChatSocket();
    now = DateTime(2026, 12, 16, 9);
  });

  ChannelTypingBloc bloc({
    Duration idleTimeout = const Duration(seconds: 4),
    Duration expireAfter = const Duration(seconds: 6),
  }) {
    final bloc = ChannelTypingBloc(
      channelId: 10,
      socket: socket,
      profileRepository: ProfileRepository.withDio(messageDio(gateway, 'user')),
      idleTimeout: idleTimeout,
      expireAfter: expireAfter,
      now: () => now,
    );
    addTearDown(bloc.close);
    return bloc;
  }

  void pushTyping(int userId, {bool isTyping = true, int channelId = 10}) =>
      socket.push('typing', {
        'channelId': channelId,
        'userId': userId,
        'isTyping': isTyping,
      });

  group('내 입력', () {
    test('키를 누를 때마다가 아니라 간격을 두고 시작을 알린다', () async {
      final typing = bloc();

      typing
        ..add(const ChannelTypingEvent.textChanged('안'))
        ..add(const ChannelTypingEvent.textChanged('안녕'));
      await pumpEventQueue();
      expect(socket.typing, ['typing:start 10']);

      now = now.add(const Duration(seconds: 3));
      typing.add(const ChannelTypingEvent.textChanged('안녕하'));
      await pumpEventQueue();
      expect(socket.typing, ['typing:start 10', 'typing:start 10']);
    });

    test('입력창이 비면(보내서 비운 것 포함) 멈춤을 한 번만 알린다', () async {
      final typing = bloc()
        ..add(const ChannelTypingEvent.textChanged('안녕'))
        ..add(const ChannelTypingEvent.textChanged(''))
        ..add(const ChannelTypingEvent.textChanged(''));
      await pumpEventQueue();

      expect(socket.typing, ['typing:start 10', 'typing:stop 10']);

      // 멈춘 뒤 다시 쓰면 간격과 관계없이 바로 알린다.
      typing.add(const ChannelTypingEvent.textChanged('다시'));
      await pumpEventQueue();
      expect(socket.typing.last, 'typing:start 10');
    });

    test('공백만 있으면 입력 중으로 보지 않는다', () async {
      bloc().add(const ChannelTypingEvent.textChanged('   '));
      await pumpEventQueue();

      expect(socket.typing, isEmpty);
    });

    test('한동안 입력이 없으면 멈춤을 알린다', () async {
      bloc(
        idleTimeout: const Duration(milliseconds: 20),
      ).add(const ChannelTypingEvent.textChanged('안녕'));
      await pumpEventQueue();
      expect(socket.typing, ['typing:start 10']);

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(socket.typing, ['typing:start 10', 'typing:stop 10']);
    });

    test('입력 중에 화면을 떠나면 멈춤을 알린다', () async {
      final typing = bloc()..add(const ChannelTypingEvent.textChanged('안녕'));
      await pumpEventQueue();

      await typing.close();

      expect(socket.typing, ['typing:start 10', 'typing:stop 10']);
    });

    test('입력하지 않고 떠나면 아무것도 보내지 않는다', () async {
      await bloc().close();

      expect(socket.typing, isEmpty);
    });
  });

  group('다른 사람 입력', () {
    test('입력을 시작하면 이름을 받아 보이고, 멈추면 지운다', () async {
      final typing = bloc();
      await pumpEventQueue();

      pushTyping(2);
      await pumpEventQueue();
      expect(typing.state.names, ['도윤']);

      pushTyping(3);
      await pumpEventQueue();
      expect(typing.state.names, ['도윤', '서연']);

      pushTyping(2, isTyping: false);
      await pumpEventQueue();
      expect(typing.state.names, ['서연']);
    });

    test('이름을 모르는 사람은 웹과 같이 누군가로 보인다', () async {
      final typing = bloc();
      await pumpEventQueue();

      pushTyping(99);
      await pumpEventQueue();

      expect(typing.state.names, ['누군가']);
    });

    test('내 다른 기기와 다른 채널의 알림은 보이지 않는다', () async {
      final typing = bloc();

      pushTyping(1);
      pushTyping(2, channelId: 11);
      await pumpEventQueue();

      expect(typing.state.names, isEmpty);
    });

    test('같은 사람 이름은 한 번만 묻는다', () async {
      final typing = bloc();

      pushTyping(2);
      pushTyping(2);
      await pumpEventQueue();

      expect(typing.state.names, ['도윤']);
      expect(
        gateway.calls.where((call) => call.startsWith('GET /user/users/batch')),
        hasLength(1),
      );
    });

    test('멈춤이 오지 않아도 한동안 다시 알리지 않으면 지운다', () async {
      final typing = bloc(expireAfter: const Duration(milliseconds: 40));

      pushTyping(2);
      await pumpEventQueue();
      expect(typing.state.names, ['도윤']);

      // 계속 입력 중이라 다시 알리면 지우지 않는다.
      await Future<void>.delayed(const Duration(milliseconds: 25));
      pushTyping(2);
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(typing.state.names, ['도윤']);

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(typing.state.names, isEmpty);
    });
  });

  test('내 id 를 기다리는 사이 화면을 떠나면 늦게 온 알림으로 타이머를 걸지 않는다', () async {
    final myId = Completer<int>();
    final typing = ChannelTypingBloc(
      channelId: 10,
      socket: socket,
      profileRepository: _PendingMyIdProfile(myId.future),
      expireAfter: const Duration(milliseconds: 20),
    );

    pushTyping(2);
    await pumpEventQueue();
    await typing.close();
    myId.complete(1);

    // 타이머가 걸렸다면 닫힌 Bloc 에 이벤트를 넣다가 StateError 로 테스트가 실패한다.
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(typing.state.names, isEmpty);
  });

  test('typing 이벤트 형식이 맞지 않으면 버린다', () {
    for (final data in [
      {'channelId': 10, 'userId': 2},
      {'channelId': '10', 'userId': 2, 'isTyping': true},
      {'channelId': 10, 'userId': 2, 'isTyping': 'true'},
    ]) {
      expect(
        TypingSocketEvent.from((name: 'typing', data: data)),
        isNull,
        reason: '$data',
      );
    }
    expect(
      TypingSocketEvent.from((
        name: 'message',
        data: {'channelId': 10, 'userId': 2, 'isTyping': true},
      )),
      isNull,
    );
  });
}

/// 내 id 응답을 테스트가 정할 때까지 붙잡는 프로필 저장소.
class _PendingMyIdProfile extends Fake implements ProfileRepository {
  _PendingMyIdProfile(this._myId);

  final Future<int> _myId;

  @override
  Future<int> fetchMyId() => _myId;
}
