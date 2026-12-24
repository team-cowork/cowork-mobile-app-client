import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/channel/presentation/blocs/channel_preference/channel_preference_bloc.dart';
import 'package:cowork_app/feature/channel/presentation/views/channel_preference_view.dart';
import 'package:cowork_app/feature/setting/data/channel_preference.dart';
import 'package:cowork_app/feature/setting/data/preference_repository.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../setting/preference_test_server.dart';

const _text = '/preferences/text-channel/10';
const _voice = '/preferences/voice-channel/10';

PreferenceRepository _preferences(FakePreferenceServer server) =>
    PreferenceRepository.withDio(preferenceDio(server));

ChannelRepository _channels(FakePreferenceServer server) =>
    ChannelRepository.withDio(preferenceDio(server));

ChannelPreferenceBloc _bloc(FakePreferenceServer server) =>
    ChannelPreferenceBloc(
      channelId: 10,
      channelRepository: _channels(server),
      preferenceRepository: _preferences(server),
    );

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<ChannelPreferenceBloc> _loaded(FakePreferenceServer server) async {
  final bloc = _bloc(server)..add(const ChannelPreferenceEvent.requested());
  await bloc.stream.firstWhere((s) => s is AsyncSuccess<ChannelPreferenceData>);
  server.calls.clear();
  return bloc;
}

ChannelPreferenceData _data(ChannelPreferenceBloc bloc) =>
    (bloc.state as AsyncSuccess<ChannelPreferenceData>).data;

/// 실패 사유가 실린 상태를 기다린다.
Future<void> _failed(ChannelPreferenceBloc bloc) => bloc.stream.firstWhere(
  (s) =>
      s is AsyncSuccess<ChannelPreferenceData> && s.data.errorMessage != null,
);

void main() {
  group('저장소', () {
    test('정한 적 없으면 슬로우 모드는 0, 음성은 기본값으로 읽는다', () async {
      final server = FakePreferenceServer();

      expect(
        await _preferences(server).fetchTextChannel(10),
        const TextChannelPreference(),
      );
      expect(
        await _preferences(server).fetchVoiceChannel(10),
        const VoiceChannelPreference(),
      );
    });

    test('슬로우 모드는 간격만 보낸다', () async {
      final server = FakePreferenceServer();

      final saved = await _preferences(server).updateSlowmode(10, 30);

      expect(server.bodies['PUT $_text'], {'slowmode_seconds': 30});
      expect(saved.slowmodeSeconds, 30);
    });

    test('음성 설정은 넘긴 항목만 보낸다', () async {
      final server = FakePreferenceServer();
      server.voiceChannel['bitrate'] = 64000;

      final saved = await _preferences(
        server,
      ).updateVoiceChannel(10, maxParticipants: 10);

      expect(server.bodies['PUT $_voice'], {'max_participants': 10});
      expect(
        saved,
        const VoiceChannelPreference(bitrate: 64000, maxParticipants: 10),
      );
    });
  });

  group('Bloc', () {
    test('텍스트 채널이면 슬로우 모드를 읽는다', () async {
      final server = FakePreferenceServer();
      server.textChannel['slowmode_seconds'] = 60;
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      expect(_data(bloc).text?.slowmodeSeconds, 60);
      expect(_data(bloc).voice, isNull);
    });

    test('음성 채널이면 음성 설정을 읽는다', () async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      server.voiceChannel.addAll({'bitrate': 96000, 'max_participants': 5});
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      expect(
        _data(bloc).voice,
        const VoiceChannelPreference(bitrate: 96000, maxParticipants: 5),
      );
      expect(_data(bloc).text, isNull);
    });

    test('채널을 읽지 못하면 실패 상태가 된다', () async {
      final server = FakePreferenceServer();
      server.rejections['GET /channels/10'] = (404, 'Not Found');
      final bloc = _bloc(server)..add(const ChannelPreferenceEvent.requested());
      addTearDown(bloc.close);

      await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<ChannelPreferenceData>,
      );
    });

    test('슬로우 모드를 바꾸면 바로 보이고 서버에 보낸다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(300));
      await pumpEventQueue();

      expect(_data(bloc).text?.slowmodeSeconds, 300);
      expect(server.bodies['PUT $_text'], {'slowmode_seconds': 300});
    });

    test('같은 간격을 고르면 보내지 않는다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(0));
      await pumpEventQueue();

      expect(server.calls, isEmpty);
    });

    test('슬로우 모드가 거절되면 되돌리고 사유를 싣는다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.rejections['PUT $_text'] = (403, 'Forbidden');

      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(30));
      await _failed(bloc);

      expect(_data(bloc).text?.slowmodeSeconds, 0);
      expect(_data(bloc).errorMessage, '(403) 권한이 없습니다.');
    });

    test('비트레이트가 거절되면 정한 적 없던 상태로 되돌린다', () async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.rejections['PUT $_voice'] = (409, 'archived');

      bloc.add(const ChannelPreferenceEvent.bitrateChanged(64000));
      await _failed(bloc);

      expect(_data(bloc).voice?.bitrate, isNull);
      expect(_data(bloc).errorMessage, '보관된 채널은 설정을 바꿀 수 없어요.');
    });

    test('앞 요청이 늦게 실패해도 뒤에 바꾼 값은 그대로 둔다', () async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_voice'] = gate.future;
      server.rejectionsOnce['PUT $_voice'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(const ChannelPreferenceEvent.bitrateChanged(64000));
      await pumpEventQueue();
      bloc.add(const ChannelPreferenceEvent.bitrateChanged(96000));
      await pumpEventQueue();
      gate.complete();
      await _failed(bloc);
      expect(_data(bloc).voice?.bitrate, 96000);
      await pumpEventQueue();

      expect(_data(bloc).voice?.bitrate, 96000);
      expect(server.voiceChannel['bitrate'], 96000);
    });

    test('연달아 바꾼 슬로우 모드가 모두 실패하면 서버에 남은 값으로 되돌린다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_text'] = gate.future;
      server.rejections['PUT $_text'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(5));
      await pumpEventQueue();
      final nextGate = Completer<void>();
      server.gatesOnce['PUT $_text'] = nextGate.future;
      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(10));
      await pumpEventQueue();
      expect(_data(bloc).text?.slowmodeSeconds, 10);
      gate.complete();
      await pumpEventQueue();
      nextGate.complete();
      await pumpEventQueue();

      expect(server.calls, ['PUT $_text', 'PUT $_text']);
      expect(_data(bloc).text?.slowmodeSeconds, 0);
      expect(_data(bloc).errorMessage, isNotNull);
    });

    test('앞 변경만 저장되고 뒤 변경이 실패하면 저장된 값으로 되돌린다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_text'] = gate.future;

      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(5));
      await pumpEventQueue();
      final nextGate = Completer<void>();
      server.gatesOnce['PUT $_text'] = nextGate.future;
      server.rejectionsOnce['PUT $_text'] = (500, '설정을 처리할 수 없습니다.');
      bloc.add(const ChannelPreferenceEvent.slowmodeChanged(10));
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      nextGate.complete();
      await pumpEventQueue();

      expect(server.textChannel['slowmode_seconds'], 5);
      expect(_data(bloc).text?.slowmodeSeconds, 5);
    });

    test('최대 인원이 거절되면 그 항목만 되돌린다', () async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      server.voiceChannel.addAll({'bitrate': 32000, 'max_participants': 5});
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.rejections['PUT $_voice'] = (403, 'Forbidden');

      bloc.add(const ChannelPreferenceEvent.maxParticipantsChanged(25));
      await _failed(bloc);

      expect(
        _data(bloc).voice,
        const VoiceChannelPreference(bitrate: 32000, maxParticipants: 5),
      );
    });

    test('채널 설정을 읽지 못하면 실패 상태가 된다', () async {
      final server = FakePreferenceServer();
      server.rejections['GET $_text'] = (403, 'Forbidden');
      final bloc = _bloc(server)..add(const ChannelPreferenceEvent.requested());
      addTearDown(bloc.close);

      final failed = await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<ChannelPreferenceData>,
      );

      expect((failed as AsyncFailure).message, '(403) 권한이 없습니다.');
    });

    test('최대 인원을 바꾸면 그 항목만 보낸다', () async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      server.voiceChannel['bitrate'] = 32000;
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const ChannelPreferenceEvent.maxParticipantsChanged(25));
      await pumpEventQueue();

      expect(server.bodies['PUT $_voice'], {'max_participants': 25});
      expect(
        _data(bloc).voice,
        const VoiceChannelPreference(bitrate: 32000, maxParticipants: 25),
      );
    });
  });

  group('간격 표시', () {
    test('시·분·초로 나눠 보인다', () {
      expect(ChannelPreferenceView.slowmodeLabel(0), '끔');
      expect(ChannelPreferenceView.slowmodeLabel(30), '30초');
      expect(ChannelPreferenceView.slowmodeLabel(90), '1분 30초');
      expect(ChannelPreferenceView.slowmodeLabel(21600), '6시간');
      expect(ChannelPreferenceView.bitrateLabel(64000), '64kbps');
      expect(ChannelPreferenceView.bitrateLabel(12345), '12345bps');
      expect(ChannelPreferenceView.maxParticipantsLabel(0), '제한 없음');
    });
  });

  group('화면', () {
    Future<void> pumpView(
      WidgetTester tester,
      FakePreferenceServer server,
    ) async {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<ChannelRepository>.value(
              value: _channels(server),
            ),
            RepositoryProvider<PreferenceRepository>.value(
              value: _preferences(server),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const ChannelPreferenceView(channelId: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('텍스트 채널은 슬로우 모드를 골라 바꾼다', (tester) async {
      final server = FakePreferenceServer();
      await pumpView(tester, server);

      expect(find.text('슬로우 모드'), findsOneWidget);
      expect(find.text('비트레이트'), findsNothing);
      await tester.tap(find.text('슬로우 모드'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1분'));
      await tester.pumpAndSettle();

      expect(server.bodies['PUT $_text'], {'slowmode_seconds': 60});
      expect(find.text('1분'), findsOneWidget);
    });

    testWidgets('음성 채널은 비트레이트와 최대 인원을 보여 준다', (tester) async {
      final server = FakePreferenceServer()..channelViewType = 'VOICE';
      server.voiceChannel['max_participants'] = 10;
      await pumpView(tester, server);

      expect(find.text('슬로우 모드'), findsNothing);
      expect(find.text('기본'), findsOneWidget);
      expect(find.text('10명'), findsOneWidget);

      await tester.tap(find.text('비트레이트'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('96kbps'));
      await tester.pumpAndSettle();

      expect(server.bodies['PUT $_voice'], {'bitrate': 96000});
      expect(find.text('96kbps'), findsOneWidget);
    });

    testWidgets('시트를 그냥 닫으면 보내지 않는다', (tester) async {
      final server = FakePreferenceServer();
      await pumpView(tester, server);
      server.calls.clear();

      await tester.tap(find.text('슬로우 모드'));
      await tester.pumpAndSettle();
      expect(find.text('5초'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('5초'), findsNothing);
      expect(server.calls, isEmpty);
    });

    testWidgets('바꾸기가 거절되면 사유를 알린다', (tester) async {
      final server = FakePreferenceServer();
      server.rejections['PUT $_text'] = (403, 'Forbidden');
      await pumpView(tester, server);

      await tester.tap(find.text('슬로우 모드'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30초'));
      await tester.pumpAndSettle();

      expect(find.text('(403) 권한이 없습니다.'), findsOneWidget);
      expect(find.text('끔'), findsOneWidget);
    });
  });
}
