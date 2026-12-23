import 'package:cowork_app/feature/search/data/repositories/recent_search_repository.dart';
import 'package:cowork_app/feature/search/data/repositories/search_repository.dart';
import 'package:cowork_app/feature/search/domain/search_result.dart';
import 'package:cowork_app/feature/search/presentation/views/search_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_search_repository.dart';

Widget _app(
  FakeSearchRepository repository, {
  SearchView view = const SearchView(teamId: 3),
}) => MultiRepositoryProvider(
  providers: [
    RepositoryProvider<SearchRepository>.value(value: repository),
    RepositoryProvider<RecentSearchRepository>.value(
      value: FakeRecentSearchRepository(),
    ),
  ],
  child: MaterialApp(home: view),
);

/// 결과를 누르면 갈 채널 화면을 경로 글자로 대신하는 앱.
Widget _routedApp(
  FakeSearchRepository repository, {
  SearchView view = const SearchView(teamId: 3),
}) => MultiRepositoryProvider(
  providers: [
    RepositoryProvider<SearchRepository>.value(value: repository),
    RepositoryProvider<RecentSearchRepository>.value(
      value: FakeRecentSearchRepository(),
    ),
  ],
  child: MaterialApp.router(
    routerConfig: GoRouter(
      initialLocation: '/search',
      routes: [
        GoRoute(path: '/search', builder: (context, state) => view),
        GoRoute(
          path: '/chat/channel/:channelId',
          builder: (context, state) => Text(
            [
              '채널 ${state.pathParameters['channelId']}',
              ?state.uri.queryParameters['messageId'],
            ].join(' '),
          ),
        ),
      ],
    ),
  ),
);

/// [query] 로 검색하고 채널 `6`, 채널 `7` 의 메시지 하나를 결과로 받는다.
Future<void> _searchWithResults(
  WidgetTester tester,
  FakeSearchRepository repository,
  String query,
) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
  repository.channels[query]!.complete([
    const SearchChannelResult(id: '6', name: '백엔드방', description: ''),
  ]);
  repository.people[query]!.complete(const []);
  repository.messages['$query|null']!.complete(
    SearchMessagePage(
      messages: [
        SearchMessageResult(
          id: 'm1',
          channelId: 7,
          authorId: 1,
          content: '배포 메시지',
          highlights: const [],
          createdAt: DateTime.utc(2026, 11, 1),
        ),
      ],
      nextCursor: null,
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('메시지 결과가 화면을 못 채우면 스크롤하지 않아도 다음 페이지를 받는다', (tester) async {
    final repository = FakeSearchRepository();
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextField), '배포');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    repository.completeAll('배포', nextCursor: 'c1');
    await tester.pump();
    await tester.pump();

    expect(repository.messages.keys, contains('배포|c1'));
  });

  testWidgets('채널 결과를 누르면 그 채널 화면으로 간다', (tester) async {
    final repository = FakeSearchRepository();
    await tester.pumpWidget(_routedApp(repository));
    await _searchWithResults(tester, repository, '백엔드');

    await tester.tap(find.text('백엔드방'));
    await tester.pumpAndSettle();

    expect(find.text('채널 6'), findsOneWidget);
  });

  testWidgets('메시지 결과를 누르면 그 메시지를 보여 줄 채널로 간다', (tester) async {
    final repository = FakeSearchRepository();
    await tester.pumpWidget(_routedApp(repository));
    await _searchWithResults(tester, repository, '배포');

    await tester.tap(find.text('배포 메시지'));
    await tester.pumpAndSettle();

    expect(find.text('채널 7 m1'), findsOneWidget);
  });

  testWidgets('검색 중 로딩이 보여도 검색창 입력은 지워지지 않는다', (tester) async {
    final repository = FakeSearchRepository();
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextField), '배포');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('채널'), findsOneWidget, reason: '섹션이 로딩으로 보인다');
    expect(find.widgetWithText(TextField, '배포'), findsOneWidget);

    repository.completeAll('배포');
    await tester.pump();

    expect(find.widgetWithText(TextField, '배포'), findsOneWidget);
    expect(find.text('배포'), findsWidgets);
  });

  testWidgets('실패한 섹션만 재시도 카드로 바뀐다', (tester) async {
    final repository = FakeSearchRepository();
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextField), '도윤');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    repository.channels['도윤']!.complete([channelNamed('도윤방')]);
    repository.people['도윤']!.completeError(Exception('down'));
    repository.messages['도윤|null']!.complete(
      const SearchMessagePage(messages: [], nextCursor: null),
    );
    await tester.pump();

    expect(find.text('도윤방'), findsOneWidget);
    expect(find.text('사람 검색에 실패했어요'), findsOneWidget);
    expect(
      find.text('잠시 후 다시 시도해 주세요.'),
      findsOneWidget,
      reason: 'Dio 밖의 실패는 화면 기본 문구를 쓴다',
    );
    expect(find.text('메시지'), findsNothing, reason: '빈 섹션은 숨긴다');

    // 가짜 저장소는 같은 검색어 결과를 캐시한다. 비워 둬야 다시 묻는지 알 수 있다.
    repository.people.remove('도윤');
    await tester.tap(find.text('다시 시도'));
    await tester.pump();
    repository.people['도윤']!.complete([]);
    await tester.pump();

    expect(find.text('사람 검색에 실패했어요'), findsNothing);
    expect(find.text('도윤방'), findsOneWidget);
  });

  group('프로젝트 범위', () {
    const projectView = SearchView(teamId: 3, projectId: 7, projectName: '앱');

    testWidgets('범위를 알리고, 메시지 섹션만 보인다', (tester) async {
      final repository = FakeSearchRepository();
      await tester.pumpWidget(_app(repository, view: projectView));

      expect(find.text('앱 안의 메시지만 찾아요.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '배포');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.text('메시지'), findsOneWidget, reason: '메시지 섹션이 로딩으로 보인다');
      expect(find.text('채널'), findsNothing);
      expect(find.text('사람'), findsNothing);

      repository.projectMessages['7|배포|null']!.complete(
        SearchMessagePage(messages: [messageWithId('p-1')], nextCursor: null),
      );
      await tester.pump();

      expect(find.text('p-1'), findsOneWidget);
    });

    testWidgets('메시지가 없으면 결과 없음을 보인다', (tester) async {
      final repository = FakeSearchRepository();
      await tester.pumpWidget(_app(repository, view: projectView));

      await tester.enterText(find.byType(TextField), '없음');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      repository.projectMessages['7|없음|null']!.complete(
        const SearchMessagePage(messages: [], nextCursor: null),
      );
      await tester.pump();

      expect(find.text('검색 결과가 없어요'), findsOneWidget);
    });

    testWidgets('프로젝트 이름이 없으면 프로젝트로 안내한다', (tester) async {
      await tester.pumpWidget(
        _app(
          FakeSearchRepository(),
          view: const SearchView(teamId: 3, projectId: 7),
        ),
      );

      expect(find.text('프로젝트 안의 메시지만 찾아요.'), findsOneWidget);
    });

    testWidgets('메시지 결과를 누르면 그 메시지를 보여 줄 채널로 간다', (tester) async {
      final repository = FakeSearchRepository();
      await tester.pumpWidget(_routedApp(repository, view: projectView));

      await tester.enterText(find.byType(TextField), '배포');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      repository.projectMessages['7|배포|null']!.complete(
        SearchMessagePage(messages: [messageWithId('p-1')], nextCursor: null),
      );
      await tester.pump();
      await tester.tap(find.text('p-1'));
      await tester.pumpAndSettle();

      expect(find.text('채널 1 p-1'), findsOneWidget);
    });

    testWidgets('팀 전체 검색에는 범위 안내가 없다', (tester) async {
      await tester.pumpWidget(_app(FakeSearchRepository()));

      expect(find.textContaining('안의 메시지만 찾아요'), findsNothing);
    });
  });

  test('<em> 으로 감싼 구간만 강조 스타일이 된다', () {
    const base = TextStyle(fontWeight: FontWeight.w400);
    const em = TextStyle(fontWeight: FontWeight.w700);

    final spans = highlightSpansOf(
      'PR <em>재연결</em> 로직 <em>리뷰</em>',
      base: base,
      highlight: em,
    );

    expect(
      [for (final s in spans) (s.text, s.style)],
      [('PR ', base), ('재연결', em), (' 로직 ', base), ('리뷰', em)],
    );
  });
}
