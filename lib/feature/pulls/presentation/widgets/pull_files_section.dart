import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../blocs/pull_detail/pull_detail_bloc.dart';
import 'pull_file_tile.dart';
import 'pull_line_counts.dart';

/// 바뀐 파일 목록. 상세와 따로 읽어, 못 읽으면 이 부분만 다시 시도한다.
class PullFilesSection extends StatelessWidget {
  const PullFilesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PullDetailBloc, PullDetailState>(
      buildWhen: (previous, current) => previous.files != current.files,
      builder: (context, state) {
        final files = switch (state.files) {
          AsyncSuccess(:final data) => data,
          _ => null,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            Row(
              spacing: AppSpacing.s8,
              children: [
                Text(
                  files == null ? '바뀐 파일' : '바뀐 파일 ${files.length}',
                  style: AppFont.labelS.copyWith(color: AppColors.neutral100),
                ),
                if (files != null && files.isNotEmpty) ...[
                  const Spacer(),
                  PullLineCounts(
                    additions: files.fold(0, (sum, f) => sum + f.additions),
                    deletions: files.fold(0, (sum, f) => sum + f.deletions),
                  ),
                ],
              ],
            ),
            switch (state.files) {
              AsyncSuccess(:final data) when data.isEmpty => Text(
                '바뀐 파일이 없어요.',
                style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
              ),
              AsyncSuccess(:final data) => Column(
                spacing: AppSpacing.s8,
                children: [for (final file in data) PullFileTile(file: file)],
              ),
              AsyncFailure(:final message) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  Text(
                    message ?? '바뀐 파일을 불러오지 못했어요.',
                    style: AppFont.subtextM.copyWith(
                      color: AppColors.neutral300,
                    ),
                  ),
                  CoworkButton(
                    label: '다시 시도',
                    variant: CoworkButtonVariant.weak,
                    color: CoworkButtonColor.neutral,
                    onPressed: () => context.read<PullDetailBloc>().add(
                      const PullDetailEvent.filesRequested(),
                    ),
                  ),
                ],
              ),
              _ => const CoworkLoadingPane(height: 80),
            },
          ],
        );
      },
    );
  }
}
