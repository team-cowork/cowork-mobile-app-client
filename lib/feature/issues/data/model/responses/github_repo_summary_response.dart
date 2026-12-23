import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo_summary_response.freezed.dart';
part 'github_repo_summary_response.g.dart';

/// `GET /project/projects/{projectId}/github/repos` 응답의 저장소 하나.
/// 팀에 설치한 GitHub App 이 볼 수 있는 조직 저장소다.
@freezed
abstract class GithubRepoSummaryResponse with _$GithubRepoSummaryResponse {
  const factory GithubRepoSummaryResponse({
    /// `owner/repo`.
    required String fullName,

    /// 연결 요청에 그대로 보내는 저장소 주소.
    required String htmlUrl,
    @JsonKey(name: 'private') @Default(false) bool isPrivate,
  }) = _GithubRepoSummaryResponse;

  factory GithubRepoSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$GithubRepoSummaryResponseFromJson(json);
}
