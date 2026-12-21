import 'package:cowork_app/feature/team/data/repositories/team_github_repository.dart';
import 'package:cowork_app/feature/team/presentation/views/team_github_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../issues/github_repo_test_server.dart';

void main() {
  Future<List<Uri>> pumpView(
    WidgetTester tester,
    FakeGithubRepoServer server, {
    bool opens = true,
  }) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      RepositoryProvider<TeamGithubRepository>.value(
        value: teamGithubRepositoryOf(server),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: TeamGithubView(
            teamId: 1,
            openUrl: (url) async {
              opened.add(url);
              return opens;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return opened;
  }

  testWidgets('설치를 누르면 서버가 준 설치 페이지를 브라우저로 연다', (tester) async {
    final opened = await pumpView(tester, FakeGithubRepoServer());

    await tester.tap(find.text('GitHub App 설치'));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse(FakeGithubRepoServer.installUrl)]);
    expect(find.text('브라우저를 열지 못했어요.'), findsNothing);
  });

  testWidgets('권한이 없으면(403) 서버 사유를 알린다', (tester) async {
    final server = FakeGithubRepoServer()
      ..failing.add('GET /team/teams/1/github/install-url')
      ..statusCode = 403
      ..failMessage = '요청을 수행할 권한이 없습니다.';
    final opened = await pumpView(tester, server);

    await tester.tap(find.text('GitHub App 설치'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.text('(403) 요청을 수행할 권한이 없습니다.'), findsOneWidget);
  });

  testWidgets('브라우저를 열 수 없으면 알린다', (tester) async {
    await pumpView(tester, FakeGithubRepoServer(), opens: false);

    await tester.tap(find.text('GitHub App 설치'));
    await tester.pumpAndSettle();

    expect(find.text('브라우저를 열지 못했어요.'), findsOneWidget);
  });

  testWidgets('확인을 받고 연동을 해제한다', (tester) async {
    final server = FakeGithubRepoServer();
    await pumpView(tester, server);

    await tester.tap(find.text('연동 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('해제'));
    await tester.pumpAndSettle();

    expect(server.calls, ['DELETE /team/teams/1/github-installation']);
    expect(find.text('GitHub 연동을 해제했어요.'), findsOneWidget);
  });

  testWidgets('해제 확인을 취소하면 해제하지 않고 알리지도 않는다', (tester) async {
    final server = FakeGithubRepoServer();
    await pumpView(tester, server);

    await tester.tap(find.text('연동 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(server.calls, isEmpty);
    expect(find.text('GitHub 연동을 해제했어요.'), findsNothing);
  });
}
