import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_github_repo_response.freezed.dart';
part 'project_github_repo_response.g.dart';

/// `GET /project/projects/{projectId}/github-repos` 응답의 연결된 저장소 하나.
/// 연결·알림 채널 변경 요청도 같은 모양을 돌려준다.
@freezed
abstract class ProjectGithubRepoResponse with _$ProjectGithubRepoResponse {
  const factory ProjectGithubRepoResponse({
    required int id,
    @Default('') String githubRepoUrl,

    /// GitHub 알림을 받을 채널. 정하지 않았으면 null.
    int? githubWebhookChannelId,
  }) = _ProjectGithubRepoResponse;

  factory ProjectGithubRepoResponse.fromJson(Map<String, dynamic> json) =>
      _$ProjectGithubRepoResponseFromJson(json);
}
