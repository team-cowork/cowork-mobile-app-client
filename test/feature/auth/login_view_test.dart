import 'package:cowork_app/feature/auth/presentation/views/login_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LoginView renders title, subtitle and login button', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: LoginView(onDataGsmLogin: () => tapped = true),
      ),
    );

    expect(find.text('Cowork'), findsOneWidget);
    expect(find.text('팀 협업을 위한 올인원 워크스페이스'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('DataGSM으로 로그인'));
    expect(tapped, isTrue);
  });

  group('개발 계정 폼', () {
    Future<void> pumpLogin(
      WidgetTester tester, {
      bool showDevSignIn = true,
      void Function(String id, String password)? onDevSignIn,
    }) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: LoginView(showDevSignIn: showDevSignIn, onDevSignIn: onDevSignIn),
      ),
    );

    final submit = find.widgetWithText(CoworkButton, '개발 계정으로 로그인');

    testWidgets('기본으로는 보이지 않는다', (tester) async {
      await pumpLogin(tester, showDevSignIn: false);

      expect(find.byType(TextField), findsNothing);
      expect(find.text('또는'), findsNothing);
      expect(find.bySemanticsLabel('DataGSM으로 로그인'), findsOneWidget);
    });

    testWidgets('폼은 DataGSM 버튼 위에 있고 둘 사이에 "또는" 구분선이 있다', (tester) async {
      await pumpLogin(tester, onDevSignIn: (_, _) {});

      final formBottom = tester.getRect(submit).bottom;
      final dividerY = tester.getCenter(find.text('또는')).dy;
      final dataGsmTop = tester
          .getRect(find.bySemanticsLabel('DataGSM으로 로그인'))
          .top;
      expect(formBottom, lessThan(dividerY));
      expect(dividerY, lessThan(dataGsmTop));
    });

    testWidgets('id·password 를 모두 넣어야 로그인할 수 있고, id 는 앞뒤 공백을 뺀다', (
      tester,
    ) async {
      final submitted = <(String, String)>[];
      await pumpLogin(
        tester,
        onDevSignIn: (id, password) => submitted.add((id, password)),
      );

      await tester.enterText(find.byType(TextField).first, ' dev-1 ');
      await tester.tap(submit);
      expect(submitted, isEmpty);

      await tester.enterText(find.byType(TextField).last, 'pw');
      await tester.pump();
      await tester.tap(submit);
      expect(submitted, [('dev-1', 'pw')]);
    });

    testWidgets('비밀번호 입력에서 완료를 누르면 로그인한다', (tester) async {
      final submitted = <(String, String)>[];
      await pumpLogin(
        tester,
        onDevSignIn: (id, password) => submitted.add((id, password)),
      );

      await tester.enterText(find.byType(TextField).first, 'dev-2');
      await tester.enterText(find.byType(TextField).last, 'pw');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(submitted, [('dev-2', 'pw')]);
    });

    testWidgets('로그인 진행 중(콜백 없음)에는 입력과 버튼을 막는다', (tester) async {
      await pumpLogin(tester);

      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields.every((field) => field.enabled == false), isTrue);
      expect(tester.widget<CoworkButton>(submit).enabled, isFalse);
    });
  });

  testWidgets('로그인 버튼의 아이콘+문구는 버튼 안에서 가운데 정렬된다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: const LoginView()),
    );

    final button = tester.getRect(find.byType(InkWell));
    final content = tester
        .getRect(find.text('DataGSM으로 로그인'))
        .expandToInclude(
          tester.getRect(
            // 화면 위쪽 Cowork 로고와 구분해 버튼 안 DataGSM 아이콘만 잡는다.
            find.descendant(
              of: find.byType(InkWell),
              matching: find.byType(Image),
            ),
          ),
        );

    expect(content.center.dx, moreOrLessEquals(button.center.dx, epsilon: 1));
  });
}
