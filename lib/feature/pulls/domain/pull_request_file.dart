import 'package:equatable/equatable.dart';

import 'enums/pull_file_status.dart';

/// PR 에서 바뀐 파일 하나.
class PullRequestFile extends Equatable {
  const PullRequestFile({
    required this.filename,
    required this.status,
    required this.additions,
    required this.deletions,
    required this.patch,
  });

  /// 저장소 기준 경로.
  final String filename;
  final PullFileStatus status;
  final int additions;
  final int deletions;

  /// 바뀐 줄. 서버가 주지 않으면(바이너리, 너무 큰 파일) null.
  final String? patch;

  @override
  List<Object?> get props => [filename, status, additions, deletions, patch];
}
