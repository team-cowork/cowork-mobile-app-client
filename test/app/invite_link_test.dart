import 'package:cowork_app/app/app_router.dart';
import 'package:cowork_app/app/auth_gate.dart';
import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/auth/data/auth_repository.dart';
import 'package:cowork_app/feature/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:cowork_app/feature/auth/presentation/views/login_view.dart';
import 'package:cowork_app/feature/notifications/data/repositories/notification_repository.dart';
import 'package:cowork_app/feature/team/data/pending_invite.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../feature/channel/chat_test_server.dart';
import '../feature/notes/notes_test_server.dart';
import '../feature/notifications/notification_test_stream.dart';

/// 세션 복원 결과만 테스트가 정한다. 로그인은 늘 성공한다.
class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository({required this.restores});

  final bool restores;

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  @override
  Future<bool> restoreSession() async => restores;

  @override
  Future<void> signIn() async {}
}

void main() {
  const code = 'aB3xK9mZ';
  final codeField = find.widgetWithText(CoworkTextField, '초대 코드');
  final join = find.widgetWithText(CoworkButton, '참여하기');

  // 기본 800x600 뷰에서는 시트 하단 CTA가 화면 밖이라 폰 크기로 맞춘다.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(400, 900);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearDefaultRouteNameTestValue(),
  );

  /// 백엔드팀(id 3, 채널 `api`)에 들어가는 [code] 를 가진 서버.
  FakeChatServer serverWithInvite() => FakeChatServer()
    ..joinableTeams[code] = {
      'id': 3,
      'name': '백엔드팀',
      'iconUrl': null,
      'myRole': 'MEMBER',
    }
    ..channels[3] = [
      {'id': 30, 'name': 'api', 'type': 'TEXT', 'viewType': 'TEXT'},
    ];

  /// 앱을 [link] 로 연다. 없으면 홈에서 시작한다. 실제 앱처럼 플랫폼이 준 첫 경로를
  /// 라우터가 받는다.
  Future<GoRouter> pumpApp(
    WidgetTester tester,
    FakeChatServer server, {
    String? link,
    bool signedIn = true,
  }) async {
    if (link != null) {
      tester.binding.platformDispatcher.defaultRouteNameTestValue = link;
    }
    final router = GoRouter(
      initialLocation: '/',
      onEnter: holdInviteLink,
      redirect: appLinkRedirect,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const AuthGate()),
        GoRoute(
          path: '/pushed',
          builder: (_, _) => const Scaffold(
            body: Column(children: [Text('위에 쌓인 화면'), TextField()]),
          ),
        ),
        inviteRoute,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: teamRepositoryOf(server)),
          RepositoryProvider.value(value: channelRepositoryOf(server)),
          RepositoryProvider.value(value: profileRepositoryOf(server)),
          RepositoryProvider.value(value: projectRepositoryOf(server)),
          RepositoryProvider.value(value: channelUnreadRepositoryOf(server)),
          RepositoryProvider<ChatSocket>.value(value: FakeChatSocket()),
          RepositoryProvider.value(
            value: NotificationRepository(FakeNotificationStream()),
          ),
          RepositoryProvider.value(value: PendingInvite()),
          // 회의록 탭으로 옮겨 보는 테스트가 쓴다.
          RepositoryProvider.value(value: notesRepositoryOf(FakeNotesServer())),
        ],
        child: BlocProvider(
          create: (_) =>
              AuthBloc(repository: _FakeAuthRepository(restores: signedIn))
                ..add(const AuthEvent.sessionRestored()),
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  /// 앱이 떠 있는 동안 OS 가 링크를 넘긴다.
  Future<void> pushLink(WidgetTester tester, String link) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/navigation',
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': link}),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
  }

  String? fieldText(WidgetTester tester) =>
      tester.widget<CoworkTextField>(codeField).controller?.text;

  testWidgets('앱 스킴 링크로 열면 홈 위에 코드를 채운 참여 시트를 띄우고, 누를 때 참여한다', (tester) async {
    final server = serverWithInvite();
    final router = await pumpApp(tester, server, link: 'cowork://invite/$code');

    expect(router.state.uri.path, '/');
    expect(fieldText(tester), code);
    // 링크만으로 들어가지 않는다. 웹처럼 사용자가 참여하기를 눌러야 한다.
    expect(server.requests, isNot(contains('POST /team/teams/join/$code')));

    await tester.tap(join);
    await tester.pumpAndSettle();

    expect(server.requests, contains('POST /team/teams/join/$code'));
    expect(find.text('백엔드팀'), findsOneWidget);
    expect(find.text('api'), findsOneWidget);
    expect(find.text('팀에 참여했어요.'), findsOneWidget);
  });

  testWidgets('웹 주소와 같은 경로(/invite/{code})로 열어도 같은 시트를 띄운다', (tester) async {
    await pumpApp(tester, serverWithInvite(), link: '/invite/$code');

    expect(fieldText(tester), code);
  });

  testWidgets('로그인 전이면 로그인 화면을 보여 주고, 로그인하면 이어서 참여 시트를 띄운다', (tester) async {
    await pumpApp(
      tester,
      serverWithInvite(),
      link: 'cowork://invite/$code',
      signedIn: false,
    );

    expect(find.byType(LoginView), findsOneWidget);
    expect(codeField, findsNothing);

    await tester.tap(find.bySemanticsLabel('DataGSM으로 로그인'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsNothing);
    expect(fieldText(tester), code);
  });

  testWidgets('작성 중에 링크를 누르면 쓰던 화면을 두고, 홈으로 돌아오면 시트를 띄운다', (tester) async {
    final router = await pumpApp(tester, serverWithInvite());
    router.push('/pushed').ignore();
    await tester.pumpAndSettle();
    expect(find.text('위에 쌓인 화면'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '쓰던 글');

    await pushLink(tester, 'cowork://invite/$code');

    expect(find.text('위에 쌓인 화면'), findsOneWidget);
    expect(find.text('쓰던 글'), findsOneWidget);
    expect(codeField, findsNothing);
    expect(find.textContaining('초대 링크를 받았어요'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();

    expect(find.text('위에 쌓인 화면'), findsNothing);
    expect(router.state.uri.path, '/');
    expect(fieldText(tester), code);
  });

  testWidgets('시트가 떠 있는 동안 다른 링크를 누르면 시트를 하나만 두고 새 코드로 바꾼다', (tester) async {
    await pumpApp(tester, serverWithInvite(), link: 'cowork://invite/old');
    expect(fieldText(tester), 'old');

    await pushLink(tester, 'cowork://invite/$code');

    expect(codeField, findsOneWidget);
    expect(fieldText(tester), code);
  });

  testWidgets('다른 탭에 있으면 채널 탭으로 옮겨 시트를 띄운다', (tester) async {
    await pumpApp(tester, serverWithInvite());
    final navBar = find.byType(CoworkBottomNavigationBar);
    await tester.tap(find.descendant(of: navBar, matching: find.text('회의록')));
    await tester.pumpAndSettle();
    expect(find.text('새 노트'), findsOneWidget);

    await pushLink(tester, 'cowork://invite/$code');
    await tester.tap(join);
    await tester.pumpAndSettle();

    // 참여한 팀이 바로 보인다.
    expect(find.text('백엔드팀'), findsOneWidget);
    expect(find.text('api'), findsOneWidget);
  });

  testWidgets('시트를 닫으면 같은 코드로 다시 뜨지 않는다', (tester) async {
    await pumpApp(tester, serverWithInvite(), link: 'cowork://invite/$code');

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(codeField, findsNothing);

    // 다른 팀으로 옮겨 홈을 다시 그려도 그대로다.
    await tester.tap(find.text('디'));
    await tester.pumpAndSettle();
    expect(codeField, findsNothing);
  });

  for (final link in ['cowork://invite', 'cowork://invite/a/b', 'cowork://x']) {
    testWidgets('코드를 알 수 없는 링크($link)는 홈만 연다', (tester) async {
      final router = await pumpApp(tester, serverWithInvite(), link: link);

      expect(router.state.uri.path, '/');
      expect(find.text('코워크'), findsOneWidget);
      expect(codeField, findsNothing);
    });
  }
}
