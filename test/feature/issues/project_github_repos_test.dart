import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/issues/data/model/responses/project_response.dart';
import 'package:cowork_app/feature/issues/data/repositories/github_repo_repository.dart';
import 'package:cowork_app/feature/issues/presentation/blocs/project_github_repos/project_github_repos_bloc.dart';
import 'package:cowork_app/feature/issues/presentation/views/github_projects_view.dart';
import 'package:cowork_app/feature/issues/presentation/views/project_github_repos_view.dart';
import 'package:cowork_app/feature/team/data/repositories/team_github_repository.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'github_repo_test_server.dart';

const _project = ProjectResponse(id: 1, teamId: 1, name: '개발');

ProjectGithubReposData _data(ProjectGithubReposBloc bloc) =>
    (bloc.state as AsyncSuccess<ProjectGithubReposData>).data;

Future<ProjectGithubReposBloc> _loaded(FakeGithubRepoServer server) async {
  final bloc = ProjectGithubReposBloc(
    project: _project,
    repos: githubRepoRepositoryOf(server),
    channels: channelRepositoryOfGithubServer(server),
  )..add(const ProjectGithubReposEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading);
  return bloc;
}

/// [event] 를 넣고 Bloc 이 알린 결과 문구를 기다린다.
Future<String> _nextNotice(
  ProjectGithubReposBloc bloc,
  ProjectGithubReposEvent event,
) async {
  final notice = bloc.notices.first;
  bloc.add(event);
  return notice;
}

void main() {
  group('저장소 연결 Bloc', () {
    test('연결된 저장소와 이 프로젝트 채널을 웹훅 채널 먼저 읽는다', () async {
      final bloc = await _loaded(FakeGithubRepoServer());
      addTearDown(bloc.close);

      expect(_data(bloc).repos.single.id, 7);
      expect(_data(bloc).channels.map((c) => c.name), ['github', '일반']);
    });

    test('알림을 메시지로 보여 줄 수 없는 채널은 후보에서 뺀다', () async {
      final server = FakeGithubRepoServer();
      server.channels = [
        for (final (index, type) in [
          'MEETING_NOTE',
          'FILE_SHARE',
          'ACCOUNT_SHARE',
        ].indexed)
          {'id': 20 + index, 'name': type, 'viewType': type, 'projectId': 1},
        ...server.channels,
      ];
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      expect(_data(bloc).channels.map((c) => c.name), ['github', '일반']);
    });

    test('채널을 읽지 못하면 실패 상태가 된다', () async {
      final bloc = await _loaded(
        FakeGithubRepoServer()..failing.add('GET /channel/teams/1/channels'),
      );
      addTearDown(bloc.close);

      expect(bloc.state, isA<AsyncFailure<ProjectGithubReposData>>());
    });

    test('저장소를 연결하면 목록 끝에 붙이고 알린다', () async {
      final bloc = await _loaded(FakeGithubRepoServer());
      addTearDown(bloc.close);

      final notice = await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.connected(
          'https://github.com/org/frontend',
        ),
      );

      expect(notice, '저장소를 연결했어요.');
      expect(_data(bloc).repos.map((r) => r.id), [7, 8]);
      expect(_data(bloc).busy, isFalse);
    });

    test('연결이 거절되면(409) 목록은 그대로 두고 서버 사유를 알린다', () async {
      final server = FakeGithubRepoServer()
        ..failing.add('POST /project/projects/1/github-repos')
        ..statusCode = 409
        ..failMessage = '이미 팀 내 다른 프로젝트에 연결된 저장소입니다.';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      final notice = await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.connected(
          'https://github.com/org/frontend',
        ),
      );

      expect(notice, '(409) 이미 팀 내 다른 프로젝트에 연결된 저장소입니다.');
      expect(_data(bloc).repos.map((r) => r.id), [7]);
      expect(_data(bloc).busy, isFalse);
    });

    test('보내는 중에 또 보낸 요청은 버린다', () async {
      final server = FakeGithubRepoServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc
        ..add(const ProjectGithubReposEvent.connected('https://github.com/a/b'))
        ..add(const ProjectGithubReposEvent.disconnected(7));
      await bloc.notices.first;
      await pumpEventQueue();

      expect(server.calls.where((c) => !c.startsWith('GET')), [
        'POST /project/projects/1/github-repos',
      ]);
    });

    test('해제가 거절되면 목록은 그대로 두고 서버 사유를 알린다', () async {
      final server = FakeGithubRepoServer()
        ..failing.add('DELETE /project/projects/1/github-repos/7')
        ..statusCode = 403
        ..failMessage = '팀 관리 권한이 없습니다.';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      final notice = await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.disconnected(7),
      );

      expect(notice, '(403) 팀 관리 권한이 없습니다.');
      expect(_data(bloc).repos.map((r) => r.id), [7]);
      expect(_data(bloc).busy, isFalse);
    });

    test('연결을 해제하면 목록에서 뺀다', () async {
      final bloc = await _loaded(FakeGithubRepoServer());
      addTearDown(bloc.close);

      final notice = await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.disconnected(7),
      );

      expect(notice, '저장소 연결을 해제했어요.');
      expect(_data(bloc).repos, isEmpty);
    });

    test('알림 채널을 바꾸고 끈다', () async {
      final bloc = await _loaded(FakeGithubRepoServer());
      addTearDown(bloc.close);

      await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.webhookChannelChanged(7, 10),
      );
      expect(_data(bloc).repos.single.githubWebhookChannelId, 10);

      final notice = await _nextNotice(
        bloc,
        const ProjectGithubReposEvent.webhookChannelChanged(7, null),
      );
      expect(notice, 'GitHub 알림을 껐어요.');
      expect(_data(bloc).repos.single.githubWebhookChannelId, isNull);
    });
  });

  test('저장소 주소에서 owner/repo 를 꺼낸다', () {
    expect(fullNameOf('https://github.com/org/backend'), 'org/backend');
    expect(fullNameOf('https://github.com/org/backend.git/'), 'org/backend');
    expect(fullNameOf('not a url'), 'not a url');
  });

  group('저장소 연결 화면', () {
    Future<List<Uri>> pumpView(
      WidgetTester tester,
      FakeGithubRepoServer server, {
      Future<bool> Function(Uri url)? openUrl,
    }) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<GithubRepoRepository>.value(
              value: githubRepoRepositoryOf(server),
            ),
            RepositoryProvider<ChannelRepository>.value(
              value: channelRepositoryOfGithubServer(server),
            ),
            RepositoryProvider<TeamGithubRepository>.value(
              value: teamGithubRepositoryOf(server),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: ProjectGithubReposView(
              project: _project,
              openUrl: (url) async {
                opened.add(url);
                return openUrl == null ? true : openUrl(url);
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('연결된 저장소와 알림 채널 이름을 보인다', (tester) async {
      await pumpView(tester, FakeGithubRepoServer());

      expect(find.text('org/backend'), findsOneWidget);
      expect(find.text('# github'), findsOneWidget);
    });

    testWidgets('시트에서 고른 저장소를 연결한다. 이미 연결된 것은 잠근다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();

      expect(find.text('연결됨'), findsOneWidget);
      expect(find.text('비공개'), findsOneWidget);
      await tester.tap(find.text('org/backend').last);
      await tester.pumpAndSettle();
      expect(
        server.calls,
        isNot(contains('POST /project/projects/1/github-repos')),
      );

      await tester.tap(find.text('org/frontend'));
      await tester.pumpAndSettle();

      expect(server.bodies['POST /project/projects/1/github-repos'], {
        'githubRepoUrl': 'https://github.com/org/frontend',
      });
      expect(find.text('org/frontend'), findsOneWidget);
      expect(find.text('저장소를 연결했어요.'), findsOneWidget);
    });

    testWidgets('App 이 없으면 설치 페이지를 열고, 앱으로 돌아오면 목록을 다시 읽는다', (tester) async {
      final server = FakeGithubRepoServer()..installed = null;
      final opened = await pumpView(tester, server);

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();
      expect(find.text('팀에 GitHub App 이 설치되어 있지 않아요'), findsOneWidget);

      await tester.tap(find.text('GitHub App 설치'));
      await tester.pumpAndSettle();
      expect(opened, [Uri.parse(FakeGithubRepoServer.installUrl)]);
      expect(find.textContaining('브라우저를 열지 못했어요.'), findsNothing);

      // 브라우저에서 설치를 마치고 돌아온다.
      server.installed = [installedJson('org/frontend')];
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(
        server.calls.where((c) => c == 'GET /project/projects/1/github/repos'),
        hasLength(2),
      );
      expect(find.text('org/frontend'), findsOneWidget);
    });

    testWidgets('설치 페이지를 여는 동안 버튼을 잠그고, 끝나면 다시 누를 수 있다', (tester) async {
      final browser = Completer<bool>();
      final opened = await pumpView(
        tester,
        FakeGithubRepoServer()..installed = null,
        openUrl: (_) => browser.future,
      );

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GitHub App 설치'));
      await tester.pumpAndSettle();

      expect(find.text('설치 페이지를 여는 중…'), findsOneWidget);
      await tester.tap(find.text('설치 페이지를 여는 중…'));
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));

      browser.complete(true);
      await tester.pumpAndSettle();

      expect(find.text('설치 페이지를 여는 중…'), findsNothing);
      await tester.tap(find.text('GitHub App 설치'));
      await tester.pumpAndSettle();
      expect(opened, hasLength(2));
    });

    testWidgets('브라우저를 열 수 없으면 연결 시트에서 알린다', (tester) async {
      await pumpView(
        tester,
        FakeGithubRepoServer()..installed = null,
        openUrl: (_) async => false,
      );

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GitHub App 설치'));
      await tester.pumpAndSettle();

      expect(find.textContaining('브라우저를 열지 못했어요.'), findsOneWidget);
    });

    testWidgets('목록을 이미 읽었으면 앱으로 돌아와도 다시 읽지 않는다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(
        server.calls.where((c) => c == 'GET /project/projects/1/github/repos'),
        hasLength(1),
      );
    });

    testWidgets('작은 화면에서 키보드가 올라와도 연결 시트가 넘치지 않는다', (tester) async {
      tester.view
        ..physicalSize = const Size(640, 360)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpView(tester, FakeGithubRepoServer()..installed = null);

      await tester.tap(find.text('저장소 연결'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('팀에 GitHub App 이 설치되어 있지 않아요'), findsOneWidget);
    });

    testWidgets('알림 채널을 고른다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);

      await tester.tap(find.text('org/backend'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('알림 채널'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('# 일반'));
      await tester.pumpAndSettle();

      expect(
        server.bodies['PUT /project/projects/1/github-repos/7/webhook-channel'],
        {'channelId': 10},
      );
      expect(find.text('# 일반'), findsOneWidget);
    });

    Future<void> openChannelSheet(WidgetTester tester) async {
      await tester.tap(find.text('org/backend'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('알림 채널'));
      await tester.pumpAndSettle();
    }

    Finder checkOf(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
      matching: find.byIcon(Icons.check),
    );

    testWidgets('지금 알림 채널에 체크를 보이고, 같은 채널을 다시 고르면 요청하지 않는다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);
      await openChannelSheet(tester);

      expect(checkOf('# github · 웹훅'), findsOneWidget);
      expect(checkOf('# 일반'), findsNothing);

      await tester.tap(find.text('# github · 웹훅'));
      await tester.pumpAndSettle();

      expect(server.calls.where((c) => c.startsWith('PUT')), isEmpty);
    });

    testWidgets('알림 끄기를 고르면 알림을 끈다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);
      await openChannelSheet(tester);

      await tester.tap(find.text('알림 끄기'));
      await tester.pumpAndSettle();

      expect(
        server.calls,
        contains('DELETE /project/projects/1/github-repos/7/webhook-channel'),
      );
      expect(find.text('알림 꺼짐'), findsOneWidget);
    });

    testWidgets('알림이 꺼져 있으면 알림 끄기를 보이지 않는다', (tester) async {
      final server = FakeGithubRepoServer()
        ..linked = [
          {
            'id': 7,
            'githubRepoUrl': 'https://github.com/org/backend',
            'githubWebhookChannelId': null,
          },
        ];
      await pumpView(tester, server);
      await openChannelSheet(tester);

      expect(find.text('# 일반'), findsOneWidget);
      expect(find.text('알림 끄기'), findsNothing);
    });

    testWidgets('프로젝트에 채널이 없으면 알림 채널 시트에서 안내한다', (tester) async {
      final server = FakeGithubRepoServer()
        ..channels = [
          {'id': 12, 'name': '잡담', 'viewType': 'TEXT'},
        ];
      await pumpView(tester, server);
      await openChannelSheet(tester);

      expect(find.text('알림을 받을 수 있는 채널이 없어요.'), findsOneWidget);
    });

    testWidgets('해제 확인을 취소하면 해제하지 않는다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);

      await tester.tap(find.text('org/backend'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('연결 해제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(server.calls.where((c) => c.startsWith('DELETE')), isEmpty);
      expect(find.text('org/backend'), findsOneWidget);
    });

    testWidgets('확인을 받고 연결을 해제한다', (tester) async {
      final server = FakeGithubRepoServer();
      await pumpView(tester, server);

      await tester.tap(find.text('org/backend'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('연결 해제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('해제'));
      await tester.pumpAndSettle();

      expect(
        server.calls,
        contains('DELETE /project/projects/1/github-repos/7'),
      );
      expect(find.text('연결된 저장소가 없어요'), findsOneWidget);
    });
  });

  testWidgets('저장소 관리에서 프로젝트를 고르면 그 프로젝트 화면으로 간다', (tester) async {
    final server = FakeGithubRepoServer();
    ProjectResponse? picked;
    final router = GoRouter(
      initialLocation: '/issues/repos',
      routes: [
        GoRoute(
          path: '/issues/repos',
          builder: (context, state) => const GithubProjectsView(),
        ),
        GoRoute(
          path: '/issues/repos/project',
          builder: (context, state) {
            picked = state.extra as ProjectResponse?;
            return const SizedBox.shrink();
          },
        ),
      ],
    );
    await tester.pumpWidget(
      RepositoryProvider<GithubRepoRepository>.value(
        value: githubRepoRepositoryOf(server),
        child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('개발'));
    await tester.pumpAndSettle();

    expect(picked, _project);
  });
}
