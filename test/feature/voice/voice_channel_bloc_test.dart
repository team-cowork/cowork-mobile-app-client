import 'dart:async';

import 'package:cowork_app/feature/voice/presentation/blocs/voice_channel/voice_channel_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'voice_test_server.dart';

VoiceChannelBloc _bloc(
  FakeVoiceGateway gateway,
  FakeVoiceRoom room, {
  Duration connectWaitLimit = const Duration(seconds: 10),
}) {
  final bloc = VoiceChannelBloc(
    channelId: 10,
    voiceRepository: voiceRepositoryOf(gateway),
    profileRepository: voiceProfileRepositoryOf(gateway),
    createRoom: () => room,
    connectWaitLimit: connectWaitLimit,
  );
  addTearDown(bloc.close);
  return bloc;
}

/// 지금 상태나 다음 상태 가운데 [test] 를 만족하는 첫 상태.
Future<VoiceChannelState> _until(
  VoiceChannelBloc bloc,
  bool Function(VoiceChannelState state) test,
) async => test(bloc.state) ? bloc.state : bloc.stream.firstWhere(test);

/// 이름까지 채운 참여 상태를 기다린다.
Future<VoiceChannelState> _joined(VoiceChannelBloc bloc) => _until(
  bloc,
  (s) =>
      s.connection == VoiceConnection.connected &&
      s.participants.every((p) => p.profile.name != '알 수 없음'),
);

List<String> _names(VoiceChannelState state) => [
  for (final p in state.participants) p.profile.name,
];

void main() {
  group('참여 전', () {
    test('지금 참여자를 이름과 함께 읽는다', () async {
      final gateway = FakeVoiceGateway()..participants = [2, 3];
      final bloc = _bloc(gateway, FakeVoiceRoom())
        ..add(const VoiceChannelEvent.started());

      final state = await _until(bloc, (s) => _names(s).contains('서연'));

      expect(_names(state), ['도윤', '서연']);
      expect(state.connection, VoiceConnection.idle);
      expect(state.participants.any((p) => p.isMe || p.speaking), isFalse);
      expect(gateway.calls, contains('GET /user/users/batch'));
    });

    test('참여자를 못 읽으면 서버 사유를 알린다', () async {
      final gateway = FakeVoiceGateway()
        ..failParticipants = (403, '음성 채널 연결 권한이 없습니다.');
      final bloc = _bloc(gateway, FakeVoiceRoom())
        ..add(const VoiceChannelEvent.started());

      final state = await _until(bloc, (s) => s.errorMessage != null);

      expect(state.errorMessage, '(403) 음성 채널 연결 권한이 없습니다.');
      expect(state.participants, isEmpty);
    });

    test('이름을 못 읽어도 참여자는 알 수 없음으로 보인다', () async {
      final gateway = FakeVoiceGateway()..failNames = (500, '오류');
      final bloc = _bloc(gateway, FakeVoiceRoom())
        ..add(const VoiceChannelEvent.started());

      final state = await _until(bloc, (s) => s.participants.isNotEmpty);
      // 이름 조회가 끝나도 상태는 바뀌지 않는다.
      await pumpEventQueue();

      expect(_names(state), ['알 수 없음']);
      expect(bloc.state.errorMessage, isNull);
    });
  });

  group('참여', () {
    test('입장 토큰으로 방에 들어가 마이크를 켜고 방 참여자를 보인다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());

      expect(
        (await _until(
          bloc,
          (s) => s.connection != VoiceConnection.idle,
        )).connection,
        VoiceConnection.connecting,
      );
      final state = await _joined(bloc);

      expect(room.connectedWith, ('wss://livekit.test', 'lk-token', 32000));
      expect(room.micEnabled, isTrue);
      expect(state.micEnabled, isTrue);
      expect(state.canSpeak, isTrue);
      expect(_names(state), ['나', '도윤']);
      expect([for (final p in state.participants) p.isMe], [true, false]);
      expect(state.errorMessage, isNull);
    });

    test('말하기 권한이 없으면 마이크를 켜지 않고 듣기만 한다', () async {
      final room = FakeVoiceRoom(canSpeak: false);
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());

      final state = await _joined(bloc);
      bloc.add(const VoiceChannelEvent.micToggled());
      await pumpEventQueue();

      expect(state.canSpeak, isFalse);
      expect(state.micEnabled, isFalse);
      expect(room.micEnabled, isFalse);
      expect(bloc.state.micEnabled, isFalse);
    });

    test('입장을 거절하면 사유를 알리고 방에 들어가지 않는다', () async {
      final gateway = FakeVoiceGateway()
        ..failJoin = (409, '음성 채널 정원이 가득 찼습니다.');
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());

      final state = await _until(bloc, (s) => s.errorMessage != null);

      expect(state.errorMessage, '(409) 음성 채널 정원이 가득 찼습니다.');
      expect(state.connection, VoiceConnection.idle);
      expect(room.connectedWith, isNull);
      expect(
        gateway.calls,
        isNot(contains('POST /voice/voice/channels/10/leave')),
      );
    });

    test('방 연결에 실패하면 서버에 퇴장을 알리고 다시 참여할 수 있다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom()..connectError = Exception('ws');
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());

      final state = await _until(bloc, (s) => s.errorMessage != null);

      expect(state.errorMessage, '음성 채널에 연결하지 못했어요');
      expect(state.connection, VoiceConnection.idle);
      expect(room.disconnected, isTrue);
      expect(gateway.calls, contains('POST /voice/voice/channels/10/leave'));

      room
        ..connectError = null
        ..disconnected = false;
      bloc.add(const VoiceChannelEvent.joinRequested());
      expect((await _joined(bloc)).connection, VoiceConnection.connected);
    });

    test('마이크를 못 켜도 참여는 하고 사유를 알린다', () async {
      final room = FakeVoiceRoom()..micError = Exception('권한 거절');
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());

      final state = await _until(
        bloc,
        (s) => s.connection == VoiceConnection.connected,
      );

      expect(state.errorMessage, '마이크를 켜지 못했어요. 마이크 권한을 확인해 주세요');
      expect(state.micEnabled, isFalse);
      expect(state.canSpeak, isTrue);
    });

    test('입장 중에 다시 눌러도 한 번만 들어간다', () async {
      final gateway = FakeVoiceGateway()..holdJoin = Completer();
      final bloc = _bloc(gateway, FakeVoiceRoom())
        ..add(const VoiceChannelEvent.joinRequested())
        ..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();
      gateway.holdJoin!.complete();

      await _joined(bloc);

      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/join'),
        hasLength(1),
      );
    });
  });

  group('참여 중', () {
    test('방에서 말하는 사람·마이크 상태·새 참여자를 받아 보인다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);

      room
        ..speaking.add(2)
        ..mutedOthers.add(2)
        ..others.add(3)
        ..notify();
      final state = await _until(bloc, (s) => _names(s).contains('서연'));

      expect(_names(state), ['나', '도윤', '서연']);
      expect(
        [for (final p in state.participants) p.speaking],
        [false, true, false],
      );
      expect(
        [for (final p in state.participants) p.muted],
        [false, true, false],
      );
    });

    test('마이크를 끄고 다시 켠다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);

      bloc.add(const VoiceChannelEvent.micToggled());
      final off = await _until(bloc, (s) => !s.micEnabled);
      expect(room.micEnabled, isFalse);
      expect(off.participants.first.muted, isTrue);

      bloc.add(const VoiceChannelEvent.micToggled());
      await _until(bloc, (s) => s.micEnabled);
      expect(room.micEnabled, isTrue);
    });

    test('마이크 전환이 실패하면 상태를 그대로 두고 알린다. 같은 실패도 다시 알린다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      room.micError = Exception('실패');
      final messages = <String>[];
      final sub = bloc.stream.listen((s) {
        if (s.errorMessage case final message?) messages.add(message);
      });
      addTearDown(sub.cancel);

      bloc.add(const VoiceChannelEvent.micToggled());
      await pumpEventQueue();
      bloc.add(const VoiceChannelEvent.micToggled());
      await pumpEventQueue();

      expect(messages, ['마이크를 끄지 못했어요', '마이크를 끄지 못했어요']);
      expect(bloc.state.micEnabled, isTrue);
    });

    test('마이크를 켜다 실패하면 권한을 확인하라고 알린다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      bloc.add(const VoiceChannelEvent.micToggled());
      await _until(bloc, (s) => !s.micEnabled);

      room.micError = Exception('권한 거절');
      bloc.add(const VoiceChannelEvent.micToggled());
      final state = await _until(bloc, (s) => s.errorMessage != null);

      expect(state.errorMessage, '마이크를 켜지 못했어요. 마이크 권한을 확인해 주세요');
      expect(state.micEnabled, isFalse);
    });

    test('마이크를 바꾸는 중에 또 눌러도 한 번만 바꾼다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      room.holdMic = Completer();

      bloc
        ..add(const VoiceChannelEvent.micToggled())
        ..add(const VoiceChannelEvent.micToggled());
      await pumpEventQueue();
      room.holdMic!.complete();
      await pumpEventQueue();

      // 입장할 때 켠 한 번과 이번 한 번뿐이다.
      expect(room.micCalls, 2);
      expect(room.micEnabled, isFalse);
      expect(bloc.state.micEnabled, isFalse);
    });

    test('나가면 방을 나오고 퇴장을 알린 뒤 남은 참여자를 다시 읽는다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      gateway.participants = [3];

      bloc.add(const VoiceChannelEvent.leaveRequested());
      final state = await _until(
        bloc,
        (s) => s.connection == VoiceConnection.idle && _names(s).contains('서연'),
      );

      expect(room.disconnected, isTrue);
      expect(gateway.calls, contains('POST /voice/voice/channels/10/leave'));
      expect(_names(state), ['서연']);
      expect(state.canSpeak, isFalse);
      expect(state.micEnabled, isFalse);
      expect(state.errorMessage, isNull);
    });

    test('퇴장 알림이 실패해도 나간 상태가 된다', () async {
      final gateway = FakeVoiceGateway()
        ..failLeave = (404, 'active room not found');
      final bloc = _bloc(gateway, FakeVoiceRoom())
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);

      bloc.add(const VoiceChannelEvent.leaveRequested());
      final state = await _until(
        bloc,
        (s) => s.connection == VoiceConnection.idle,
      );

      expect(state.errorMessage, isNull);
    });

    test('연결이 끊기면 알리고 퇴장을 알린 뒤 참여 전 화면으로 돌아간다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);

      await room.drop();
      final state = await _until(
        bloc,
        (s) => s.connection == VoiceConnection.idle,
      );

      expect(state.errorMessage, '음성 채널 연결이 끊겼어요');
      expect(room.disconnected, isTrue);
      expect(gateway.calls, contains('POST /voice/voice/channels/10/leave'));
    });

    test('참여 중이 아니면 나가기와 마이크 버튼은 아무것도 하지 않는다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.leaveRequested())
        ..add(const VoiceChannelEvent.micToggled());
      await pumpEventQueue();

      expect(gateway.calls, isEmpty);
      expect(room.micEnabled, isFalse);
      expect(bloc.state, const VoiceChannelState());
    });
  });

  group('겹치는 동작', () {
    test('연결 끊김 뒤 바로 나가기가 와도 한 번만 나가고 참여자도 한 번만 읽는다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      final messages = <String>[];
      final sub = bloc.stream.listen((s) {
        if (s.errorMessage case final message?) messages.add(message);
      });
      addTearDown(sub.cancel);

      await room.drop();
      bloc.add(const VoiceChannelEvent.leaveRequested());
      await pumpEventQueue();

      expect(bloc.state.connection, VoiceConnection.idle);
      expect(messages, ['음성 채널 연결이 끊겼어요']);
      expect(
        gateway.calls.where(
          (c) => c == 'GET /voice/voice/channels/10/participants',
        ),
        hasLength(1),
      );
    });

    test('나갔다가 다시 들어오면 또 나갈 수 있다', () async {
      final gateway = FakeVoiceGateway();
      final rooms = [FakeVoiceRoom(), FakeVoiceRoom()];
      final bloc = VoiceChannelBloc(
        channelId: 10,
        voiceRepository: voiceRepositoryOf(gateway),
        profileRepository: voiceProfileRepositoryOf(gateway),
        createRoom: () => rooms.removeAt(0),
      );
      addTearDown(bloc.close);

      for (var i = 0; i < 2; i++) {
        bloc.add(const VoiceChannelEvent.joinRequested());
        await _joined(bloc);
        bloc.add(const VoiceChannelEvent.leaveRequested());
        await _until(bloc, (s) => s.connection == VoiceConnection.idle);
      }

      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(2),
      );
    });

    test('나가기와 연결 끊김이 함께 와도 한 번만 나가고 끊김을 알리지 않는다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      final messages = <String>[];
      final sub = bloc.stream.listen((s) {
        if (s.errorMessage case final message?) messages.add(message);
      });
      addTearDown(sub.cancel);

      bloc.add(const VoiceChannelEvent.leaveRequested());
      await room.drop();
      await pumpEventQueue();

      expect(bloc.state.connection, VoiceConnection.idle);
      expect(messages, isEmpty);
      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(1),
      );
    });

    test('마이크를 바꾸는 중에 나가면 나간 방을 다시 보이지 않는다', () async {
      final room = FakeVoiceRoom();
      final bloc = _bloc(FakeVoiceGateway(), room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);
      room.holdMic = Completer();

      bloc
        ..add(const VoiceChannelEvent.micToggled())
        ..add(const VoiceChannelEvent.leaveRequested());
      await _until(bloc, (s) => s.connection == VoiceConnection.idle);
      room.holdMic!.complete();
      await pumpEventQueue();

      expect(bloc.state.connection, VoiceConnection.idle);
      expect(bloc.state.participants.any((p) => p.isMe), isFalse);
    });

    test('이름을 못 읽었으면 방 모습이 바뀔 때 다시 묻는다', () async {
      final gateway = FakeVoiceGateway()..failNames = (500, '오류');
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _until(bloc, (s) => s.connection == VoiceConnection.connected);
      await pumpEventQueue();
      expect(_names(bloc.state), ['알 수 없음', '알 수 없음']);

      gateway.failNames = null;
      room.notify();
      final state = await _until(bloc, (s) => _names(s).contains('도윤'));

      expect(_names(state), ['나', '도윤']);
    });
  });

  group('화면을 닫으면', () {
    test('참여 중이면 방을 나오고 퇴장을 알린다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await _joined(bloc);

      await bloc.close();

      expect(room.disconnected, isTrue);
      expect(gateway.calls.last, 'POST /voice/voice/channels/10/leave');
    });

    test('입장 응답을 기다리는 중이면 응답을 받은 뒤 방에 들어가지 않고 퇴장을 알린다', () async {
      final gateway = FakeVoiceGateway()..holdJoin = Completer();
      final room = FakeVoiceRoom();
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();

      await bloc.close();
      expect(
        gateway.calls,
        isNot(contains('POST /voice/voice/channels/10/leave')),
      );
      gateway.holdJoin!.complete();
      await pumpEventQueue();

      expect(room.connectedWith, isNull);
      expect(gateway.calls.last, 'POST /voice/voice/channels/10/leave');
    });

    test('방에 들어가는 중이면 연결이 끝나길 기다려 방을 나온 뒤 퇴장을 알린다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom()..holdConnect = Completer();
      room.onDisconnect = () => gateway.calls.add('방 나가기');
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();
      expect(room.connectedWith, isNotNull);

      final closing = bloc.close();
      await pumpEventQueue();
      // 연결이 끝나기 전에는 방을 나오지도, 퇴장을 알리지도 않는다.
      expect(room.disconnected, isFalse);
      expect(
        gateway.calls,
        isNot(contains('POST /voice/voice/channels/10/leave')),
      );

      room.holdConnect!.complete();
      await closing;
      await pumpEventQueue();

      expect(room.disconnectedWhileConnecting, isFalse);
      expect(room.micEnabled, isFalse);
      expect(
        gateway.calls.where(
          (c) => c == '방 나가기' || c == 'POST /voice/voice/channels/10/leave',
        ),
        ['방 나가기', 'POST /voice/voice/channels/10/leave'],
      );
    });

    test('방에 들어가다 실패해도 실패를 기다려 방을 나오고 퇴장을 알린다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom()
        ..holdConnect = Completer()
        ..connectError = Exception('ws');
      final bloc = _bloc(gateway, room)
        ..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();

      final closing = bloc.close();
      await pumpEventQueue();
      expect(room.disconnected, isFalse);

      room.holdConnect!.complete();
      await closing;
      await pumpEventQueue();

      expect(room.disconnected, isTrue);
      expect(room.disconnectedWhileConnecting, isFalse);
      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(1),
      );
    });

    test('방 연결이 멈춰 있으면 정한 시간만 기다리고 방을 나와 퇴장을 알린다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom()..holdConnect = Completer();
      final bloc = _bloc(
        gateway,
        room,
        connectWaitLimit: const Duration(milliseconds: 50),
      )..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();

      await bloc.close();

      expect(room.disconnected, isTrue);
      expect(room.disconnectedWhileConnecting, isTrue);
      expect(gateway.calls.last, 'POST /voice/voice/channels/10/leave');

      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(1),
      );

      // 서버가 뒤늦게 방에 넣었을 수 있어, 연결이 끝나면 퇴장을 한 번 더 알린다.
      room.holdConnect!.complete();
      await pumpEventQueue();
      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(2),
      );
    });

    test('방 연결이 멈췄다가 늦게 실패해도 퇴장을 한 번 더 알린다', () async {
      final gateway = FakeVoiceGateway();
      final room = FakeVoiceRoom()
        ..holdConnect = Completer()
        ..connectError = StateError('음성 방에 들어가는 중에 나갔다.');
      final bloc = _bloc(
        gateway,
        room,
        connectWaitLimit: const Duration(milliseconds: 50),
      )..add(const VoiceChannelEvent.joinRequested());
      await pumpEventQueue();

      await bloc.close();
      room.holdConnect!.complete();
      await pumpEventQueue();

      expect(
        gateway.calls.where((c) => c == 'POST /voice/voice/channels/10/leave'),
        hasLength(2),
      );
    });

    test('참여하지 않았으면 퇴장을 알리지 않는다', () async {
      final gateway = FakeVoiceGateway();
      final bloc = _bloc(gateway, FakeVoiceRoom());

      await bloc.close();

      expect(gateway.calls, isEmpty);
    });
  });
}
