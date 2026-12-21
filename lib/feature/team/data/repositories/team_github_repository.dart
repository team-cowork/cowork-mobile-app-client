import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/responses/github_install_url_response.dart';

/// 팀 GitHub App 설치·연동 해제 저장소. team 서비스를 쓴다.
///
/// 설치는 GitHub 페이지에서 끝나고, GitHub 가 cowork-github 의 설치 콜백을 부르면
/// 서버가 비동기로 팀에 반영한다. 앱으로 돌아오는 딥링크는 없다. 서버에는 팀의 설치
/// 상태를 읽는 API 도 없어서, 설치됐는지는 프로젝트의 설치 저장소 목록
/// (`GithubRepoRepository.fetchInstalledRepos`)으로만 알 수 있다.
///
/// 두 요청 모두 서버가 `manage_github` 권한을 확인한다. 없으면 403 이다.
class TeamGithubRepository {
  TeamGithubRepository(AuthRepository auth)
    : this.withDio(createAuthedDio(ApiService.team, auth));

  TeamGithubRepository.withDio(this._dio);

  final Dio _dio;

  /// GitHub App 설치 페이지 주소. 부를 때마다 새 state 가 붙는다.
  Future<Uri> fetchInstallUrl(int teamId) async => Uri.parse(
    GithubInstallUrlResponse.fromJson(
      unwrapPayload(
        (await _dio.get<String>('/teams/$teamId/github/install-url')).data ??
            '',
      ),
    ).installUrl,
  );

  /// 팀의 GitHub App 연동을 끊는다. 연동이 없어도 성공한다.
  Future<void> disconnect(int teamId) =>
      _dio.delete<String>('/teams/$teamId/github-installation');
}
