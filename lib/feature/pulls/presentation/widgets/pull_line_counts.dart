import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// 더한 줄 수와 뺀 줄 수.
class PullLineCounts extends StatelessWidget {
  const PullLineCounts({
    required this.additions,
    required this.deletions,
    super.key,
  });

  final int additions;
  final int deletions;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s6,
      children: [
        Text(
          '+$additions',
          style: AppFont.labelXs.copyWith(color: AppColors.green300),
        ),
        Text(
          '-$deletions',
          style: AppFont.labelXs.copyWith(color: AppColors.red300),
        ),
      ],
    );
  }
}
