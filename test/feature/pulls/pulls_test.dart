import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/issues/domain/issue_target.dart';
import 'package:cowork_app/feature/issues/presentation/views/issues_view.dart';
import 'package:cowork_app/feature/pulls/domain/enums/pull_action.dart';
import 'package:cowork_app/feature/pulls/domain/enums/pull_review_decision.dart';
import 'package:cowork_app/feature/pulls/domain/pull_detail_args.dart';
import 'package:cowork_app/feature/pulls/presentation/blocs/pull_detail/pull_detail_bloc.dart';
import 'package:cowork_app/feature/pulls/presentation/blocs/pulls/pulls_bloc.dart';
import 'package:cowork_app/feature/pulls/presentation/views/pull_detail_view.dart';
import 'package:cowork_app/feature/pulls/presentation/views/pulls_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../issues/issue_test_server.dart';
import 'pull_test_server.dart';

const _target = IssueTarget(projectId: 1, repoId: 7, label: '개발 · backend');
const _repo = FakePullServer.repo;

PullsData _data(PullsBloc bloc) => (bloc.state as AsyncSuccess<PullsData>).data;

Future<PullsBloc> _loadedList(FakePullServer server) async {
  final bloc = PullsBloc(pullRepositoryOf(server), _target)
    ..add(const PullsEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading<PullsData>);
  return bloc;
}

Future<PullDetailBloc> _loadedDetail(FakePullServer server) async {
  final bloc = PullDetailBloc(pullRepositoryOf(server), _target, 12)
    ..add(const PullDetailEvent.requested());
  await bloc.stream.firstWhere(
    (s) =>
        s.detail is! AsyncLoading<Object> &&
        s.detail is! AsyncInitial<Object> &&
        s.files is! AsyncLoading<Object>,
  );
  return bloc;
}

void main() {
  group('PR 목록 Bloc', () {
    test('리뷰 중과 초안을 나눠 읽는다', () async {
      final bloc = await _loadedList(FakePullServer());
      addTearDown(bloc.close);

      expect(_data(bloc).inReview.map((p) => p.number), [12, 10]);
      expect(_data(bloc).draft.map((p) => p.number), [15]);
    });

    test('읽지 못하면 서버 사유로 실패한다', () async {
      final server = FakePullServer()
        ..failing['GET $_repo'] = (502, 'GitHub 연동 서버와 통신할 수 없습니다.');
      final bloc = await _loadedList(server);
      addTearDown(bloc.close);

      expect(
        bloc.state,
        const AsyncFailure<PullsData>('(502) GitHub 연동 서버와 통신할 수 없습니다.'),
      );
    });

    test('새로고침이 실패하면 보던 목록을 둔다', () async {
      final server = FakePullServer();
      final bloc = await _loadedList(server);
      addTearDown(bloc.close);
      server.failing['GET $_repo'] = (500, '서버 오류');

      final done = Completer<void>();
      bloc.add(PullsEvent.refreshed(done: done));
      await done.future;

      expect(_data(bloc).inReview, hasLength(2));
    });

    test('뺀 PR 은 서버 목록에 아직 있어도 다시 읽을 때 걸러 낸다', () async {
      final server = FakePullServer();
      final bloc = await _loadedList(server);
      addTearDown(bloc.close);

      bloc.add(const PullsEvent.removed(12));
      final done = Completer<void>();
      bloc.add(PullsEvent.refreshed(done: done));
      await done.future;

      expect(_data(bloc).inReview.map((p) => p.number), [10]);
    });

    test('뺀 PR 이 서버 목록에서 빠졌다가 다시 열리면 보인다', () async {
      final server = FakePullServer();
      final bloc = await _loadedList(server);
      addTearDown(bloc.close);
      Future<void> refresh() {
        final done = Completer<void>();
        bloc.add(PullsEvent.refreshed(done: done));
        return done.future;
      }

      final all = server.inReview;
      bloc.add(const PullsEvent.removed(12));
      server.inReview = [all.last];
      await refresh();
      server.inReview = all;
      await refresh();

      expect(_data(bloc).inReview.map((p) => p.number), [12, 10]);
    });

    test('머지하거나 닫은 PR 을 다시 읽지 않고 뺀다', () async {
      final server = FakePullServer();
      final bloc = await _loadedList(server);
      addTearDown(bloc.close);
      server.calls.clear();

      bloc.add(const PullsEvent.removed(12));
      await pumpEventQueue();

      expect(_data(bloc).inReview.map((p) => p.number), [10]);
      expect(server.calls, isEmpty);
    });
  });

  group('PR 상세 Bloc', () {
    test('상세와 바뀐 파일을 읽는다', () async {
      final bloc = await _loadedDetail(FakePullServer());
      addTearDown(bloc.close);

      expect((bloc.state.detail as AsyncSuccess).data.headRef, 'feat/login');
      expect((bloc.state.files as AsyncSuccess).data, hasLength(2));
    });

    test('파일을 못 읽어도 상세는 보이고, 파일만 다시 읽는다', () async {
      final server = FakePullServer()
        ..failing['GET $_repo/12/files'] = (502, 'GitHub 연동 오류');
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);

      expect(bloc.state.detail, isA<AsyncSuccess<Object>>());
      expect(bloc.state.files, isA<AsyncFailure<Object>>());

      server.failing.clear();
      server.calls.clear();
      bloc.add(const PullDetailEvent.filesRequested());
      await bloc.stream.firstWhere((s) => s.files is AsyncSuccess<Object>);

      expect(server.calls, ['GET $_repo/12/files']);
    });

    test('승인 뒤 상세를 다시 읽지 못해도 보던 상세를 두고 알린다', () async {
      final server = FakePullServer();
      server.onApprove = () =>
          server.failing['GET $_repo/12'] = (502, 'GitHub 연동 오류');
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);
      final before = bloc.state.detail;

      bloc.add(const PullDetailEvent.actionRequested(PullAction.approve));
      final state = await bloc.stream.firstWhere((s) => s.notice != null);

      expect(state.notice, 'PR을 승인했어요.');
      expect(state.detail, before);
    });

    test('승인하면 상세를 다시 읽어 리뷰 결정을 보이고 알린다', () async {
      final server = FakePullServer();
      server.onApprove = () =>
          server.detail = detailJson(12, reviewDecision: 'APPROVED');
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);

      bloc.add(const PullDetailEvent.actionRequested(PullAction.approve));
      final state = await bloc.stream.firstWhere((s) => s.notice != null);

      expect(state.notice, 'PR을 승인했어요.');
      expect(state.pending, isNull);
      expect(state.done, isNull);
      expect(
        (state.detail as AsyncSuccess).data.reviewDecision,
        PullReviewDecision.approved,
      );
    });

    test('머지가 끝나면 done 으로 알린다', () async {
      final server = FakePullServer();
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);

      bloc.add(const PullDetailEvent.actionRequested(PullAction.merge));
      final state = await bloc.stream.firstWhere((s) => s.done != null);

      expect(state.done, PullAction.merge);
      expect(state.pending, isNull);
      expect(server.calls.last, 'POST $_repo/12/merge');
    });

    for (final action in [PullAction.approve, PullAction.merge]) {
      test('보는 사이 파일이 바뀌었으면 ${action.name} 을 보내지 않고 새 파일을 보인다', () async {
        final server = FakePullServer();
        final bloc = await _loadedDetail(server);
        addTearDown(bloc.close);
        server.files = [
          {...server.files.first, 'patch': '@@ -1 +1 @@\n-old\n+changed'},
        ];

        bloc.add(PullDetailEvent.actionRequested(action));
        final state = await bloc.stream.firstWhere((s) => s.notice != null);

        expect(server.calls.where((c) => c.startsWith('POST')), isEmpty);
        expect((state.files as AsyncSuccess).data, hasLength(1));
        expect(state.pending, isNull);

        // 새 파일을 봤으니 다시 누르면 보낸다.
        bloc.add(PullDetailEvent.actionRequested(action));
        await pumpEventQueue();
        expect(server.calls, contains('POST $_repo/12/${action.name}'));
      });
    }

    test('바뀐 파일을 다시 확인하지 못하면 머지를 보내지 않는다', () async {
      final server = FakePullServer();
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);
      server.failing['GET $_repo/12/files'] = (500, '서버 오류');

      bloc.add(const PullDetailEvent.actionRequested(PullAction.merge));
      final state = await bloc.stream.firstWhere((s) => s.notice != null);

      expect(server.calls.where((c) => c.startsWith('POST')), isEmpty);
      expect(state.pending, isNull);
      expect(state.done, isNull);
    });

    test('충돌로 머지하지 못하면 서버 사유를 알리고 그대로 둔다', () async {
      final server = FakePullServer()
        ..failing['POST $_repo/12/merge'] = (409, '병합할 수 없는 PR입니다.');
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);

      bloc.add(const PullDetailEvent.actionRequested(PullAction.merge));
      final state = await bloc.stream.firstWhere((s) => s.notice != null);

      expect(state.notice, '(409) 병합할 수 없는 PR입니다.');
      expect(state.pending, isNull);
      expect(state.done, isNull);
    });

    test('같은 사유로 연달아 실패해도 매번 알린다', () async {
      final server = FakePullServer()
        ..failing['POST $_repo/12/approve'] = (403, '본인이 작성한 PR입니다.');
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);
      final notices = <String>[];
      final subscription = bloc.stream.listen((s) {
        if (s.notice != null) notices.add(s.notice!);
      });
      addTearDown(subscription.cancel);

      bloc.add(const PullDetailEvent.actionRequested(PullAction.approve));
      await pumpEventQueue();
      bloc.add(const PullDetailEvent.actionRequested(PullAction.approve));
      await pumpEventQueue();

      expect(notices, ['(403) 본인이 작성한 PR입니다.', '(403) 본인이 작성한 PR입니다.']);
    });

    test('답을 기다리는 동안 들어온 동작은 보내지 않는다', () async {
      final server = FakePullServer();
      final bloc = await _loadedDetail(server);
      addTearDown(bloc.close);
      server.calls.clear();

      bloc
        ..add(const PullDetailEvent.actionRequested(PullAction.close))
        ..add(const PullDetailEvent.actionRequested(PullAction.merge));
      await bloc.stream.firstWhere((s) => s.done != null);
      bloc.add(const PullDetailEvent.actionRequested(PullAction.approve));
      await pumpEventQueue();

      expect(server.calls, ['POST $_repo/12/close']);
      expect(bloc.state.done, PullAction.close);
    });
  });

  group('화면', () {
    Future<void> pumpPulls(WidgetTester tester, FakePullServer server) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: pullRepositoryOf(server),
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const PullsView(target: _target),
                ),
                GoRoute(
                  path: '/pulls/detail',
                  builder: (_, state) =>
                      PullDetailView(args: state.extra! as PullDetailArgs),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('리뷰 중 PR 을 보여 주고 초안 탭에서 초안을 보여 준다', (tester) async {
      await pumpPulls(tester, FakePullServer());

      expect(find.text('로그인 화면'), findsOneWidget);
      expect(find.text('기능'), findsOneWidget);
      expect(find.text('작업 중'), findsNothing);

      await tester.tap(find.text('초안 1'));
      await tester.pumpAndSettle();

      expect(find.text('작업 중'), findsOneWidget);
      expect(find.text('로그인 화면'), findsNothing);

      await tester.tap(find.text('리뷰 중 2'));
      await tester.pumpAndSettle();

      expect(find.text('로그인 화면'), findsOneWidget);
    });

    testWidgets('바뀐 파일의 더하고 뺀 줄을 모두 더해 보인다', (tester) async {
      final server = FakePullServer()
        ..files = [
          {
            'filename': 'lib/a.dart',
            'status': 'modified',
            'additions': 10,
            'deletions': 2,
            'patch': null,
          },
          {
            'filename': 'lib/b.dart',
            'status': 'modified',
            'additions': 3,
            'deletions': 1,
            'patch': null,
          },
        ];
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('바뀐 파일 2'), 100);

      expect(find.text('+13'), findsOneWidget);
      expect(find.text('-3'), findsOneWidget);
    });

    testWidgets('바뀐 파일이 없으면 안내만 보이고 줄 수 합계는 없다', (tester) async {
      final server = FakePullServer()..files = [];
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('바뀐 파일이 없어요.'), 100);

      expect(find.text('바뀐 파일 0'), findsOneWidget);
      expect(find.text('+0'), findsNothing);
    });

    testWidgets('설명이 없으면 흐린 안내 문구를 보인다', (tester) async {
      final server = FakePullServer()..detail = detailJson(12, body: null);
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      final placeholder = tester.widget<Text>(find.text('작성된 설명이 없어요.'));
      expect(placeholder.style?.color, AppColors.neutral300);
    });

    testWidgets('설명이 있으면 그대로 보인다', (tester) async {
      await pumpPulls(tester, FakePullServer());
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      final body = tester.widget<Text>(find.text('로그인 화면을 만든다.'));
      expect(body.style?.color, AppColors.neutral100);
      expect(find.text('작성된 설명이 없어요.'), findsNothing);
      expect(find.text('GitHub에서 열기'), findsOneWidget);
    });

    testWidgets('GitHub 주소가 없으면 GitHub 링크를 숨긴다', (tester) async {
      final server = FakePullServer()
        ..detail = (detailJson(12)..['htmlUrl'] = '');
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      expect(find.text('feat/login → develop'), findsOneWidget);
      expect(find.text('GitHub에서 열기'), findsNothing);
    });

    testWidgets('리뷰 결정이 있으면 배지로 보인다', (tester) async {
      final server = FakePullServer()
        ..detail = detailJson(12, reviewDecision: 'APPROVED');
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      expect(find.text('승인됨'), findsOneWidget);
      expect(find.text('변경 요청'), findsNothing);
    });

    testWidgets('동작 없이 뒤로 가면 목록을 그대로 두고 알리지 않는다', (tester) async {
      final server = FakePullServer();
      await pumpPulls(tester, server);

      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcon.back).last);
      await tester.pumpAndSettle();

      expect(find.text('PR #12'), findsNothing);
      expect(find.text('로그인 화면'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      // 시스템 뒤로가기도 같다.
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      await navigator.maybePop();
      await tester.pumpAndSettle();

      expect(find.text('PR #12'), findsNothing);
      expect(find.text('로그인 화면'), findsOneWidget);
      expect(server.calls.where((c) => c.startsWith('POST')), isEmpty);
    });

    testWidgets('머지 확인 창을 바깥을 눌러 닫으면 보내지 않는다', (tester) async {
      final server = FakePullServer();
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('머지'));
      await tester.pumpAndSettle();
      expect(find.text('이 PR을 머지할까요?'), findsOneWidget);
      expect(find.textContaining('feat/login 브랜치도 삭제돼요.'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('이 PR을 머지할까요?'), findsNothing);
      expect(server.calls.where((c) => c.startsWith('POST')), isEmpty);
    });

    testWidgets('patch 가 있는 파일만 눌러서 펼친다', (tester) async {
      await pumpPulls(tester, FakePullServer());
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      expect(find.text('바뀐 파일 2'), findsOneWidget);
      expect(find.text('login_view.dart'), findsOneWidget);
      expect(find.text('lib/feature/auth'), findsOneWidget);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      expect(find.text('+new'), findsNothing);

      await tester.scrollUntilVisible(find.text('login_view.dart'), 100);
      await tester.tap(find.text('login_view.dart'));
      await tester.pumpAndSettle();

      expect(find.text('+new'), findsOneWidget);
    });

    testWidgets('머지를 확인하면 목록으로 돌아가 PR 을 빼고 알린다', (tester) async {
      final server = FakePullServer();
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('머지'));
      await tester.pumpAndSettle();
      expect(find.text('이 PR을 머지할까요?'), findsOneWidget);
      await tester.tap(find.widgetWithText(CoworkButton, '머지').last);
      await tester.pumpAndSettle();

      expect(server.calls, contains('POST $_repo/12/merge'));
      expect(find.text('PR을 머지했어요.'), findsOneWidget);
      expect(find.text('로그인 화면'), findsNothing);
      expect(find.text('재연결 수정'), findsOneWidget);
    });

    testWidgets('닫기를 확인하면 목록으로 돌아가 PR 을 빼고 알린다', (tester) async {
      final server = FakePullServer();
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CoworkButton, '닫기').last);
      await tester.pumpAndSettle();

      expect(server.calls, contains('POST $_repo/12/close'));
      expect(find.text('PR을 닫았어요.'), findsOneWidget);
      expect(find.text('로그인 화면'), findsNothing);
    });

    testWidgets('머지 답을 기다리는 동안에는 뒤로 가지 않는다', (tester) async {
      final server = FakePullServer()..hold = Completer<void>();
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('머지'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CoworkButton, '머지').last);
      await tester.pumpAndSettle();

      expect(find.text('처리 중…'), findsOneWidget);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.text('PR #12'), findsOneWidget);
      await tester.tap(find.byIcon(AppIcon.back).last);
      await tester.pumpAndSettle();
      expect(find.text('PR #12'), findsOneWidget);

      server.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.text('PR을 머지했어요.'), findsOneWidget);
    });

    testWidgets('상세를 못 읽으면 다시 시도로 상세와 파일을 다시 읽는다', (tester) async {
      final server = FakePullServer()
        ..failing['GET $_repo/12'] = (503, '동기화 중입니다.');
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();
      expect(find.text('(503) 동기화 중입니다.'), findsOneWidget);

      server.failing.clear();
      server.calls.clear();
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(server.calls, ['GET $_repo/12', 'GET $_repo/12/files']);
      expect(find.text('feat/login → develop'), findsOneWidget);
    });

    testWidgets('초안 PR 은 머지 버튼을 막고 이유를 보인다', (tester) async {
      await pumpPulls(tester, FakePullServer());
      await tester.tap(find.text('초안 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('작업 중'));
      await tester.pumpAndSettle();

      expect(find.text('초안 PR은 머지할 수 없어요.'), findsOneWidget);
      await tester.tap(find.text('머지'));
      await tester.pumpAndSettle();
      expect(find.text('이 PR을 머지할까요?'), findsNothing);
    });

    testWidgets('닫기를 취소하면 보내지 않는다', (tester) async {
      final server = FakePullServer();
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('닫기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(server.calls.where((c) => c.startsWith('POST')), isEmpty);
      expect(find.text('PR #12'), findsOneWidget);
    });

    testWidgets('충돌이 있는 PR 은 머지 버튼을 막고 이유를 보인다', (tester) async {
      final server = FakePullServer()
        ..detail = detailJson(12, mergeable: false);
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      expect(find.text('충돌이 있어 머지할 수 없어요.'), findsOneWidget);
      await tester.tap(find.text('머지'));
      await tester.pumpAndSettle();
      expect(find.text('이 PR을 머지할까요?'), findsNothing);
    });

    testWidgets('닫힌 PR 에는 동작 버튼이 없다', (tester) async {
      final server = FakePullServer()
        ..detail = detailJson(12, state: 'closed', mergeable: null);
      await pumpPulls(tester, server);
      await tester.tap(find.text('로그인 화면'));
      await tester.pumpAndSettle();

      expect(find.text('종료됨'), findsOneWidget);
      expect(find.text('머지'), findsNothing);
    });

    testWidgets('이슈 화면의 PR 버튼으로 같은 저장소의 PR 목록을 연다', (tester) async {
      Object? opened;
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: issueRepositoryOf(FakeIssueServer()),
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const IssuesView()),
                GoRoute(
                  path: '/pulls',
                  builder: (_, state) {
                    opened = state.extra;
                    return const Text('PR 목록');
                  },
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('PR'));
      await tester.pumpAndSettle();

      expect(find.text('PR 목록'), findsOneWidget);
      expect(opened, _target);
    });

    testWidgets('연결된 저장소가 없으면 이슈 화면에 PR 버튼이 없다', (tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: issueRepositoryOf(FakeIssueServer()..repos = {}),
          child: MaterialApp(theme: AppTheme.dark(), home: const IssuesView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('연결된 저장소가 없어요'), findsOneWidget);
      expect(find.text('PR'), findsNothing);
    });
  });
}
