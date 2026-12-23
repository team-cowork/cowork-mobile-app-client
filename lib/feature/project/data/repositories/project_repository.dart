import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/requests/create_project_request.dart';
import '../model/responses/project_summary_response.dart';

/// project 서비스의 프로젝트 저장소.
class ProjectRepository {
  ProjectRepository(AuthRepository auth)
    : this.withDio(createAuthedDio(ApiService.project, auth));

  ProjectRepository.withDio(this._dio);

  final Dio _dio;

  /// 팀에서 내가 볼 수 있는 프로젝트를 서버 순서(position) 그대로.
  ///
  /// 페이지 응답이지만 팀 프로젝트는 많지 않아 웹처럼 한 쪽에 크게 받는다.
  Future<List<ProjectSummaryResponse>> fetchTeamProjects(int teamId) async {
    final content = unwrapPayload(
      (await _dio.get<String>(
            '/projects',
            queryParameters: {'teamId': teamId, 'size': _pageSize},
          )).data ??
          '',
    )['content'];
    if (content is! List) return const [];
    return [
      for (final json in content.whereType<Map<String, dynamic>>())
        ProjectSummaryResponse.fromJson(json),
    ];
  }

  /// 프로젝트를 만들고 서버가 저장한 프로젝트를 돌려준다.
  Future<ProjectSummaryResponse> createProject(
    CreateProjectRequest request,
  ) async => ProjectSummaryResponse.fromJson(
    unwrapPayload(
      (await _dio.post<String>('/projects', data: request.toJson())).data ?? '',
    ),
  );

  /// 팀 프로젝트 순서를 [orderedProjectIds] 대로 바꾸고, 서버가 저장한 순서의
  /// 프로젝트를 돌려준다.
  ///
  /// 서버는 내가 볼 수 있는 프로젝트 id 를 빠짐없이 받아야 한다. 하나라도 빠지거나
  /// 더 있으면 400 이다. 자리가 바뀌는 프로젝트마다 재정렬 권한이 없으면 403 이다.
  Future<List<ProjectSummaryResponse>> reorderProjects(
    int teamId,
    List<int> orderedProjectIds,
  ) async => [
    for (final json in unwrapListPayload(
      (await _dio.patch<String>(
            '/teams/$teamId/projects/reorder',
            data: {'orderedProjectIds': orderedProjectIds},
          )).data ??
          '',
    ))
      ProjectSummaryResponse.fromJson(json),
  ];

  static const _pageSize = 100;
}
