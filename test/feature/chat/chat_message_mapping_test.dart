import 'package:cowork_app/feature/chat/data/model/chat_message_mapping.dart';
import 'package:cowork_app/feature/chat/data/model/responses/embed_response.dart';
import 'package:cowork_app/feature/chat/data/model/responses/message_response.dart';
import 'package:cowork_app/feature/chat/data/model/responses/webhook_author_response.dart';
import 'package:cowork_app/feature/chat/domain/chat_embed.dart';
import 'package:cowork_app/shared/utils/chat_author.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 10, 23, 18);

  test('오늘·어제·올해·그 이전을 다르게 적는다', () {
    expect(chatTimestampOf(DateTime(2026, 10, 23, 9, 5), now: now), '오늘 09:05');
    expect(
      chatTimestampOf(DateTime(2026, 10, 22, 23, 59), now: now),
      '어제 23:59',
    );
    expect(chatTimestampOf(DateTime(2026, 3, 2, 18), now: now), '3월 2일 18:00');
    expect(
      chatTimestampOf(DateTime(2025, 3, 2, 18), now: now),
      '2025년 3월 2일 18:00',
    );
  });

  group('링크 미리보기는', () {
    test('웹 주소가 아니면 카드를 만들지 않는다', () {
      for (final url in ['javascript:alert(1)', 'ftp://example.com', '주소']) {
        expect(chatEmbedOf(EmbedResponse(url: url)), isNull, reason: url);
      }
    });

    test('빈 글·웹이 아닌 이미지 주소·잘못된 색은 그 값만 뺀다', () {
      final embed = chatEmbedOf(
        const EmbedResponse(
          url: 'https://example.com/a',
          siteName: ' ',
          title: '제목',
          description: '',
          imageUrl: 'data:image/png;base64,AAAA',
          color: 'red',
        ),
      );

      expect(embed, const ChatEmbed(url: 'https://example.com/a', title: '제목'));
    });

    test('색은 #RRGGBB 를 숫자로 바꾼다', () {
      expect(
        chatEmbedOf(
          const EmbedResponse(url: 'https://example.com', color: '#1A2b3C'),
        )?.color,
        0x1A2B3C,
      );
    });

    test('미리보기가 없던 이전 응답도 빈 목록으로 읽는다', () {
      final message = MessageResponse.fromJson({
        '_id': 'm1',
        'channelId': 10,
        'content': 'https://example.com',
        'createdAt': '2026-10-23T05:00:00.000Z',
      });

      expect(message.embeds, isEmpty);
    });
  });

  group('프로필을 열 작성자 id', () {
    MessageResponse message({
      int? authorId = 7,
      String type = 'TEXT',
      WebhookAuthorResponse? webhook,
    }) => MessageResponse(
      id: 'm1',
      channelId: 1,
      authorId: authorId,
      type: type,
      webhook: webhook,
      createdAt: DateTime(2026, 10, 23, 9),
    );

    test('사람이 보낸 메시지는 작성자 id 를 담는다', () {
      final chat = chatMessageOf(message(), chatAuthorOf(7, '서연'), now: now);

      expect(chat.personId, 7);
    });

    test('웹훅·시스템 메시지는 id 가 없어 프로필을 열지 않는다', () {
      final webhook = message(
        authorId: null,
        webhook: const WebhookAuthorResponse(id: 3, name: 'GitHub'),
      );
      final system = message(type: 'SYSTEM');

      expect(
        chatMessageOf(
          webhook,
          webhookChatAuthor(3, 'GitHub'),
          now: now,
        ).personId,
        isNull,
      );
      expect(
        chatMessageOf(system, systemChatAuthor(7), now: now).personId,
        isNull,
      );
    });
  });
}
