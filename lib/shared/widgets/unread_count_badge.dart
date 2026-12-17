import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 안 읽은 메시지 수 배지. 빨간 알약 모양 안에 숫자를 쓴다.
///
/// DM 목록과 채널 목록이 같은 모양을 쓴다. 0 이하일 때 숨기는 것은 쓰는 쪽이 한다.
/// 한 자리면 원이고, 자릿수가 늘면 가로로 늘어난다. 글자 크기를 키우면 세로도 같이
/// 늘어난다. 99 를 넘으면 `99+` 로 줄이는 것은 디자인 시스템 `CoworkChannelListItem`
/// 배지를 따랐다. 그 배지는 비공개라 가져다 쓰지 못해 여기 따로 둔다.
class UnreadCountBadge extends StatelessWidget {
  const UnreadCountBadge({required this.count, super.key});

  final int count;

  static const double _minSize = 18;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: _minSize,
        minHeight: _minSize,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.red400,
        borderRadius: BorderRadius.circular(999),
      ),
      // Container 의 alignment 는 부모가 준 만큼 늘어난다. 글자 크기를 따르되 최소 크기보다
      // 작으면 가운데에 두도록 두 factor 를 1 로 둔다.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          count > 99 ? '99+' : '$count',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFont.fontFamily,
            fontFamilyFallback: AppFont.fontFamilyFallback,
            fontSize: 11,
            fontWeight: AppFont.bold,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
