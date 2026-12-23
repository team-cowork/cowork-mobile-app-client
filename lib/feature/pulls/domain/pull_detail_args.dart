import '../../issues/domain/issue_target.dart';
import 'pull_request.dart';

/// PR 상세 화면으로 넘기는 값. PR 이 속한 저장소와 목록에서 고른 PR 이다.
class PullDetailArgs {
  const PullDetailArgs({required this.target, required this.pull});

  final IssueTarget target;
  final PullRequest pull;
}
