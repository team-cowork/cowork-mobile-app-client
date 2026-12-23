import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/setting/data/preference_repository.dart';
import 'package:cowork_app/feature/setting/data/team_preference.dart';
import 'package:cowork_app/feature/team/presentation/blocs/team_preference/team_preference_bloc.dart';
import 'package:cowork_app/feature/team/presentation/views/team_preference_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../setting/preference_test_server.dart';

const _team = '/preferences/team/1';

PreferenceRepository _repository(FakePreferenceServer server) =>
    PreferenceRepository.withDio(preferenceDio(server));

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<TeamPreferenceBloc> _loaded(FakePreferenceServer server) async {
  final bloc = TeamPreferenceBloc(
    teamId: 1,
    preferenceRepository: _repository(server),
  )..add(const TeamPreferenceEvent.requested());
  await bloc.stream.firstWhere((s) => s is AsyncSuccess<TeamPreferenceData>);
  server.calls.clear();
  return bloc;
}

TeamPreferenceData _data(TeamPreferenceBloc bloc) =>
    (bloc.state as AsyncSuccess<TeamPreferenceData>).data;

void main() {
  group('저장소', () {
    test('정한 적 없는 항목은 꺼진 것으로 읽는다', () async {
      final preference = await _repository(FakePreferenceServer()).fetchTeam(1);

      expect(preference, const TeamPreference());
    });

    test('저장된 값을 읽는다', () async {
      final server = FakePreferenceServer();
      server.team.addAll({
        'tag_spam_block': true,
        'nickname_format_enforced': true,
        'nickname_format_example': '홍길동/백엔드',
      });

      final preference = await _repository(server).fetchTeam(1);

      expect(
        preference,
        const TeamPreference(
          tagSpamBlock: true,
          nicknameFormatEnforced: true,
          nicknameFormatExample: '홍길동/백엔드',
        ),
      );
    });

    test('넘긴 항목만 보낸다', () async {
      final server = FakePreferenceServer();

      final saved = await _repository(server).updateTeam(1, tagSpamBlock: true);

      expect(server.bodies['PUT $_team'], {'tag_spam_block': true});
      expect(saved.tagSpamBlock, isTrue);
    });
  });

  group('Bloc', () {
    test('불러오기가 실패하면 실패 상태가 된다', () async {
      final server = FakePreferenceServer();
      server.rejections['GET $_team'] = (403, 'Forbidden');
      final bloc = TeamPreferenceBloc(
        teamId: 1,
        preferenceRepository: _repository(server),
      )..add(const TeamPreferenceEvent.requested());
      addTearDown(bloc.close);

      final failed = await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<TeamPreferenceData>,
      );

      expect((failed as AsyncFailure).message, '(403) 권한이 없습니다.');
    });

    test('태그 스팸 차단을 켜면 바로 보이고 그 항목만 보낸다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const TeamPreferenceEvent.tagSpamBlockToggled(true));
      await pumpEventQueue();

      expect(_data(bloc).preference.tagSpamBlock, isTrue);
      expect(server.bodies['PUT $_team'], {'tag_spam_block': true});
    });

    test('바꾸기가 거절되면 그 항목만 되돌리고 사유를 싣는다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.rejections['PUT $_team'] = (403, 'Forbidden');

      bloc.add(const TeamPreferenceEvent.tagSpamBlockToggled(true));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamPreferenceData> &&
            s.data.errorMessage != null,
      );

      expect(_data(bloc).preference.tagSpamBlock, isFalse);
      expect(_data(bloc).errorMessage, '(403) 권한이 없습니다.');
    });

    test('닉네임 형식 안내를 예시와 함께 켜면 둘 다 보낸다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(
        const TeamPreferenceEvent.nicknameFormatToggled(
          true,
          example: '  홍길동/백엔드 ',
        ),
      );
      await pumpEventQueue();

      expect(server.bodies['PUT $_team'], {
        'nickname_format_enforced': true,
        'nickname_format_example': '홍길동/백엔드',
      });
      expect(
        _data(bloc).preference,
        const TeamPreference(
          nicknameFormatEnforced: true,
          nicknameFormatExample: '홍길동/백엔드',
        ),
      );
    });

    test('예시와 함께 켜기가 실패하면 예시도 되돌린다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.rejections['PUT $_team'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(
        const TeamPreferenceEvent.nicknameFormatToggled(true, example: '홍길동'),
      );
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamPreferenceData> &&
            s.data.errorMessage != null,
      );

      expect(_data(bloc).preference, const TeamPreference());
    });

    test('끌 때는 안내 여부만 보낸다', () async {
      final server = FakePreferenceServer();
      server.team.addAll({
        'nickname_format_enforced': true,
        'nickname_format_example': '홍길동',
      });
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const TeamPreferenceEvent.nicknameFormatToggled(false));
      await pumpEventQueue();

      expect(server.bodies['PUT $_team'], {'nickname_format_enforced': false});
      expect(_data(bloc).preference.nicknameFormatExample, '홍길동');
    });

    test('앞 예시 변경이 늦게 실패해도 뒤에 바꾼 예시는 그대로 둔다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_team'] = gate.future;
      server.rejectionsOnce['PUT $_team'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(const TeamPreferenceEvent.nicknameExampleChanged('A'));
      await pumpEventQueue();
      bloc.add(const TeamPreferenceEvent.nicknameExampleChanged('B'));
      await pumpEventQueue();
      gate.complete();
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamPreferenceData> &&
            s.data.errorMessage != null,
      );

      expect(_data(bloc).preference.nicknameFormatExample, 'B');
    });

    test('연달아 바꾼 예시가 모두 실패하면 서버에 남은 예시로 되돌린다', () async {
      final server = FakePreferenceServer();
      server.team['nickname_format_example'] = '홍길동';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_team'] = gate.future;
      server.rejections['PUT $_team'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(const TeamPreferenceEvent.nicknameExampleChanged('A'));
      await pumpEventQueue();
      final nextGate = Completer<void>();
      server.gatesOnce['PUT $_team'] = nextGate.future;
      bloc.add(const TeamPreferenceEvent.nicknameExampleChanged('B'));
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      nextGate.complete();
      await pumpEventQueue();

      expect(_data(bloc).preference.nicknameFormatExample, '홍길동');
      expect(_data(bloc).errorMessage, isNotNull);
    });

    test('켰다가 바로 끈 요청이 모두 실패하면 꺼진 상태로 남는다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      final gate = Completer<void>();
      server.gatesOnce['PUT $_team'] = gate.future;
      server.rejections['PUT $_team'] = (500, '설정을 처리할 수 없습니다.');

      bloc.add(const TeamPreferenceEvent.tagSpamBlockToggled(true));
      await pumpEventQueue();
      final nextGate = Completer<void>();
      server.gatesOnce['PUT $_team'] = nextGate.future;
      bloc.add(const TeamPreferenceEvent.tagSpamBlockToggled(false));
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();
      nextGate.complete();
      await pumpEventQueue();

      expect(_data(bloc).preference.tagSpamBlock, isFalse);
    });

    test('빈 예시는 보내지 않는다', () async {
      final server = FakePreferenceServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(const TeamPreferenceEvent.nicknameExampleChanged('   '));
      await pumpEventQueue();

      expect(server.calls, isEmpty);
    });
  });

  group('화면', () {
    Future<FakePreferenceServer> pumpView(
      WidgetTester tester, [
      FakePreferenceServer? server,
    ]) async {
      final fake = server ?? FakePreferenceServer();
      await tester.pumpWidget(
        RepositoryProvider<PreferenceRepository>.value(
          value: _repository(fake),
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const TeamPreferenceView(teamId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      fake.calls.clear();
      return fake;
    }

    testWidgets('설정과 설명을 보여 준다', (tester) async {
      final server = FakePreferenceServer();
      server.team['nickname_format_example'] = '홍길동/백엔드';
      await pumpView(tester, server);

      expect(find.text('태그 스팸 차단'), findsOneWidget);
      expect(find.text('닉네임 형식 안내'), findsOneWidget);
      expect(find.text('홍길동/백엔드'), findsOneWidget);
    });

    testWidgets('예시 없이 안내를 켜면 예시부터 받아 함께 보낸다', (tester) async {
      final server = await pumpView(tester);

      await tester.tap(find.byType(CoworkSwitch).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '홍길동/백엔드');
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(server.bodies['PUT $_team'], {
        'nickname_format_enforced': true,
        'nickname_format_example': '홍길동/백엔드',
      });
      expect(find.text('홍길동/백엔드'), findsOneWidget);
    });

    testWidgets('예시를 받다 취소하면 켜지 않는다', (tester) async {
      final server = await pumpView(tester);

      await tester.tap(find.byType(CoworkSwitch).last);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(server.calls, isEmpty);
    });

    testWidgets('바꾸기가 거절되면 사유를 알린다', (tester) async {
      final server = await pumpView(tester);
      server.rejections['PUT $_team'] = (403, 'Forbidden');

      await tester.tap(find.byType(CoworkSwitch).first);
      await tester.pumpAndSettle();

      expect(find.text('(403) 권한이 없습니다.'), findsOneWidget);
    });
  });
}
