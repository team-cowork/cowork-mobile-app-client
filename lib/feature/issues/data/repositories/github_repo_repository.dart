import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/requests/connect_github_repo_request.dart';
import '../model/requests/set_webhook_channel_request.dart';
import '../model/responses/github_repo_summary_response.dart';
import '../model/responses/project_github_repo_response.dart';
import '../model/responses/project_response.dart';

/// 프로젝트에 GitHub 저장소를 연결·해제하고 알림 채널을 정하는 저장소. project 서비스를 쓴다.
///
/// 읽기는 프로젝트 멤버면 되고, 연결·해제·알림 채널 변경은 서버가 팀의 `manage_github`
/// 권한을 확인한다. 없으면 403 이다.
class GithubRepoRepository {
  GithubRepoRepository(AuthRepository auth)
    : this.withDio(createAuthedDio(ApiService.project, auth));

  GithubRepoRepository.withDio(this._dio);

  final Dio _dio;

  /// 내가 참여한 프로젝트. 저장소를 연결할 프로젝트를 고르는 데 쓴다.
  Future<List<ProjectResponse>> fetchMyProjects() async {
    final content = unwrapPayload(
      (await _dio.get<String>(
            '/projects/me',
            queryParameters: {'size': _pageSize},
          )).data ??
          '',
    )['content'];
    if (content is! List) return const [];
    return [
      for (final json in content.whereType<Map<String, dynamic>>())
        ProjectResponse.fromJson(json),
    ];
  }

  /// 프로젝트에 연결된 저장소.
  Future<List<ProjectGithubRepoResponse>> fetchLinkedRepos(
    int projectId,
  ) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>(_linked(projectId))).data ?? '',
    ))
      ProjectGithubRepoResponse.fromJson(json),
  ];

  /// 팀에 설치한 GitHub App 이 볼 수 있는 조직 저장소. 연결할 저장소를 고르는 데 쓴다.
  ///
  /// 팀에 GitHub App 이 없으면 null. 서버는 이때 400 을 주는데, 이 요청의 400 은 그
  /// 경우뿐이라 설치되지 않은 것으로 읽는다.
  Future<List<GithubRepoSummaryResponse>?> fetchInstalledRepos(
    int projectId,
  ) async {
    final Response<String> response;
    try {
      response = await _dio.get<String>('/projects/$projectId/github/repos');
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) return null;
      rethrow;
    }
    return [
      for (final json in unwrapListPayload(response.data ?? ''))
        GithubRepoSummaryResponse.fromJson(json),
    ];
  }

  /// [githubRepoUrl] 저장소를 연결하고 서버가 저장한 연결을 돌려준다.
  ///
  /// 팀의 다른 프로젝트에 이미 연결된 저장소면 409, 팀 조직 저장소가 아니면 400 이다.
  Future<ProjectGithubRepoResponse> connect(
    int projectId,
    String githubRepoUrl,
  ) async => ProjectGithubRepoResponse.fromJson(
    unwrapPayload(
      (await _dio.post<String>(
            _linked(projectId),
            data: ConnectGithubRepoRequest(
              githubRepoUrl: githubRepoUrl,
            ).toJson(),
          )).data ??
          '',
    ),
  );

  /// 연결을 끊는다. [repoId] 는 연결 id 다.
  Future<void> disconnect(int projectId, int repoId) =>
      _dio.delete<String>('${_linked(projectId)}/$repoId');

  /// GitHub 알림을 [channelId] 로 보낸다. 프로젝트에 속한 채널이 아니면 400 이다.
  Future<ProjectGithubRepoResponse> setWebhookChannel(
    int projectId,
    int repoId,
    int channelId,
  ) async => ProjectGithubRepoResponse.fromJson(
    unwrapPayload(
      (await _dio.put<String>(
            '${_linked(projectId)}/$repoId/webhook-channel',
            data: SetWebhookChannelRequest(channelId: channelId).toJson(),
          )).data ??
          '',
    ),
  );

  /// GitHub 알림을 끈다.
  Future<ProjectGithubRepoResponse> clearWebhookChannel(
    int projectId,
    int repoId,
  ) async => ProjectGithubRepoResponse.fromJson(
    unwrapPayload(
      (await _dio.delete<String>(
            '${_linked(projectId)}/$repoId/webhook-channel',
          )).data ??
          '',
    ),
  );

  static const _pageSize = 100;

  static String _linked(int projectId) => '/projects/$projectId/github-repos';
}
