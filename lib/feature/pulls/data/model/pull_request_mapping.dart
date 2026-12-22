import '../../../chat/data/model/chat_message_mapping.dart';
import '../../domain/enums/pull_file_status.dart';
import '../../domain/enums/pull_review_decision.dart';
import '../../domain/pull_request.dart';
import '../../domain/pull_request_detail.dart';
import '../../domain/pull_request_file.dart';
import 'responses/pull_request_file_response.dart';
import 'responses/pull_request_response.dart';
import 'responses/pull_request_summary_response.dart';

/// 서버 PR 요약을 화면 PR 로. 시각은 기기 시간대로 [now] 기준 상대 표기한다.
PullRequest pullRequestOf(PullRequestSummaryResponse pull, {DateTime? now}) =>
    PullRequest(
      number: pull.number,
      title: pull.title,
      author: pull.author,
      draft: pull.draft,
      labels: pull.labels,
      htmlUrl: pull.htmlUrl,
      createdAt: chatTimestampOf(pull.createdAt, now: now),
    );

PullRequestDetail pullRequestDetailOf(PullRequestResponse pull) =>
    PullRequestDetail(
      number: pull.number,
      title: pull.title,
      body: pull.body ?? '',
      author: pull.author,
      isOpen: pull.state == 'open',
      mergeable: pull.mergeable,
      reviewDecision: switch (pull.reviewDecision) {
        'APPROVED' => PullReviewDecision.approved,
        'CHANGES_REQUESTED' => PullReviewDecision.changesRequested,
        _ => null,
      },
      headRef: pull.headRef,
      baseRef: pull.baseRef,
      htmlUrl: pull.htmlUrl,
    );

PullRequestFile pullRequestFileOf(PullRequestFileResponse file) =>
    PullRequestFile(
      filename: file.filename,
      status: switch (file.status) {
        'added' => PullFileStatus.added,
        'removed' => PullFileStatus.removed,
        'modified' => PullFileStatus.modified,
        'renamed' => PullFileStatus.renamed,
        _ => PullFileStatus.other,
      },
      additions: file.additions,
      deletions: file.deletions,
      // 빈 patch 는 보여 줄 줄이 없어 없는 것과 같게 본다.
      patch: (file.patch?.isEmpty ?? true) ? null : file.patch,
    );
