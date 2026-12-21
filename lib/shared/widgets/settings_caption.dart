import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 설정 섹션([child]) 아래에 설명 한 줄을 붙인다. 켜고 끄는 값이 무엇을 하는지
/// 알려 줄 때 쓴다.
class SettingsCaption extends StatelessWidget {
  const SettingsCaption({
    super.key,
    required this.description,
    required this.child,
  });

  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        child,
        Text(
          description,
          style: AppFont.subtextS.copyWith(color: AppColors.neutral300),
        ),
      ],
    );
  }
}
