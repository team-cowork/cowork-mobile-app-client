import 'package:freezed_annotation/freezed_annotation.dart';

import 'pull_request_summary_response.dart';

part 'pull_request_board_response.freezed.dart';
part 'pull_request_board_response.g.dart';

/// `GET .../pulls` 응답. 서버는 열린 PR 만 초안과 리뷰 중으로 나눠 준다.
@freezed
abstract class PullRequestBoardResponse with _$PullRequestBoardResponse {
  const factory PullRequestBoardResponse({
    @Default([]) List<PullRequestSummaryResponse> draft,
    @Default([]) List<PullRequestSummaryResponse> inReview,
  }) = _PullRequestBoardResponse;

  factory PullRequestBoardResponse.fromJson(Map<String, dynamic> json) =>
      _$PullRequestBoardResponseFromJson(json);
}
