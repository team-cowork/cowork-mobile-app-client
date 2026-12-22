import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/pull_request.dart';

class PullCard extends StatelessWidget {
  const PullCard({required this.pull, this.onTap, super.key});

  final PullRequest pull;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.r12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: AppColors.neutral800,
          border: Border.all(color: AppColors.neutral700),
          borderRadius: BorderRadius.circular(AppRadius.r12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            if (pull.labels.isNotEmpty)
              Wrap(
                spacing: AppSpacing.s6,
                runSpacing: AppSpacing.s6,
                children: [
                  for (final label in pull.labels) CoworkBadge(label: label),
                ],
              ),
            Text(
              pull.title,
              style: AppFont.subtextL.copyWith(
                fontWeight: AppFont.semiBold,
                height: 1.35,
                color: AppColors.neutral100,
              ),
            ),
            Row(
              spacing: AppSpacing.s8,
              children: [
                Text(
                  '#${pull.number}',
                  style: AppFont.labelXs.copyWith(color: AppColors.neutral300),
                ),
                Expanded(
                  child: Text(
                    '${pull.author} · ${pull.createdAt}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFont.subtextS.copyWith(
                      color: AppColors.neutral300,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
