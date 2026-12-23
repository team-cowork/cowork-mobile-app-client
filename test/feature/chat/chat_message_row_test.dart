import 'package:cowork_app/feature/chat/domain/chat_message.dart';
import 'package:cowork_app/feature/chat/presentation/widgets/chat_message_row.dart';
import 'package:cowork_app/shared/domain/enums/chat_avatar_color.dart';
import 'package:cowork_app/shared/utils/chat_author.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final message = ChatMessage(
    id: 'm1',
    author: chatAuthorOf(2, '서연'),
    avatarColor: ChatAvatarColor.blue,
    timestamp: '오늘 09:00',
    text: '안녕하세요',
    personId: 2,
  );

  Future<void> pumpRow(
    WidgetTester tester, {
    VoidCallback? onTap,
    VoidCallback? onAuthorTap,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: ChatMessageRow(
          message: message,
          onTap: onTap,
          onAuthorTap: onAuthorTap,
        ),
      ),
    ),
  );

  testWidgets('아바타를 누르면 메시지 대신 작성자 프로필을 연다', (tester) async {
    var rowTaps = 0;
    var authorTaps = 0;
    await pumpRow(
      tester,
      onTap: () => rowTaps++,
      onAuthorTap: () => authorTaps++,
    );

    await tester.tap(find.byType(CoworkAvatar));
    await tester.tap(find.text('안녕하세요'));

    expect(authorTaps, 1);
    expect(rowTaps, 1);
    expect(find.bySemanticsLabel('서연 프로필'), findsOneWidget);
  });

  testWidgets('작성자 콜백이 없으면 아바타도 메시지 줄로 눌린다', (tester) async {
    var rowTaps = 0;
    await pumpRow(tester, onTap: () => rowTaps++);

    await tester.tap(find.byType(CoworkAvatar));

    expect(rowTaps, 1);
    expect(find.bySemanticsLabel('서연 프로필'), findsNothing);
  });
}
