import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../shared/extensions/chat_avatar_color_mapping.dart';
import '../../domain/chat_attachment.dart';
import '../../domain/chat_message.dart';
import '../../domain/chat_reaction.dart';

/// [attachment] 이미지를 그릴 위젯. [index] 는 메시지 안에서 몇 번째 첨부인지.
typedef AttachmentImageBuilder =
    Widget Function(int index, ChatAttachment attachment);

class ChatMessageRow extends StatelessWidget {
  const ChatMessageRow({
    required this.message,
    this.avatarSize = AppSize.componentMedium,
    this.onTap,
    this.onLongPress,
    this.onAttachmentTap,
    this.imageBuilder,
    this.onReactionTap,
    this.onAuthorTap,
    super.key,
  });

  final ChatMessage message;
  final double avatarSize;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// 첨부파일 카드를 눌렀다. 몇 번째 첨부인지 넘긴다.
  final ValueChanged<int>? onAttachmentTap;

  /// 주면 대화 안에서 볼 수 있는 이미지 첨부([ChatAttachment.isPreviewableImage])를
  /// 카드 대신 이 위젯으로 그린다.
  final AttachmentImageBuilder? imageBuilder;

  /// 반응 칩을 눌렀다. 그 이모지를 넘긴다. 없으면 칩을 눌러도 아무 일도 없다.
  final ValueChanged<String>? onReactionTap;

  /// 작성자 아바타를 눌렀다. 없으면 아바타도 메시지 줄과 같이 눌린다.
  final VoidCallback? onAuthorTap;

  @override
  Widget build(BuildContext context) {
    final Widget item = CoworkMessageItem(
      username: message.author.name,
      timestamp: message.timestamp,
      message: message.text,
      initials: message.author.avatarInitial,
      avatar: _avatar(),
      // 본문 칸 안에 그려야 파일만 있는 메시지도 머리줄 바로 아래에 붙는다.
      footer: _footer(context),
    );

    if (onTap == null && onLongPress == null) return item;
    return InkWell(onTap: onTap, onLongPress: onLongPress, child: item);
  }

  Widget _avatar() {
    final avatar = CoworkAvatar(
      initials: message.author.avatarInitial,
      size: avatarSize,
      backgroundColor: message.avatarColor.toColor(),
      foregroundColor: AppColors.white,
    );
    if (onAuthorTap == null) return avatar;
    // 메시지 줄 전체가 눌리는 InkWell 안이라, 아바타를 따로 떼어 프로필 열기를 준다.
    return Semantics(
      container: true,
      button: true,
      label: '${message.author.name} 프로필',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAuthorTap,
        child: avatar,
      ),
    );
  }

  Widget? _footer(BuildContext context) {
    final upload = message.upload;
    // 올리는 중에는 파일 카드 대신 진행률 하나로 보인다.
    if (upload != null && !upload.failed) {
      return CoworkFileUploadProgress(
        filename: _uploadName(message.attachments),
        progress: upload.progress,
      );
    }
    if (message.attachments.isEmpty &&
        message.reactions.isEmpty &&
        !message.pinned) {
      return null;
    }
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        if (message.pinned)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s4,
            children: [
              Icon(Icons.push_pin, size: 14, color: colors.onSurfaceVariant),
              Text(
                '고정됨',
                style: AppFont.labelXs.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        for (final (index, attachment) in message.attachments.indexed)
          if (imageBuilder != null && attachment.isPreviewableImage)
            imageBuilder!(index, attachment)
          else
            CoworkAttachmentCard(
              filename: attachment.name,
              subtitle: _sizeLabel(attachment.size),
              icon: _iconFor(attachment),
              onTap: onAttachmentTap == null
                  ? null
                  : () => onAttachmentTap!(index),
            ),
        if (upload != null)
          Text(
            '보내지 못했어요. 눌러서 다시 보내거나 지울 수 있어요.',
            style: AppFont.subtextM.copyWith(color: AppColors.red400),
          ),
        if (message.reactions.isNotEmpty)
          Wrap(
            spacing: AppSpacing.s6,
            runSpacing: AppSpacing.s6,
            children: [
              for (final reaction in message.reactions)
                _ReactionChip(
                  reaction: reaction,
                  onTap: onReactionTap == null
                      ? null
                      : () => onReactionTap!(reaction.emoji),
                ),
            ],
          ),
      ],
    );
  }

  /// `회의자료.pdf` / `회의자료.pdf 외 2개`.
  static String _uploadName(List<ChatAttachment> attachments) =>
      switch (attachments) {
        [] => '',
        [final only] => only.name,
        [final first, ...] => '${first.name} 외 ${attachments.length - 1}개',
      };

  static IconData _iconFor(ChatAttachment attachment) =>
      switch (attachment.mimeType.split('/').first) {
        'image' => Icons.image_outlined,
        'video' => Icons.videocam_outlined,
        'audio' => Icons.audiotrack_outlined,
        _ => Icons.insert_drive_file_outlined,
      };

  /// `512 B` / `3.4 KB` / `12.0 MB`.
  static String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// 메시지 아래 이모지 반응 하나. 내가 단 반응은 강조한다.
class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.reaction, this.onTap});

  final ChatReaction reaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mine = reaction.mine;

    // 메시지 줄 전체가 눌리는 InkWell 이라 그대로 두면 칩이 줄 하나로 합쳐져 따로
    // 누를 수 없다. 칩을 따로 떼고, 안의 글자 대신 이 이름과 누르기 동작을 준다.
    return Semantics(
      container: true,
      button: onTap != null,
      selected: mine,
      label: '${reaction.emoji} 반응 ${reaction.count}개',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: mine
            ? colors.primary.withValues(alpha: 0.12)
            : colors.surfaceContainer,
        shape: StadiumBorder(
          side: BorderSide(
            color: mine ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: AppSpacing.s4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s4,
              children: [
                Text(reaction.emoji, style: const TextStyle(fontSize: 14)),
                Text(
                  '${reaction.count}',
                  style: AppFont.labelXs.copyWith(
                    color: mine ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
