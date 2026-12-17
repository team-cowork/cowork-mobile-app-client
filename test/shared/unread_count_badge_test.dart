import 'package:cowork_app/shared/widgets/unread_count_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBadge(
    WidgetTester tester,
    int count, {
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Center(child: UnreadCountBadge(count: count)),
        ),
      ),
    ),
  );

  BoxDecoration decorationOf(WidgetTester tester) =>
      tester
              .widget<Container>(
                find.descendant(
                  of: find.byType(UnreadCountBadge),
                  matching: find.byType(Container),
                ),
              )
              .decoration!
          as BoxDecoration;

  void expectTextInsideBadge(WidgetTester tester, String label) {
    final badge = tester.getRect(find.byType(UnreadCountBadge));
    final text = tester.getRect(find.text(label));
    expect(badge.left <= text.left && text.right <= badge.right, isTrue);
    expect(badge.top <= text.top && text.bottom <= badge.bottom, isTrue);
    // 알약 모양: 가로가 세로보다 짧아지지 않는다.
    expect(badge.width, greaterThanOrEqualTo(badge.height));
  }

  testWidgets('한 자리는 글자가 배지 안에 있다', (tester) async {
    await pumpBadge(tester, 3);

    expect(find.text('3'), findsOneWidget);
    expectTextInsideBadge(tester, '3');
  });

  testWidgets('두 자리는 한 자리보다 가로로 늘어나고 글자가 배지 안에 있다', (tester) async {
    await pumpBadge(tester, 3);
    final oneDigit = tester.getSize(find.byType(UnreadCountBadge));

    await pumpBadge(tester, 42);
    final twoDigits = tester.getSize(find.byType(UnreadCountBadge));

    expect(find.text('42'), findsOneWidget);
    expectTextInsideBadge(tester, '42');
    expect(twoDigits.height, oneDigit.height);
    expect(twoDigits.width, greaterThan(oneDigit.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('99 를 넘으면 99+ 로 줄인다', (tester) async {
    await pumpBadge(tester, 100);

    expect(find.text('99+'), findsOneWidget);
    expect(find.text('100'), findsNothing);
    expectTextInsideBadge(tester, '99+');
    expect(tester.takeException(), isNull);
  });

  testWidgets('99 는 그대로 쓴다', (tester) async {
    await pumpBadge(tester, 99);

    expect(find.text('99'), findsOneWidget);
  });

  testWidgets('원이 아니라 모서리를 둥글린 사각형(알약)으로 그린다', (tester) async {
    await pumpBadge(tester, 42);

    final decoration = decorationOf(tester);
    // 원으로 그리면 짧은 변이 지름이라 두 자리부터 글자가 원 밖으로 나간다.
    // 레이아웃 크기는 같아서 크기 검사로는 못 잡으니 모양을 직접 본다.
    expect(decoration.shape, BoxShape.rectangle);
    expect(decoration.borderRadius, isNotNull);
  });

  testWidgets('글자 크기를 키우면 배지도 세로로 늘어나 글자를 자르지 않는다', (tester) async {
    await pumpBadge(tester, 100, textScale: 2);

    final badge = tester.getSize(find.byType(UnreadCountBadge));
    // 글자가 잘리면 Text 의 크기도 같이 줄어드니, 글자가 원래 필요한 높이와 비교한다.
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byType(UnreadCountBadge),
        matching: find.byType(RichText),
      ),
    );
    final needed = paragraph.getMaxIntrinsicHeight(double.infinity);
    expect(badge.height, greaterThanOrEqualTo(needed));
    expectTextInsideBadge(tester, '99+');
    expect(tester.takeException(), isNull);
  });
}
