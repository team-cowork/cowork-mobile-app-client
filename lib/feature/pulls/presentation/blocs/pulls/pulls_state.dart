part of 'pulls_bloc.dart';

typedef PullsState = AsyncState<PullsData>;

/// PR 목록 화면의 데이터. 서버가 나눠 준 대로 리뷰 중과 초안을 따로 둔다.
class PullsData extends Equatable {
  const PullsData({required this.inReview, required this.draft});

  final List<PullRequest> inReview;
  final List<PullRequest> draft;

  @override
  List<Object?> get props => [inReview, draft];
}
