import 'dart:async';

import 'package:cowork_app/app/app_router.dart';
import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_repository.dart';
import 'package:cowork_app/feature/setting/data/preference_repository.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../feature/channel/chat_test_server.dart';
import '../feature/chat/channel_message_test_server.dart';

void main() {
  /// 실제 채널 라우트를 [location] 에서 연다. 홈은 표시용 글자만 둔다.
  Future<GoRouter> pumpAt(
    WidgetTester tester,
    String location, {
    FakeChatSocket? socket,
    FakeMessageGateway? gateway,
  }) async {
    gateway ??= FakeMessageGateway();
    final router = GoRouter(
      initialLocation: location,
      routes: [
        // 실제 홈처럼 Scaffold 가 있어야 닫힌 뒤 스낵바가 보인다.
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('홈')),
        ),
        channelRoute,
      ],
    );
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(
            value: ChannelRepository.withDio(messageDio(gateway, 'channel')),
          ),
          RepositoryProvider.value(
            value: MessageRepository.withDio(chat: messageDio(gateway, 'chat')),
          ),
          RepositoryProvider.value(value: chatFileRepositoryOf(gateway)),
          RepositoryProvider.value(
            value: DmRepository.withDio(
              chat: messageDio(gateway, 'chat'),
              channel: messageDio(gateway, 'channel'),
            ),
          ),
          RepositoryProvider.value(
            value: ProfileRepository.withDio(messageDio(gateway, 'user')),
          ),
          RepositoryProvider.value(
            value: PreferenceRepository.withDio(
              messageDio(gateway, 'preference'),
            ),
          ),
          RepositoryProvider.value(
            value: TeamRepository.withDio(messageDio(gateway, 'team')),
          ),
          RepositoryProvider<ChatSocket>.value(
            value: socket ?? FakeChatSocket(),
          ),
        ],
        child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('경로의 채널 id 로 채널 대화를 연다', (tester) async {
    await pumpAt(tester, '/chat/channel/10');

    // 가짜 게이트웨이의 채널 10 이름.
    expect(find.text('백엔드'), findsOneWidget);
  });

  testWidgets('채널 id 가 숫자가 아니면 홈으로 보낸다', (tester) async {
    final router = await pumpAt(tester, '/chat/channel/abc');

    expect(find.text('홈'), findsOneWidget);
    expect(router.state.uri.path, '/');
  });

  testWidgets('하위 화면도 채널 id 를 경로에 담는다', (tester) async {
    final router = await pumpAt(tester, '/chat/channel/10/settings');
    expect(router.state.pathParameters['channelId'], '10');

    // 설정 항목이 늘어 기본 테스트 화면(800x600)에서는 멤버 행이 아래로 밀려 있다.
    final members = find.textContaining(RegExp(r'^멤버 \d+명$'));
    await tester.ensureVisible(members);
    await tester.pumpAndSettle();
    await tester.tap(members);
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/chat/channel/10/members');
  });

  testWidgets('채널을 더 볼 수 없게 되면 사유를 알리고 위에 열린 화면까지 닫는다', (tester) async {
    final socket = FakeChatSocket();
    final router = await pumpAt(tester, '/', socket: socket);
    unawaited(router.push('/chat/channel/10'));
    await tester.pumpAndSettle();
    unawaited(router.push('/chat/channel/10/settings'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/chat/channel/10/settings');

    socket.push('channel:access:revoked', {'channelId': 10});
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/');
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('이 채널에 더 이상 접근할 수 없어요.'), findsOneWidget);
  });

  group('채널 삭제', () {
    /// 홈 위에 채널 10 을 열고, 채널 머리의 설정에서 삭제를 확인한다.
    Future<GoRouter> deleteFromSettings(
      WidgetTester tester,
      FakeMessageGateway gateway, {
      FakeChatSocket? socket,
    }) async {
      final router = await pumpAt(
        tester,
        '/',
        socket: socket,
        gateway: gateway,
      );
      unawaited(router.push('/chat/channel/10'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('채널 설정'));
      await tester.pumpAndSettle();
      // 위험 구역은 화면 아래에 있다.
      await tester.ensureVisible(find.text('채널 삭제'));
      await tester.tap(find.text('채널 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      return router;
    }

    testWidgets('설정에서 채널을 지우면 채널 화면까지 닫고 알린다', (tester) async {
      final gateway = FakeMessageGateway();
      final router = await deleteFromSettings(tester, gateway);
      await tester.pumpAndSettle();

      expect(gateway.calls, contains('DELETE /channel/channels/10'));
      expect(router.state.uri.path, '/');
      expect(find.text('채널을 삭제했어요.'), findsOneWidget);
    });

    testWidgets('지운 뒤 삭제 이벤트가 와도 홈은 닫지 않는다', (tester) async {
      final socket = FakeChatSocket();
      final router = await deleteFromSettings(
        tester,
        FakeMessageGateway(),
        socket: socket,
      );
      // 채널 화면이 닫히기 시작할 때까지 한 프레임씩 넘긴다.
      for (var i = 0; i < 20 && router.state.uri.path != '/'; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(router.state.uri.path, '/');
      socket.push('channel:deleted', {'channelId': 10, 'teamId': 1});
      await tester.pumpAndSettle();

      expect(find.text('홈'), findsOneWidget);
      expect(find.text('채널을 삭제했어요.'), findsOneWidget);
    });

    testWidgets('삭제 응답보다 삭제 이벤트가 먼저 와도 홈은 닫지 않는다', (tester) async {
      final socket = FakeChatSocket();
      final gate = Completer<void>();
      final gateway = FakeMessageGateway()
        ..callGates['DELETE /channel/channels/10'] = gate.future;
      final router = await deleteFromSettings(tester, gateway, socket: socket);
      await tester.pump();

      socket.push('channel:deleted', {'channelId': 10, 'teamId': 1});
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/');
      expect(find.text('홈'), findsOneWidget);
      expect(find.text('채널이 삭제됐어요.'), findsOneWidget);
    });

    testWidgets('권한이 없어 거절되면 다이얼로그에 사유를 보이고 닫지 않는다', (tester) async {
      final gateway = FakeMessageGateway()
        ..rejections['DELETE /channel/channels/10'] = (403, '채널 삭제 권한이 없습니다.');
      final router = await deleteFromSettings(tester, gateway);
      await tester.pumpAndSettle();

      expect(
        find.text('채널을 삭제하지 못했어요.\n(403) 채널 삭제 권한이 없습니다.'),
        findsOneWidget,
      );
      expect(router.state.uri.path, '/chat/channel/10/settings');
    });
  });

  testWidgets('채널로 바로 들어왔으면 닫을 때 홈으로 간다', (tester) async {
    final socket = FakeChatSocket();
    final router = await pumpAt(tester, '/chat/channel/10', socket: socket);

    socket.push('channel:deleted', {'channelId': 10, 'teamId': 1});
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/');
    expect(find.text('채널이 삭제됐어요.'), findsOneWidget);
  });

  group('같은 DM 채널을 어디서 열어도 차단 메뉴를 둔다', () {
    /// 나(1)와 도윤(2)의 DM 채널 10. 서버는 DM 채널에 팀을 두지 않는다.
    FakeMessageGateway dmGateway() => FakeMessageGateway()
      ..memberIds.removeWhere((id) => id == 3)
      ..channel['teamId'] = null
      ..blockedIds.add(2);

    for (final (from, location) in [
      // DM 목록은 DM 임을 쿼리로 알린다.
      ('DM 목록', '/chat/channel/10?dm=1&dmName=도윤'),
      // 알림·검색·딥링크는 채널 id 만 넘긴다.
      ('알림', '/chat/channel/10'),
    ]) {
      testWidgets('$from에서 열면 차단 안내를 보이고 차단을 풀 수 있다', (tester) async {
        final gateway = dmGateway();
        await pumpAt(tester, location, gateway: gateway);

        expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('대화 설정'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('차단 해제'));
        await tester.pumpAndSettle();

        expect(gateway.blockedIds, isEmpty);
      });
    }

    testWidgets('팀 채널을 채널 id 만으로 열면 차단 상태를 읽지 않는다', (tester) async {
      final gateway = FakeMessageGateway();
      await pumpAt(tester, '/chat/channel/10', gateway: gateway);

      expect(find.bySemanticsLabel('채널 설정'), findsOneWidget);
      expect(gateway.calls, isNot(contains('GET /chat/chat/block')));
    });
  });
}
