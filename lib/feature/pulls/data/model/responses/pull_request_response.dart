import 'package:freezed_annotation/freezed_annotation.dart';

part 'pull_request_response.freezed.dart';
part 'pull_request_response.g.dart';

/// `GET .../pulls/{number}` 응답.
///
/// [mergeable] 과 [reviewDecision] 은 서버가 열린 PR 만 GitHub 에서 그때그때 읽는다.
/// 닫힌 PR 이거나 읽지 못했으면 null 이다.
@freezed
abstract class PullRequestResponse with _$PullRequestResponse {
  const factory PullRequestResponse({
    required int number,
    @Default('') String title,
    String? body,
    @Default('') String author,
    @Default('open') String state,
    bool? mergeable,

    /// `APPROVED` 또는 `CHANGES_REQUESTED`.
    String? reviewDecision,
    @Default('') String headRef,
    @Default('') String baseRef,
    @Default('') String htmlUrl,
  }) = _PullRequestResponse;

  factory PullRequestResponse.fromJson(Map<String, dynamic> json) =>
      _$PullRequestResponseFromJson(json);
}
