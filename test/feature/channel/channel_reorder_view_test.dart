import 'package:cowork_app/feature/channel/domain/channel.dart';
import 'package:cowork_app/feature/channel/domain/enums/channel_type.dart';
import 'package:cowork_app/feature/channel/presentation/views/channel_reorder_view.dart';
import 'package:cowork_app/feature/channel/presentation/views/chat_view.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'chat_test_server.dart';

Channel _channel(int id, String name, {int? projectId}) => Channel(
  id: '$id',
  name: name,
  type: ChannelType.chat,
  projectId: projectId,
  position: id,
);

final _groups = [
  ChannelGroup(
    name: '앱',
    projectId: 5,
    channels: [
      _channel(12, '기획', projectId: 5),
      _channel(13, '회의', projectId: 5),
    ],
  ),
  ChannelGroup(
    name: '서버',
    projectId: 6,
    channels: [_channel(11, '배포', projectId: 6)],
  ),
  ChannelGroup(name: '채널', channels: [_channel(10, '일반')]),
];

/// [label] 줄의 끌기 손잡이.
Finder _handleOf(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
  matching: find.byIcon(Icons.drag_handle),
);

/// 손잡이를 끌어 [dy] 만큼 옮긴다. 손잡이는 누르자마자 끌린다.
Future<void> _dragHandle(WidgetTester tester, Finder handle, double dy) async {
  final gesture = await tester.startGesture(tester.getCenter(handle));
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(Offset(0, dy / 10));
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(400, 900);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  group('순서 편집 화면', () {
    /// 편집 화면을 띄우고, 닫히면 돌려준 값을 [results] 에 남긴다.
    Future<List<List<ChannelGroup>?>> pumpView(
      WidgetTester tester,
      List<ChannelGroup> groups,
    ) async {
      final results = <List<ChannelGroup>?>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () async => results.add(
                  await context.push<List<ChannelGroup>>(
                    '/reorder',
                    extra: groups,
                  ),
                ),
                child: const Text('열기'),
              ),
            ),
          ),
          GoRoute(
            path: '/reorder',
            builder: (context, state) =>
                ChannelReorderView(groups: state.extra! as List<ChannelGroup>),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('카테고리를 끌어 옮기고 완료하면 바꾼 그룹 순서를 돌려준다', (tester) async {
      final results = await pumpView(tester, _groups);

      await _dragHandle(tester, _handleOf('앱'), 60);
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();

      expect(
        [for (final group in results.single!) group.name],
        ['서버', '앱', '채널'],
      );
    });

    testWidgets('그룹 안 채널을 끌어 옮기면 그 그룹 채널 순서만 바뀐다', (tester) async {
      final results = await pumpView(tester, _groups);

      await _dragHandle(tester, _handleOf('# 기획'), 60);
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();

      final groups = results.single!;
      expect([for (final group in groups) group.name], ['앱', '서버', '채널']);
      expect([for (final c in groups.first.channels) c.id], ['13', '12']);
    });

    testWidgets('채널이 하나뿐인 그룹은 옮길 게 없어 보이지 않는다', (tester) async {
      await pumpView(tester, _groups);

      expect(find.text('앱 채널'), findsOneWidget);
      expect(find.text('서버 채널'), findsNothing);
      expect(find.text('채널 채널'), findsNothing);
    });

    testWidgets('바꾸지 않고 완료하거나 취소하면 null 로 닫힌다', (tester) async {
      final results = await pumpView(tester, _groups);
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await _dragHandle(tester, _handleOf('앱'), 60);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(results, [null, null]);
    });

    testWidgets('옮길 수 있는 것이 없으면 빈 화면을 보인다', (tester) async {
      await pumpView(tester, [
        ChannelGroup(name: '채널', channels: [_channel(10, '일반')]),
      ]);

      expect(find.text('바꿀 순서가 없어요'), findsOneWidget);
    });
  });

  group('홈에서 순서 편집', () {
    setUp(() => ProfileStore.instance.currentUserId = 1);
    tearDown(() => ProfileStore.instance.currentUserId = null);

    FakeChatServer serverWithChannels() => FakeChatServer(
      channels: {
        1: [
          {'id': 10, 'name': '일반', 'viewType': 'TEXT', 'position': 0},
          {'id': 11, 'name': '배포', 'viewType': 'TEXT', 'position': 1},
        ],
      },
    );

    Future<void> pumpHome(WidgetTester tester, FakeChatServer server) async {
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const ChatView()),
          GoRoute(
            path: '/chat/reorder',
            builder: (context, state) =>
                ChannelReorderView(groups: state.extra! as List<ChannelGroup>),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        chatTestApp(server, theme: AppTheme.dark(), router: router),
      );
      await tester.pumpAndSettle();
    }

    Future<void> reorderFirstChannel(WidgetTester tester) async {
      await tester.tap(find.text('코워크'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('순서 편집'));
      await tester.pumpAndSettle();
      await _dragHandle(tester, _handleOf('# 일반'), 60);
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();
    }

    double topOf(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dy;

    testWidgets('팀 메뉴의 순서 편집에서 바꾼 순서로 저장하고 홈에 보인다', (tester) async {
      final server = serverWithChannels();
      await pumpHome(tester, server);

      await reorderFirstChannel(tester);

      expect(server.reorderedChannels, [
        [11, 10],
      ]);
      expect(topOf(tester, '배포'), lessThan(topOf(tester, '일반')));
    });

    testWidgets('저장이 거절되면 홈 순서를 되돌리고 사유를 알린다', (tester) async {
      final server = serverWithChannels()
        ..failReorderChannels = const ServerFailure(403, '채널 재정렬 권한이 없습니다.');
      await pumpHome(tester, server);

      await reorderFirstChannel(tester);

      expect(find.text('순서를 바꾸지 못했어요. (403) 채널 재정렬 권한이 없습니다.'), findsOneWidget);
      expect(topOf(tester, '일반'), lessThan(topOf(tester, '배포')));
    });
  });
}
