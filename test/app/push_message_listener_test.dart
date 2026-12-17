import 'package:cowork_app/app/push_message_listener.dart';
import 'package:cowork_app/feature/notifications/data/repositories/push_message_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../feature/notifications/push_test_messages.dart';

void main() {
  late FakePushMessages messages;
  late PushMessageRepository repository;
  late GoRouter router;

  setUp(() {
    messages = FakePushMessages();
    repository = PushMessageRepository(messages, myAccountId: () async => 7);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('홈')),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const Scaffold(body: Text('알림 화면')),
        ),
      ],
    );
  });

  tearDown(() => repository.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: repository,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) =>
              PushMessageListener(router: router, child: child!),
        ),
      ),
    );
    repository.start();
  }

  testWidgets('앞에서 받은 푸시를 배너로 보여 주고, 보기를 누르면 알림 화면으로 간다', (tester) async {
    await pumpApp(tester);

    messages.foregroundController.add(push());
    await tester.pumpAndSettle();

    expect(find.text('새 메시지\n안녕하세요'), findsOneWidget);

    await tester.tap(find.text('보기'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/notifications');
  });

  testWidgets('푸시를 누르면 알림 화면으로 간다', (tester) async {
    await pumpApp(tester);

    messages.openedController.add(push());
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/notifications');
    expect(find.text('알림 화면'), findsOneWidget);
  });

  testWidgets('다른 계정의 푸시는 보여 주지도 이동하지도 않는다', (tester) async {
    await pumpApp(tester);

    messages.foregroundController.add(push(accountId: '8'));
    messages.openedController.add(push(eventId: 'e2', accountId: '8'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(router.state.uri.path, '/');
  });

  testWidgets('로그아웃하면 이전 계정의 배너를 걷고, 보기를 눌러도 옮기지 않는다', (tester) async {
    await pumpApp(tester);
    messages.foregroundController.add(push());
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);

    repository.stop();
    await tester.pump();
    // 닫히는 동안 남아 있는 보기 버튼을 눌러도 옮기지 않는다.
    await tester.tap(find.text('보기'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(router.state.uri.path, '/');
  });

  testWidgets('이미 알림 화면이면 푸시를 눌러도 또 쌓지 않는다', (tester) async {
    await pumpApp(tester);
    messages.openedController.add(push());
    await tester.pumpAndSettle();
    final depth = router.routerDelegate.currentConfiguration.matches.length;

    messages.openedController.add(push(eventId: 'e2'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/notifications');
    expect(router.routerDelegate.currentConfiguration.matches.length, depth);
  });

  testWidgets('서로 다른 푸시가 연달아 눌려도 알림 화면은 한 번만 연다', (tester) async {
    await pumpApp(tester);

    messages.openedController
      ..add(push())
      ..add(push(eventId: 'e2'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/notifications');
    expect(router.routerDelegate.currentConfiguration.matches, hasLength(2));
  });
}
