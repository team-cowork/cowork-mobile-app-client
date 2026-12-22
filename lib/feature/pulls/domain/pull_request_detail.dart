import 'package:equatable/equatable.dart';

import 'enums/pull_review_decision.dart';

/// PR 상세.
class PullRequestDetail extends Equatable {
  const PullRequestDetail({
    required this.number,
    required this.title,
    required this.body,
    required this.author,
    required this.isOpen,
    required this.mergeable,
    required this.reviewDecision,
    required this.headRef,
    required this.baseRef,
    required this.htmlUrl,
  });

  final int number;
  final String title;

  /// 설명. 없으면 빈 문자열.
  final String body;
  final String author;

  /// 열려 있는지. 서버 상태는 `open`/`closed` 뿐이라 머지와 닫힘은 구분하지 않는다.
  final bool isOpen;

  /// 머지할 수 있는지. GitHub 이 아직 계산하지 않았거나 읽지 못했으면 null.
  final bool? mergeable;
  final PullReviewDecision? reviewDecision;
  final String headRef;
  final String baseRef;
  final String htmlUrl;

  @override
  List<Object?> get props => [
    number,
    title,
    body,
    author,
    isOpen,
    mergeable,
    reviewDecision,
    headRef,
    baseRef,
    htmlUrl,
  ];
}
