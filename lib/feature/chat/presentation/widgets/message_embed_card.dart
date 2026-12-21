import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/chat_embed.dart';

/// 메시지 아래 링크 미리보기 카드. 왼쪽 띠, 사이트 이름, 제목, 설명, 대표 이미지를 보인다.
///
/// 누르면 [onTap] 을 부른다. 없으면 카드를 눌러도 메시지 줄을 누른 것과 같다.
class MessageEmbedCard extends StatelessWidget {
  const MessageEmbedCard({required this.embed, this.onTap, super.key});

  final ChatEmbed embed;
  final VoidCallback? onTap;

  static const maxWidth = 320.0;
  static const imageMaxHeight = 180.0;
  static const _accentWidth = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = switch (embed.color) {
      final color? => Color(0xFF000000 | color),
      null => colors.primary,
    };
    final imageUrl = embed.imageUrl;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: Semantics(
        container: true,
        link: onTap != null,
        child: Material(
          color: colors.surfaceContainer,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.r8),
          ),
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: accent, width: _accentWidth),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s12,
                  AppSpacing.s10,
                  AppSpacing.s12,
                  AppSpacing.s12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s4,
                  children: [
                    if (embed.siteName case final siteName?)
                      Text(
                        siteName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.labelXs.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    Text(
                      embed.title ?? embed.url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.labelS.copyWith(color: colors.primary),
                    ),
                    if (embed.description case final description?)
                      Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.subtextM.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    if (imageUrl != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s4),
                        child: _PreviewImage(url: imageUrl),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 대표 이미지. 사이트 원본 주소라 받지 못할 수 있고, 그러면 자리를 남기지 않는다.
class _PreviewImage extends StatelessWidget {
  const _PreviewImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    // 원본이 커도 카드 너비만큼만 풀어 메모리를 아낀다.
    final cacheWidth =
        (MessageEmbedCard.maxWidth * MediaQuery.devicePixelRatioOf(context))
            .round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.r6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxHeight: MessageEmbedCard.imageMaxHeight,
        ),
        child: Image.network(
          url,
          cacheWidth: cacheWidth,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
