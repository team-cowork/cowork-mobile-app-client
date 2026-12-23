import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_install_url_response.freezed.dart';
part 'github_install_url_response.g.dart';

/// `GET /team/teams/{teamId}/github/install-url` 응답.
@freezed
abstract class GithubInstallUrlResponse with _$GithubInstallUrlResponse {
  /// [installUrl] 은 GitHub App 설치 페이지. 팀을 가리키는 서명된 state 가 붙어 있다.
  const factory GithubInstallUrlResponse({required String installUrl}) =
      _GithubInstallUrlResponse;

  factory GithubInstallUrlResponse.fromJson(Map<String, dynamic> json) =>
      _$GithubInstallUrlResponseFromJson(json);
}
