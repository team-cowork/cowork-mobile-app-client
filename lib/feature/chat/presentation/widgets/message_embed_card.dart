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
                  children: [
                    if (embed.siteName case final siteName?) ...[
                      Text(
                        siteName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.labelXs.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    Text(
                      embed.title ?? embed.url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFont.labelS.copyWith(color: colors.primary),
                    ),
                    if (embed.description case final description?) ...[
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.subtextM.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                    // 받지 못한 이미지는 간격까지 없애도록 이미지가 직접 띄운다.
                    if (imageUrl != null)
                      _PreviewImage(key: ValueKey(imageUrl), url: imageUrl),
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

/// 대표 이미지. `이미지 보기` 를 눌러야 받는다.
///
/// 사이트가 정한 원본 주소라, 바로 받으면 메시지를 읽기만 해도 그 사이트에 IP 와 읽은
/// 시각이 전해진다. 받는 중이거나 받지 못했을 때는 자리를 남기지 않는다.
class _PreviewImage extends StatefulWidget {
  const _PreviewImage({required this.url, super.key});

  final String url;

  @override
  State<_PreviewImage> createState() => _PreviewImageState();
}

class _PreviewImageState extends State<_PreviewImage> {
  /// `이미지 보기` 를 누른 주소. 새 메시지가 오거나 화면 밖으로 밀리면 이 State 가 새로
  /// 만들어지므로, 이미 받기로 한 이미지가 버튼으로 돌아가지 않게 State 밖에 둔다.
  static final _requestedUrls = <String>{};

  late bool _requested = _requestedUrls.contains(widget.url);

  @override
  Widget build(BuildContext context) {
    if (!_requested) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s8),
        child: CoworkButton(
          label: '이미지 보기',
          variant: CoworkButtonVariant.weak,
          color: CoworkButtonColor.neutral,
          onPressed: () => setState(() {
            _requestedUrls.add(widget.url);
            _requested = true;
          }),
        ),
      );
    }
    // 원본이 커도 보일 크기 안으로 비율을 지켜 줄여 풀어 메모리를 아낀다.
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return Image(
      image: ResizeImage(
        NetworkImage(widget.url),
        width: (MessageEmbedCard.maxWidth * ratio).round(),
        height: (MessageEmbedCard.imageMaxHeight * ratio).round(),
        policy: ResizeImagePolicy.fit,
      ),
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null && !wasSynchronouslyLoaded
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.r6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: MessageEmbedCard.imageMaxHeight,
                  ),
                  child: child,
                ),
              ),
            ),
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );
  }
}
