import 'package:freezed_annotation/freezed_annotation.dart';

part 'connect_github_repo_request.freezed.dart';
part 'connect_github_repo_request.g.dart';

/// `POST /projects/{projectId}/github-repos` 요청 본문. 팀 GitHub 조직의 저장소만
/// 연결할 수 있다. 서버가 `https://github.com/owner/repo` 로 맞춰 저장한다.
@Freezed(fromJson: false, toJson: true)
abstract class ConnectGithubRepoRequest with _$ConnectGithubRepoRequest {
  const factory ConnectGithubRepoRequest({required String githubRepoUrl}) =
      _ConnectGithubRepoRequest;
}
