import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

class IssuesHeader extends StatelessWidget {
  const IssuesHeader({
    required this.projectLabel,
    this.onSearchTap,
    this.onPullsTap,
    super.key,
  });

  final String projectLabel;
  final VoidCallback? onSearchTap;

  /// 같은 저장소의 PR 목록을 연다. 없으면 버튼을 숨긴다.
  final VoidCallback? onPullsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s6,
        AppSpacing.s16,
        AppSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '이슈',
                  style: AppFont.titleM.copyWith(color: AppColors.neutral100),
                ),
                Text(
                  projectLabel,
                  style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
                ),
              ],
            ),
          ),
          if (onPullsTap != null) ...[
            CoworkButton(
              label: 'PR',
              variant: CoworkButtonVariant.weak,
              color: CoworkButtonColor.neutral,
              onPressed: onPullsTap,
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
          GestureDetector(onTap: onSearchTap, child: AppIcon.search(size: 22)),
        ],
      ),
    );
  }
}
