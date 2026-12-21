import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/enums/pull_file_status.dart';
import '../../domain/pull_request_file.dart';

/// 바뀐 파일 한 줄. 상태와 더하고 뺀 줄 수를 보이고, 서버가 patch 를 주면 눌러서
/// 펼쳐 본다. 폰 화면에서는 긴 diff 를 처음부터 다 펼치지 않는다.
class PullFileTile extends StatefulWidget {
  const PullFileTile({required this.file, super.key});

  final PullRequestFile file;

  @override
  State<PullFileTile> createState() => _PullFileTileState();
}

class _PullFileTileState extends State<PullFileTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final file = widget.file;
    final patch = file.patch;
    final slash = file.filename.lastIndexOf('/');
    final name = file.filename.substring(slash + 1);
    final directory = slash < 0 ? null : file.filename.substring(0, slash);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.neutral800,
        border: Border.all(color: AppColors.neutral700),
        borderRadius: BorderRadius.circular(AppRadius.r12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: patch == null
                ? null
                : () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s10,
              ),
              child: Row(
                spacing: AppSpacing.s8,
                children: [
                  CoworkBadge(
                    label: file.status.label,
                    color: file.status.color,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.labelXs.copyWith(
                            color: AppColors.neutral100,
                          ),
                        ),
                        if (directory != null)
                          Text(
                            directory,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFont.subtextS.copyWith(
                              color: AppColors.neutral300,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PullLineCounts(
                    additions: file.additions,
                    deletions: file.deletions,
                  ),
                  if (patch != null)
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 20,
                      color: AppColors.neutral300,
                    ),
                ],
              ),
            ),
          ),
          if (_expanded && patch != null) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.neutral700),
            _Patch(patch: patch),
          ],
        ],
      ),
    );
  }
}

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

/// diff 본문. 줄을 접지 않고 옆으로 밀어 본다.
class _Patch extends StatelessWidget {
  const _Patch({required this.patch});

  final String patch;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(AppSpacing.s10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in patch.split('\n'))
            Text(
              line,
              softWrap: false,
              style: AppFont.subtextS.copyWith(
                fontFamily: 'monospace',
                height: 1.45,
                color: _colorOf(line),
              ),
            ),
        ],
      ),
    );
  }

  static Color _colorOf(String line) {
    if (line.startsWith('@@')) return AppColors.blue300;
    if (line.startsWith('+')) return AppColors.green300;
    if (line.startsWith('-')) return AppColors.red300;
    return AppColors.neutral300;
  }
}

extension on PullFileStatus {
  String get label => switch (this) {
    PullFileStatus.added => '추가',
    PullFileStatus.removed => '삭제',
    PullFileStatus.modified => '수정',
    PullFileStatus.renamed => '이름 변경',
    PullFileStatus.other => '변경',
  };

  CoworkBadgeColor get color => switch (this) {
    PullFileStatus.added => CoworkBadgeColor.green,
    PullFileStatus.removed => CoworkBadgeColor.red,
    PullFileStatus.modified => CoworkBadgeColor.blue,
    PullFileStatus.renamed => CoworkBadgeColor.amber,
    PullFileStatus.other => CoworkBadgeColor.neutral,
  };
}
