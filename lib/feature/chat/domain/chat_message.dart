import 'package:equatable/equatable.dart';

import '../../../shared/domain/enums/chat_avatar_color.dart';
import '../../../shared/domain/profile_entity.dart';
import 'chat_attachment.dart';
import 'chat_embed.dart';
import 'chat_reaction.dart';
import 'chat_upload.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.author,
    required this.avatarColor,
    required this.timestamp,
    required this.text,
    this.attachments = const [],
    this.editable = false,
    this.upload,
    this.reactions = const [],
    this.pinned = false,
    this.embeds = const [],
    this.personId,
  });

  final String id;
  final ProfileEntity author;
  final ChatAvatarColor avatarColor;
  final String timestamp;
  final String text;

  /// 붙은 파일. 파일만 보낸 메시지는 [text] 가 비어 있을 수 있다.
  final List<ChatAttachment> attachments;

  /// 수정·삭제할 수 있는 메시지인지.
  final bool editable;

  /// 내가 보내는 중이거나 보내지 못한 파일 메시지면 그 상태. 저장된 메시지는 null.
  final ChatUpload? upload;

  /// 이모지 반응. 한 명도 남지 않은 이모지는 들어 있지 않다.
  final List<ChatReaction> reactions;

  /// 채널에 고정된 메시지인지.
  final bool pinned;

  /// 본문 속 링크의 미리보기 카드.
  final List<ChatEmbed> embeds;

  /// 사람이 보낸 메시지면 작성자 사용자 id. 웹훅·시스템 메시지는 null 이라 프로필을
  /// 열지 않는다.
  final int? personId;

  @override
  List<Object?> get props => [
    id,
    author,
    avatarColor,
    timestamp,
    text,
    attachments,
    editable,
    upload,
    reactions,
    pinned,
    embeds,
    personId,
  ];
}
