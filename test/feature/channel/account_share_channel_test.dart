import 'package:cowork_app/feature/channel/data/repositories/shared_account_repository.dart';
import 'package:cowork_app/feature/channel/presentation/widgets/account_share_channel_body.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shared_account_test_server.dart';

void main() {
  late FakeSharedAccountServer server;
  late List<String> copied;
  late List<Uri> opened;

  Future<void> pumpBody(WidgetTester tester) async {
    await tester.pumpWidget(
      RepositoryProvider<SharedAccountRepository>.value(
        value: sharedAccountRepositoryOf(server),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: AccountShareChannelBody(
              channelId: 10,
              openUrl: (url) async {
                opened.add(url);
                return true;
              },
              copyText: (text) async => copied.add(text),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openGithub(WidgetTester tester) async {
    await tester.tap(find.text('team@cowork.dev'));
    await tester.pumpAndSettle();
  }

  /// [label] 이름표가 붙은 입력칸.
  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(CoworkTextField),
    ),
    matching: find.byType(TextField),
  );

  setUp(() {
    server = FakeSharedAccountServer();
    copied = [];
    opened = [];
  });

  testWidgets('채널의 공유 계정을 서비스 이름과 아이디로 보인다', (tester) async {
    await pumpBody(tester);

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('team@cowork.dev'), findsOneWidget);
    expect(find.text('사내 Jenkins'), findsOneWidget);
    expect(find.text('아이디 없음'), findsOneWidget);
    expect(find.text('공유 계정 2개'), findsOneWidget);
  });

  testWidgets('앱이 모르는 서비스도 서버가 준 이름으로 보인다', (tester) async {
    server.accounts
      ..clear()
      ..add(accountJson(3, 'GITLAB', 'GitLab', identifier: 'ci'));
    await pumpBody(tester);

    expect(find.text('GitLab'), findsOneWidget);
    await tester.tap(find.text('ci'));
    await tester.pumpAndSettle();
    expect(find.text('계정 수정'), findsNothing);
    expect(find.text('GitLab'), findsWidgets);
  });

  testWidgets('계정이 없으면 빈 화면 안내를 보인다', (tester) async {
    server.accounts.clear();
    await pumpBody(tester);

    expect(find.text('등록된 계정이 없어요'), findsOneWidget);
  });

  testWidgets('목록을 못 읽으면 사유를 보이고 다시 시도할 수 있다', (tester) async {
    server.failing = 'GET /channel/channels/10/accounts';
    await pumpBody(tester);
    expect(find.text('계정을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('(500) 서버 오류'), findsOneWidget);

    server.failing = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('GitHub'), findsOneWidget);
  });

  testWidgets('상세는 가린 비밀번호를 보이고, 보기를 눌러야 원문을 보인다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    expect(find.text('••••w0rd!'), findsOneWidget);
    expect(find.text('P@ssw0rd!'), findsNothing);
    expect(
      server.calls,
      isNot(contains('POST /channel/channels/10/accounts/1/credential/copy')),
    );

    await tester.tap(find.bySemanticsLabel('비밀번호 보기'));
    await tester.pumpAndSettle();
    expect(find.text('P@ssw0rd!'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('비밀번호 가리기'));
    await tester.pumpAndSettle();
    expect(find.text('P@ssw0rd!'), findsNothing);
    expect(copied, isEmpty);
  });

  testWidgets('아이디와 비밀번호를 클립보드에 복사한다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.bySemanticsLabel('아이디 복사'));
    await tester.pumpAndSettle();
    expect(find.text('아이디를 복사했어요.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('비밀번호 복사'));
    await tester.pumpAndSettle();
    expect(find.text('비밀번호를 복사했어요.'), findsOneWidget);

    expect(copied, ['team@cowork.dev', 'P@ssw0rd!']);
  });

  testWidgets('로그인 페이지 열기는 서비스 로그인 주소를 연다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.text('로그인 페이지 열기'));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse('https://github.com/login')]);
  });

  testWidgets('계정을 등록하면 시트가 닫히고 목록을 다시 읽는다', (tester) async {
    await pumpBody(tester);

    await tester.tap(find.text('계정 등록'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('npm'));
    await tester.pump();
    await tester.enterText(field('아이디'), 'bot@cowork.dev');
    await tester.enterText(field('비밀번호'), 'tok');
    await tester.tap(find.text('등록'));
    await tester.pumpAndSettle();

    expect(server.bodies['POST /channel/channels/10/accounts'], {
      'provider': 'NPM',
      'accountIdentifier': 'bot@cowork.dev',
      'credential': 'tok',
    });
    expect(find.text('bot@cowork.dev'), findsOneWidget);
    expect(find.text('공유 계정 3개'), findsOneWidget);
  });

  testWidgets('직접 입력 서비스는 이름을 적어야 등록할 수 있다', (tester) async {
    await pumpBody(tester);

    await tester.tap(find.text('계정 등록'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('직접 입력'));
    await tester.pump();

    final submit = find.widgetWithText(CoworkButton, '등록');
    expect(tester.widget<CoworkButton>(submit).enabled, isFalse);

    await tester.enterText(field('서비스 이름'), 'Jira Cloud');
    await tester.pump();
    expect(tester.widget<CoworkButton>(submit).enabled, isTrue);
  });

  testWidgets('비밀번호를 적고 서비스를 바꿔도 보이는 값 그대로 보낸다', (tester) async {
    await pumpBody(tester);

    await tester.tap(find.text('계정 등록'));
    await tester.pumpAndSettle();
    await tester.enterText(field('비밀번호'), 'old-secret');
    await tester.tap(find.text('직접 입력'));
    await tester.pumpAndSettle();
    await tester.enterText(field('서비스 이름'), 'Jira');
    await tester.pump();

    final shown = tester.widget<TextField>(field('비밀번호')).controller!.text;
    final submit = find.widgetWithText(CoworkButton, '등록');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(shown, 'old-secret');
    expect(
      server.bodies['POST /channel/channels/10/accounts']!['credential'],
      shown,
    );
  });

  testWidgets('등록이 실패하면 시트에 사유를 보이고 입력값을 둔다', (tester) async {
    server
      ..failing = 'POST /channel/channels/10/accounts'
      ..failStatus = 409
      ..failMessage = '이미 채널에 등록된 공유 계정입니다.';
    await pumpBody(tester);

    await tester.tap(find.text('계정 등록'));
    await tester.pumpAndSettle();
    await tester.enterText(field('아이디'), 'team@cowork.dev');
    await tester.tap(find.text('등록'));
    await tester.pumpAndSettle();

    expect(find.text('계정을 등록하지 못했어요'), findsOneWidget);
    expect(find.text('(409) 이미 채널에 등록된 공유 계정입니다.'), findsOneWidget);
    expect(find.text('team@cowork.dev'), findsWidgets);
  });

  testWidgets('수정 시트는 기존 아이디를 채우고, 바꾼 값만 보낸다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    final save = find.widgetWithText(CoworkButton, '저장');
    expect(tester.widget<CoworkButton>(save).enabled, isFalse);

    await tester.enterText(field('아이디'), 'new@cowork.dev');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(server.bodies['PATCH /channel/channels/10/accounts/1'], {
      'accountIdentifier': 'new@cowork.dev',
    });
    expect(find.text('계정을 고쳤어요.'), findsOneWidget);
    expect(find.text('new@cowork.dev'), findsOneWidget);
  });

  testWidgets('수정 권한이 없으면 수정 시트에 서버 사유를 보인다', (tester) async {
    server
      ..failing = 'PATCH /channel/channels/10/accounts/1'
      ..failStatus = 403
      ..failMessage = '요청을 수행할 권한이 없습니다.';
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    await tester.enterText(field('비밀번호'), 'new');
    await tester.pump();
    await tester.tap(find.widgetWithText(CoworkButton, '저장'));
    await tester.pumpAndSettle();

    expect(find.text('계정을 고치지 못했어요'), findsOneWidget);
    expect(find.text('(403) 요청을 수행할 권한이 없습니다.'), findsOneWidget);
  });

  testWidgets('삭제를 확인하면 지우고 시트를 닫아 목록에서 뺀다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    expect(find.text('계정을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.widgetWithText(CoworkButton, '삭제').last);
    await tester.pumpAndSettle();

    expect(server.calls, contains('DELETE /channel/channels/10/accounts/1'));
    expect(find.text('team@cowork.dev'), findsNothing);
    expect(find.text('공유 계정 1개'), findsOneWidget);
  });

  testWidgets('삭제를 취소하면 지우지 않는다', (tester) async {
    await pumpBody(tester);
    await openGithub(tester);

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(
      server.calls,
      isNot(contains('DELETE /channel/channels/10/accounts/1')),
    );
    expect(find.text('••••w0rd!'), findsOneWidget);
  });
}
