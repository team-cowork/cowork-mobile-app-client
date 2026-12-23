import 'package:freezed_annotation/freezed_annotation.dart';

part 'pull_request_file_response.freezed.dart';
part 'pull_request_file_response.g.dart';

/// `GET .../pulls/{number}/files` 응답의 파일 하나.
@freezed
abstract class PullRequestFileResponse with _$PullRequestFileResponse {
  const factory PullRequestFileResponse({
    required String filename,

    /// GitHub 변경 상태. `added`, `removed`, `modified`, `renamed` 등.
    @Default('modified') String status,
    @Default(0) int additions,
    @Default(0) int deletions,

    /// 바이너리이거나 너무 크면 GitHub 이 주지 않아 null 이다.
    String? patch,
  }) = _PullRequestFileResponse;

  factory PullRequestFileResponse.fromJson(Map<String, dynamic> json) =>
      _$PullRequestFileResponseFromJson(json);
}
