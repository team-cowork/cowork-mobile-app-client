import 'package:cowork_app/feature/chat/domain/chat_embed.dart';
import 'package:cowork_app/feature/chat/domain/chat_message.dart';
import 'package:cowork_app/feature/chat/presentation/utils/embed_link_opener.dart';
import 'package:cowork_app/feature/chat/presentation/widgets/chat_message_row.dart';
import 'package:cowork_app/feature/chat/presentation/widgets/message_embed_card.dart';
import 'package:cowork_app/shared/domain/enums/chat_avatar_color.dart';
import 'package:cowork_app/shared/utils/chat_author.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpRow(
    WidgetTester tester,
    List<ChatEmbed> embeds, {
    ValueChanged<ChatEmbed>? onEmbedTap,
    VoidCallback? onTap,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: ChatMessageRow(
          message: ChatMessage(
            id: 'm1',
            author: chatAuthorOf(2, '도윤'),
            avatarColor: ChatAvatarColor.values.first,
            timestamp: '오늘 09:00',
            text: 'https://example.com/a',
            embeds: embeds,
          ),
          onTap: onTap,
          onEmbedTap: onEmbedTap,
        ),
      ),
    ),
  );

  const full = ChatEmbed(
    url: 'https://example.com/a',
    siteName: '예시',
    title: '제목',
    description: '설명',
    color: 0xFF0000,
  );

  testWidgets('사이트 이름·제목·설명을 메시지 아래에 보인다', (tester) async {
    await pumpRow(tester, [full]);

    expect(find.byType(MessageEmbedCard), findsOneWidget);
    expect(find.text('예시'), findsOneWidget);
    expect(find.text('제목'), findsOneWidget);
    expect(find.text('설명'), findsOneWidget);
  });

  testWidgets('제목이 없으면 주소를 제목 자리에 보인다', (tester) async {
    await pumpRow(tester, [const ChatEmbed(url: 'https://example.com/b')]);

    expect(find.text('https://example.com/b'), findsOneWidget);
  });

  testWidgets('미리보기가 없으면 카드를 그리지 않는다', (tester) async {
    await pumpRow(tester, const []);

    expect(find.byType(MessageEmbedCard), findsNothing);
  });

  testWidgets('카드를 누르면 그 미리보기를 넘기고 줄 누르기는 부르지 않는다', (tester) async {
    final tapped = <ChatEmbed>[];
    var rowTaps = 0;
    await pumpRow(
      tester,
      [full, const ChatEmbed(url: 'https://example.com/b', title: '둘째')],
      onEmbedTap: tapped.add,
      onTap: () => rowTaps++,
    );

    await tester.tap(find.text('둘째'));

    expect(tapped.single.url, 'https://example.com/b');
    expect(rowTaps, 0);
  });

  testWidgets('대표 이미지는 누르기 전에는 요청하지 않는다', (tester) async {
    await pumpRow(tester, [
      const ChatEmbed(
        url: 'https://example.com/a',
        title: '제목',
        imageUrl: 'https://example.com/a.png',
      ),
    ]);

    // Image 위젯이 없으면 주소로 나가는 요청도 없다.
    expect(find.byType(Image), findsNothing);
    expect(find.text('이미지 보기'), findsOneWidget);
  });

  testWidgets('대표 이미지를 받지 못하면 자리를 남기지 않는다', (tester) async {
    const plain = ChatEmbed(url: 'https://example.com/a', title: '제목');
    await pumpRow(tester, [plain]);
    final height = tester.getSize(find.byType(MessageEmbedCard)).height;

    await pumpRow(tester, [
      const ChatEmbed(
        url: 'https://example.com/a',
        title: '제목',
        imageUrl: 'https://example.com/failed.png',
      ),
    ]);
    await tester.tap(find.text('이미지 보기'));
    await tester.pump();
    // 테스트의 HTTP 는 늘 400 이라 이미지를 받지 못한다.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(MessageEmbedCard)).height, height);
  });

  testWidgets('이미지 보기를 누른 뒤 줄이 새로 만들어져도 버튼으로 돌아가지 않는다', (tester) async {
    const embed = ChatEmbed(
      url: 'https://example.com/a',
      title: '제목',
      imageUrl: 'https://example.com/kept.png',
    );
    await pumpRow(tester, [embed]);
    await tester.tap(find.text('이미지 보기'));
    await tester.pump();

    // 새 메시지가 오거나 스크롤로 화면 밖에 나갔다 온 것처럼 줄을 없앴다 다시 만든다.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpRow(tester, [embed]);

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('이미지 보기'), findsNothing);
  });

  group('링크 열기는', () {
    const embed = ChatEmbed(url: 'https://example.com/a');

    test('열리면 알릴 것이 없다', () async {
      final opened = <Uri>[];
      final failure = await openEmbedLink(embed, (url) async {
        opened.add(url);
        return true;
      });

      expect(failure, isNull);
      expect(opened, [Uri.parse('https://example.com/a')]);
    });

    test('열 앱이 없으면 그렇게 알린다', () async {
      expect(
        await openEmbedLink(embed, (_) async => false),
        '링크를 열 수 있는 앱이 없어요.',
      );
    });

    test('여는 중 오류가 나면 열지 못했다고 알린다', () async {
      expect(
        await openEmbedLink(embed, (_) => Future.error(StateError('실패'))),
        '링크를 열지 못했어요.',
      );
    });
  });
}
