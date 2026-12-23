import '../../../../shared/domain/profile_entity.dart';
import '../../../../shared/utils/chat_author.dart';
import '../../domain/chat_attachment.dart';
import '../../domain/chat_embed.dart';
import '../../domain/chat_message.dart';
import '../../domain/chat_reaction.dart';
import '../../domain/chat_upload.dart';
import 'responses/embed_response.dart';
import 'responses/message_response.dart';
import 'responses/reaction_response.dart';

/// [message] 의 작성자. 웹훅·시스템 메시지는 정해진 작성자로, 사람이 보낸 메시지는
/// 이름을 받아 둔 [authors] 에서 찾고 아직 모르면 [unknownChatAuthor] 로 보인다.
ProfileEntity messageAuthorOf(
  MessageResponse message,
  Map<int, ProfileEntity> authors,
) => switch (message) {
  MessageResponse(:final webhook?) => webhookChatAuthor(
    webhook.id,
    webhook.name,
    avatarUrl: webhook.avatarUrl,
  ),
  MessageResponse(isSystem: true) => systemChatAuthor(message.authorId ?? 0),
  MessageResponse(:final personId?) =>
    authors[personId] ?? unknownChatAuthor(personId),
  _ => unknownChatAuthor(0),
};

/// [message] 의 [emoji] 반응을 바꾼 것. [count] 가 있으면 그 수로 두고, 없으면 지금 수에
/// [delta] 를 더한다. [mine] 이 null 이면 내 반응 여부는 그대로다. 수가 0 이하가 되면
/// 그 반응을 뺀다.
MessageResponse withReactionChanged(
  MessageResponse message,
  String emoji, {
  int? count,
  int delta = 0,
  bool? mine,
}) {
  final reactions = [...message.reactions];
  final at = reactions.indexWhere((reaction) => reaction.emoji == emoji);
  final current = at == -1 ? null : reactions[at];
  final next = ReactionResponse(
    emoji: emoji,
    count: count ?? (current?.count ?? 0) + delta,
    myReaction: mine ?? current?.myReaction ?? false,
  );
  if (next.count <= 0) {
    if (at != -1) reactions.removeAt(at);
  } else if (at == -1) {
    reactions.add(next);
  } else {
    reactions[at] = next;
  }
  return message.copyWith(reactions: reactions);
}

/// 소켓 `message` payload 처럼 반응이 `userIds` 로 온 [message] 에 내 반응 여부를 채운다.
/// `userIds` 가 없는 반응(목록 조회 응답)은 서버가 준 `myReaction` 을 그대로 둔다.
MessageResponse withMyReactions(MessageResponse message, int myId) =>
    message.reactions.every((reaction) => reaction.userIds == null)
    ? message
    : message.copyWith(
        reactions: [
          for (final reaction in message.reactions)
            if (reaction.userIds case final userIds?)
              reaction.copyWith(myReaction: userIds.contains(myId))
            else
              reaction,
        ],
      );

/// 서버 메시지를 화면 메시지로. 시각은 기기 시간대로 [now] 기준 상대 표기한다.
///
/// [editable] 은 수정·삭제할 수 있는 메시지인지, [upload] 는 보내는 중인 파일 메시지의
/// 전송 상태로, 부르는 쪽이 정한다.
ChatMessage chatMessageOf(
  MessageResponse message,
  ProfileEntity author, {
  DateTime? now,
  bool editable = false,
  ChatUpload? upload,
}) => ChatMessage(
  id: message.id,
  author: author,
  avatarColor: chatAvatarColorOf(author.id),
  timestamp: chatTimestampOf(message.createdAt, now: now),
  text: message.content,
  attachments: [
    for (final attachment in message.attachments)
      ChatAttachment(
        name: attachment.name,
        size: attachment.size,
        mimeType: attachment.mimeType,
      ),
  ],
  editable: editable,
  upload: upload,
  reactions: [
    for (final reaction in message.reactions)
      if (reaction.count > 0)
        ChatReaction(
          emoji: reaction.emoji,
          count: reaction.count,
          mine: reaction.myReaction,
        ),
  ],
  pinned: message.isPinned,
  embeds: [
    for (final embed in message.embeds)
      if (chatEmbedOf(embed) case final card?) card,
  ],
  personId: message.personId,
);

/// 서버 링크 미리보기를 화면 카드로. 열 수 없는 주소(`http`·`https` 가 아닌 것)면 null.
/// 이미지 주소가 그렇거나 색이 `#RRGGBB` 꼴이 아니면 그 값만 뺀다.
ChatEmbed? chatEmbedOf(EmbedResponse embed) {
  if (!_isWebUrl(embed.url)) return null;
  final color = embed.color;
  return ChatEmbed(
    url: embed.url,
    siteName: _nonBlank(embed.siteName),
    title: _nonBlank(embed.title),
    description: _nonBlank(embed.description),
    imageUrl: switch (embed.imageUrl) {
      final url? when _isWebUrl(url) => url,
      _ => null,
    },
    color: color != null && _colorPattern.hasMatch(color)
        ? int.parse(color.substring(1), radix: 16)
        : null,
  );
}

final _colorPattern = RegExp(r'^#[0-9a-fA-F]{6}$');

bool _isWebUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

String? _nonBlank(String? value) =>
    value == null || value.trim().isEmpty ? null : value;

/// `오늘 14:20` / `어제 09:05` / `3월 2일 18:00` / `2025년 3월 2일 18:00`.
String chatTimestampOf(DateTime createdAt, {DateTime? now}) {
  final local = createdAt.toLocal();
  final today = now ?? DateTime.now();
  final time =
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
  final days = DateTime(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime(local.year, local.month, local.day)).inDays;
  return switch (days) {
    0 => '오늘 $time',
    1 => '어제 $time',
    _ when local.year == today.year => '${local.month}월 ${local.day}일 $time',
    _ => '${local.year}년 ${local.month}월 ${local.day}일 $time',
  };
}
