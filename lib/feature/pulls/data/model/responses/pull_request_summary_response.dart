import 'package:freezed_annotation/freezed_annotation.dart';

part 'pull_request_summary_response.freezed.dart';
part 'pull_request_summary_response.g.dart';

/// 열린 PR 목록 응답의 PR 하나.
@freezed
abstract class PullRequestSummaryResponse with _$PullRequestSummaryResponse {
  const factory PullRequestSummaryResponse({
    required int number,
    @Default('') String title,

    /// 작성자 GitHub 사용자명.
    @Default('') String author,
    @Default(false) bool draft,
    @Default('') String htmlUrl,
    @Default([]) List<String> labels,
    required DateTime createdAt,
  }) = _PullRequestSummaryResponse;

  factory PullRequestSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$PullRequestSummaryResponseFromJson(json);
}
