import 'dart:async';

import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/channel/presentation/views/chat_view.dart';
import 'package:cowork_app/feature/notifications/data/repositories/notification_repository.dart';
import 'package:cowork_app/feature/notifications/presentation/views/notifications_view.dart';
import 'package:cowork_app/feature/team/data/pending_invite.dart';
import 'package:cowork_app/shared/widgets/unread_count_badge.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../notifications/notification_test_stream.dart';
import 'chat_test_server.dart';

void main() {
  Future<void> pumpChat(
    WidgetTester tester,
    FakeChatServer server, {
    FakeChatSocket? socket,
    NotificationRepository? notifications,
  }) async {
    await tester.pumpWidget(
      chatTestApp(
        server,
        socket: socket,
        notifications: notifications,
        theme: AppTheme.dark(),
        home: const ChatView(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('첫 팀의 이름과 채널을 서버에서 읽어 보여준다', (tester) async {
    await pumpChat(tester, FakeChatServer());

    expect(find.text('코워크'), findsOneWidget);
    expect(find.text('일반'), findsOneWidget);
    expect(find.text('배포'), findsOneWidget);
    expect(find.text('시안'), findsNothing);
  });

  testWidgets('단축 바에서 다른 팀을 누르면 그 팀의 채널로 바뀐다', (tester) async {
    await pumpChat(tester, FakeChatServer());

    await tester.tap(find.text('디'));
    await tester.pumpAndSettle();

    expect(find.text('디자인팀'), findsOneWidget);
    expect(find.text('시안'), findsOneWidget);
    expect(find.text('일반'), findsNothing);
  });

  testWidgets('팀 목록 조회가 실패하면 채널이 아니라 팀 단계 실패로 보여준다', (tester) async {
    final server = FakeChatServer()
      ..failTeams = const ServerFailure(503, '서비스를 잠시 사용할 수 없습니다.');
    await pumpChat(tester, server);

    expect(find.text('홈을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('팀 목록 조회 실패 · (503) 서비스를 잠시 사용할 수 없습니다.'), findsOneWidget);
    expect(find.textContaining('채널'), findsNothing);
  });

  testWidgets('채널 목록 조회가 실패하면 채널 단계 실패로 보여준다', (tester) async {
    final server = FakeChatServer()
      ..failChannels = const ServerFailure(403, '팀 멤버만 접근할 수 있습니다.');
    await pumpChat(tester, server);

    expect(find.text('채널 목록 조회 실패 · (403) 팀 멤버만 접근할 수 있습니다.'), findsOneWidget);
    expect(find.textContaining('팀 목록'), findsNothing);
  });

  testWidgets('연결이 끊겨 실패하면 네트워크 문제로 보여주고, 다시 시도로 복구한다', (tester) async {
    final server = FakeChatServer()..failTeams = const ServerFailure.offline();
    await pumpChat(tester, server);

    expect(find.text('팀 목록 조회 실패 · 네트워크에 연결할 수 없습니다.'), findsOneWidget);

    server.failTeams = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('코워크'), findsOneWidget);
    expect(find.text('일반'), findsOneWidget);
  });

  group('소켓', () {
    late FakeChatSocket socket;

    setUp(() => socket = FakeChatSocket());

    /// 서버가 팀 방으로 보내는 채널 payload. REST 와 달리 id 가 `channelId` 다.
    Map<String, dynamic> channel(int id, String name, {int teamId = 1}) => {
      'channelId': id,
      'teamId': teamId,
      'projectId': null,
      'name': name,
      'type': 'TEXT',
      'viewType': 'TEXT',
      'isPrivate': false,
    };

    testWidgets('보고 있는 팀 방만 구독하고, 팀을 바꾸면 구독도 옮긴다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);
      expect(socket.joined, {1});

      await tester.tap(find.text('디'));
      await tester.pumpAndSettle();
      expect(socket.joined, {2});
    });

    testWidgets('다른 곳에서 만든 채널이 목록 끝에 붙는다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);

      socket.push('channel:created', channel(50, '웹에서-만듦'));
      await tester.pumpAndSettle();

      expect(find.text('웹에서-만듦'), findsOneWidget);
      expect(find.text('일반'), findsOneWidget);
    });

    testWidgets('다른 팀의 채널 이벤트는 반영하지 않는다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);

      socket.push('channel:created', channel(50, '남의-팀', teamId: 2));
      await tester.pumpAndSettle();

      expect(find.text('남의-팀'), findsNothing);
    });

    testWidgets('바뀐 채널은 그 자리에서 바뀌고, 지워지거나 못 읽게 된 채널은 빠진다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);

      socket.push('channel:updated', channel(10, '공지'));
      await tester.pumpAndSettle();
      expect(find.text('공지'), findsOneWidget);
      expect(find.text('일반'), findsNothing);

      socket.push('channel:deleted', {'channelId': 10, 'teamId': 1});
      await tester.pumpAndSettle();
      expect(find.text('공지'), findsNothing);

      socket.push('channel:access:revoked', {'channelId': 11});
      await tester.pumpAndSettle();
      expect(find.text('배포'), findsNothing);
    });

    testWidgets('내가 만든 채널이 이벤트로 다시 와도 한 번만 보인다', (tester) async {
      // 기본 800x600 에서는 시트 하단 CTA 가 화면 밖이라 폰 크기로 맞춘다.
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final server = FakeChatServer();
      await pumpChat(tester, server, socket: socket);

      await tester.tap(find.text('코워크'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('채널 만들기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '새-채널');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CoworkButton, '채널 만들기'));
      await tester.pumpAndSettle();
      expect(server.created, hasLength(1));

      // 가짜 서버가 붙인 id(100)로 서버 이벤트가 뒤따라온다.
      socket.push('channel:created', channel(100, '새-채널'));
      await tester.pumpAndSettle();

      expect(find.text('새-채널'), findsOneWidget);
    });

    testWidgets('보던 팀에서 빠지면 남은 팀으로 옮기고 구독도 옮긴다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);

      socket.push('team:access:revoked', {'teamId': 1});
      await tester.pumpAndSettle();

      expect(find.text('디자인팀'), findsOneWidget);
      expect(find.text('시안'), findsOneWidget);
      expect(find.text('코'), findsNothing);
      expect(socket.joined, {2});
    });

    testWidgets('마지막 팀에서 빠지면 빈 화면이 되고 구독을 모두 끊는다', (tester) async {
      final server = FakeChatServer(
        teams: [
          {'id': 1, 'name': '코워크'},
        ],
      );
      await pumpChat(tester, server, socket: socket);

      socket.push('team:access:revoked', {'teamId': 1});
      await tester.pumpAndSettle();

      expect(find.text('아직 속한 팀이 없어요'), findsOneWidget);
      expect(socket.joined, isEmpty);
    });

    testWidgets('채널 목록을 읽는 동안 온 변경은 목록을 받은 뒤 반영한다', (tester) async {
      final server = FakeChatServer();
      final gate = Completer<void>();
      server.channelGates[2] = gate.future;
      await pumpChat(tester, server, socket: socket);

      await tester.tap(find.text('디'));
      await tester.pump();
      socket.push('channel:created', channel(50, '읽는-중-생김', teamId: 2));
      socket.push('channel:deleted', {'channelId': 20, 'teamId': 2});
      await tester.pump();

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('읽는-중-생김'), findsOneWidget);
      expect(find.text('시안'), findsNothing);
    });

    testWidgets('읽던 팀에서 빠져 다른 팀으로 옮기면, 늦게 온 응답은 버린다', (tester) async {
      final server = FakeChatServer();
      final gate = Completer<void>();
      server.channelGates[2] = gate.future;
      await pumpChat(tester, server, socket: socket);

      await tester.tap(find.text('디'));
      await tester.pump();
      // 디자인팀을 읽는 중에 그 팀에서 빠져 코워크로 돌아간다.
      socket.push('team:access:revoked', {'teamId': 2});
      await tester.pumpAndSettle();
      expect(find.text('일반'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('일반'), findsOneWidget);
      expect(find.text('시안'), findsNothing);
    });

    testWidgets('홈을 떠나면 팀 방 구독을 끊는다', (tester) async {
      await pumpChat(tester, FakeChatServer(), socket: socket);
      expect(socket.joined, {1});

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();

      expect(socket.joined, isEmpty);
    });
  });

  testWidgets('속한 팀이 없으면 빈 화면을 보여준다', (tester) async {
    await pumpChat(tester, FakeChatServer(teams: []));

    expect(find.text('아직 속한 팀이 없어요'), findsOneWidget);
    expect(find.text('홈을 불러오지 못했어요'), findsNothing);
  });

  group('안 읽은 수', () {
    int unreadRequests(FakeChatServer server) => server.requests
        .where((r) => r == 'GET /chat/chat/teams/1/unread')
        .length;

    Finder badgeOf(String channelName) => find.descendant(
      of: find.ancestor(of: find.text(channelName), matching: find.byType(Row)),
      matching: find.byType(UnreadCountBadge),
    );

    testWidgets('안 읽은 채널 옆에 숫자 배지를 두고, 0 이면 두지 않는다', (tester) async {
      final server = FakeChatServer()..unread[1] = {10: 3, 11: 0};
      await pumpChat(tester, server);

      expect(
        find.descendant(of: badgeOf('일반'), matching: find.text('3')),
        findsOneWidget,
      );
      expect(badgeOf('배포'), findsNothing);
    });

    testWidgets('읽음 처리돼 0 이 오면 배지가 사라진다', (tester) async {
      final socket = FakeChatSocket();
      final server = FakeChatServer()..unread[1] = {10: 3};
      await pumpChat(tester, server, socket: socket);

      socket.push('channel:unread:updated', {
        'channelId': 10,
        'unreadCount': 0,
      });
      await tester.pumpAndSettle();

      expect(find.byType(UnreadCountBadge), findsNothing);
    });

    testWidgets('보이는 동안 30초마다 다시 읽는다', (tester) async {
      final server = FakeChatServer();
      await pumpChat(tester, server);
      expect(unreadRequests(server), 1);

      // 다른 사람이 메시지를 보냈다. 서버는 이를 소켓으로 알리지 않는다.
      server.unread[1] = {10: 2};
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();

      expect(unreadRequests(server), 2);
      expect(
        find.descendant(of: badgeOf('일반'), matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('위에 다른 화면이 쌓인 동안은 읽지 않고, 돌아오면 바로 읽는다', (tester) async {
      final server = FakeChatServer();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const ChatView(),
            routes: [
              GoRoute(
                path: 'pushed',
                builder: (_, _) => const Scaffold(body: Text('채널 화면')),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        chatTestApp(server, router: router, theme: AppTheme.dark()),
      );
      await tester.pumpAndSettle();
      expect(unreadRequests(server), 1);

      router.push('/pushed');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(unreadRequests(server), 1);

      server.unread[1] = {10: 4};
      router.pop();
      await tester.pumpAndSettle();

      expect(unreadRequests(server), 2);
      expect(
        find.descendant(of: badgeOf('일반'), matching: find.text('4')),
        findsOneWidget,
      );
    });
  });

  group('다른 사람이 나를 팀에 넣으면(MEMBER_INVITED)', () {
    /// 알림을 받기 시작한 저장소. testWidgets 본문 안에서 불러야 한다. setUp 에서
    /// 만들면 구독이 가짜 시간 밖에서 열려 pumpAndSettle 로 알림이 흘러가지 않는다.
    (FakeNotificationStream, NotificationRepository) startNotifications() {
      final stream = FakeNotificationStream();
      final notifications = NotificationRepository(stream)..start();
      addTearDown(notifications.dispose);
      return (stream, notifications);
    }

    /// 서버 팀 목록에 [teamId] 팀을 넣고 초대 알림을 보낸다.
    Future<void> inviteTo(
      WidgetTester tester,
      FakeNotificationStream stream,
      FakeChatServer server,
      int teamId,
      String name,
    ) async {
      server.teams.add({
        'id': teamId,
        'name': name,
        'iconUrl': null,
        'myRole': 'MEMBER',
      });
      server.channels[teamId] = [
        {'id': 50, 'name': '초대-채널', 'type': 'TEXT', 'viewType': 'TEXT'},
      ];
      stream.push({
        'type': 'MEMBER_INVITED',
        'title': '팀 초대',
        'teamId': teamId,
      });
      await tester.pumpAndSettle();
    }

    testWidgets('팀이 없던 홈은 바로 그 팀으로 들어간다', (tester) async {
      final server = FakeChatServer(teams: []);
      final (stream, notifications) = startNotifications();
      await pumpChat(tester, server, notifications: notifications);
      expect(find.text('아직 속한 팀이 없어요'), findsOneWidget);

      await inviteTo(tester, stream, server, 5, '초대받은 팀');

      expect(find.text('아직 속한 팀이 없어요'), findsNothing);
      expect(find.text('초대받은 팀'), findsOneWidget);
      expect(find.text('초대-채널'), findsOneWidget);
    });

    testWidgets('보던 팀이 있으면 보던 화면은 두고 단축 바에만 붙인다', (tester) async {
      final server = FakeChatServer();
      final (stream, notifications) = startNotifications();
      await pumpChat(tester, server, notifications: notifications);
      expect(find.byType(CoworkAvatar), findsNWidgets(2));

      await inviteTo(tester, stream, server, 5, '초대받은 팀');

      expect(find.text('코워크'), findsOneWidget);
      expect(find.text('일반'), findsOneWidget);
      expect(find.text('초대-채널'), findsNothing);
      expect(find.byType(CoworkAvatar), findsNWidgets(3));
    });

    testWidgets('이미 아는 팀이면 팀 목록을 다시 읽지 않는다', (tester) async {
      final server = FakeChatServer();
      final (stream, notifications) = startNotifications();
      await pumpChat(tester, server, notifications: notifications);

      stream.push({'type': 'MEMBER_INVITED', 'title': '팀 초대', 'teamId': 2});
      await tester.pumpAndSettle();

      expect(
        server.requests.where((r) => r == 'GET /team/teams'),
        hasLength(1),
      );
    });

    testWidgets('다시 읽기에 실패하면 보던 화면을 그대로 둔다', (tester) async {
      final server = FakeChatServer();
      final (stream, notifications) = startNotifications();
      await pumpChat(tester, server, notifications: notifications);

      server.failTeams = const ServerFailure.offline();
      await inviteTo(tester, stream, server, 5, '초대받은 팀');

      expect(find.text('홈을 불러오지 못했어요'), findsNothing);
      expect(find.text('일반'), findsOneWidget);
      expect(find.byType(CoworkAvatar), findsNWidgets(2));
    });
  });

  testWidgets('팀 알림을 누르면 아직 모르는 팀이어도 그 팀으로 옮긴다', (tester) async {
    final server = FakeChatServer(teams: []);
    final stream = FakeNotificationStream();
    final notifications = NotificationRepository(stream)..start();
    addTearDown(notifications.dispose);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: teamRepositoryOf(server)),
          RepositoryProvider.value(value: channelRepositoryOf(server)),
          RepositoryProvider.value(value: profileRepositoryOf(server)),
          RepositoryProvider.value(value: projectRepositoryOf(server)),
          RepositoryProvider.value(value: channelUnreadRepositoryOf(server)),
          RepositoryProvider<ChatSocket>.value(value: FakeChatSocket()),
          RepositoryProvider.value(value: PendingInvite()),
          RepositoryProvider.value(value: notifications),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const ChatView(),
                routes: [
                  GoRoute(
                    path: 'notifications',
                    builder: (_, _) => const NotificationsView(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('아직 속한 팀이 없어요'), findsOneWidget);

    // SSE 가 끊긴 사이 팀에 들어가 초대 알림은 놓쳤고, 그 팀의 다른 알림을 받았다.
    server.teams.add({
      'id': 5,
      'name': '초대받은 팀',
      'iconUrl': null,
      'myRole': 'MEMBER',
    });
    stream.push({
      'type': 'PROJECT_TASK_ASSIGNED',
      'title': '할 일 배정',
      'teamId': 5,
    });
    await tester.pumpAndSettle();
    expect(find.text('아직 속한 팀이 없어요'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('알림'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('할 일 배정'));
    await tester.pumpAndSettle();

    expect(find.text('초대받은 팀'), findsOneWidget);
    expect(find.text('아직 속한 팀이 없어요'), findsNothing);
  });

  group('프로젝트 설정', () {
    /// 프로젝트 5(앱)가 있는 홈. 설정 화면 자리에는 결과를 골라 닫는 화면을 둔다.
    Future<FakeChatServer> pumpWithProject(WidgetTester tester) async {
      final server = FakeChatServer()
        ..projects[1] = [
          {'id': 5, 'name': '앱'},
        ];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const ChatView(),
            routes: [
              GoRoute(
                path: 'projects/:projectId/settings',
                builder: (context, state) => Scaffold(
                  body: Column(
                    children: [
                      Text('프로젝트 ${state.pathParameters['projectId']} 설정'),
                      TextButton(
                        onPressed: () => context.pop(true),
                        child: const Text('지우고 닫기'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        chatTestApp(server, router: router, theme: AppTheme.dark()),
      );
      await tester.pumpAndSettle();
      return server;
    }

    testWidgets('프로젝트 그룹 이름을 길게 누르면 그 프로젝트 설정을 연다', (tester) async {
      await pumpWithProject(tester);

      await tester.longPress(find.text('앱'));
      await tester.pumpAndSettle();

      expect(find.text('프로젝트 5 설정'), findsOneWidget);
    });

    testWidgets('채널 그룹은 길게 눌러도 설정을 열지 않는다', (tester) async {
      await pumpWithProject(tester);

      await tester.longPress(find.text('채널'));
      await tester.pumpAndSettle();

      expect(find.textContaining('프로젝트'), findsNothing);
      expect(find.text('채널'), findsOneWidget);
    });

    testWidgets('프로젝트를 지우고 돌아오면 알리고 프로젝트 목록을 다시 읽는다', (tester) async {
      final server = await pumpWithProject(tester);
      await tester.longPress(find.text('앱'));
      await tester.pumpAndSettle();
      server.projects[1] = [];
      server.requests.clear();

      await tester.tap(find.text('지우고 닫기'));
      await tester.pumpAndSettle();

      expect(find.text('프로젝트를 삭제했어요.'), findsOneWidget);
      expect(server.requests, contains('GET /project/projects'));
      expect(find.text('앱'), findsNothing);
    });
  });

  testWidgets('프로젝트 그룹 헤더의 검색은 그 프로젝트 범위로 검색 화면을 연다', (tester) async {
    final server = FakeChatServer()
      ..projects[1] = [
        {'id': 5, 'name': '앱 & 웹'},
      ];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const ChatView(),
          routes: [
            GoRoute(
              path: 'search',
              builder: (_, state) => Scaffold(
                body: Text(
                  [
                    for (final key in ['teamId', 'projectId', 'projectName'])
                      '$key=${state.uri.queryParameters[key]}',
                  ].join(' '),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      chatTestApp(server, router: router, theme: AppTheme.dark()),
    );
    await tester.pumpAndSettle();

    // 프로젝트 밖 채널 그룹은 상단 검색을 쓴다.
    expect(find.bySemanticsLabel('채널 에서 메시지 검색'), findsNothing);

    await tester.tap(find.bySemanticsLabel('앱 & 웹 에서 메시지 검색'));
    await tester.pumpAndSettle();

    expect(find.text('teamId=1 projectId=5 projectName=앱 & 웹'), findsOneWidget);
  });
}
