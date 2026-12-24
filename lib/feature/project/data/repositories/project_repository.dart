import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/requests/create_project_request.dart';
import '../model/requests/update_project_request.dart';
import '../model/responses/project_detail_response.dart';
import '../model/responses/project_member_response.dart';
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
  ///
  /// 순서를 바꿀 때 서버가 볼 수 있는 프로젝트 id 를 빠짐없이 요구해 끝 페이지까지 읽는다.
  Future<List<ProjectSummaryResponse>> fetchTeamProjects(int teamId) async {
    // 읽는 사이 순서가 바뀌면 같은 프로젝트가 두 페이지에 올 수 있어 id 로 겹침을 없앤다.
    final projects = <int, ProjectSummaryResponse>{};
    for (var page = 0; ; page++) {
      final content = unwrapPayload(
        (await _dio.get<String>(
              '/projects',
              queryParameters: {
                'teamId': teamId,
                'size': _pageSize,
                if (page > 0) 'page': page,
              },
            )).data ??
            '',
      )['content'];
      if (content is! List) break;
      final known = projects.length;
      for (final json in content.whereType<Map<String, dynamic>>()) {
        final project = ProjectSummaryResponse.fromJson(json);
        projects.putIfAbsent(project.id, () => project);
      }
      if (content.length < _pageSize || projects.length == known) break;
    }
    return projects.values.toList();
  }

  /// 프로젝트를 만들고 서버가 저장한 프로젝트를 돌려준다.
  Future<ProjectSummaryResponse> createProject(
    CreateProjectRequest request,
  ) async => ProjectSummaryResponse.fromJson(
    unwrapPayload(
      (await _dio.post<String>('/projects', data: request.toJson())).data ?? '',
    ),
  );

  /// 프로젝트 하나의 이름·설명. 프로젝트 설정 화면이 읽는다.
  Future<ProjectDetailResponse> fetchProject(int projectId) async =>
      ProjectDetailResponse.fromJson(
        unwrapPayload(
          (await _dio.get<String>('/projects/$projectId')).data ?? '',
        ),
      );

  /// 프로젝트를 볼 수 있는 사용자. 서버가 사용자 id 만 줘서 이름은 따로 채운다.
  Future<List<ProjectMemberResponse>> fetchMembers(int projectId) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>('/projects/$projectId/members')).data ?? '',
    ))
      ProjectMemberResponse.fromJson(json),
  ];

  /// 프로젝트의 이름·설명을 바꾼다. 요청에 담은 필드만 바뀐다.
  Future<void> updateProject(int projectId, UpdateProjectRequest request) =>
      _dio.patch<String>('/projects/$projectId', data: request.toJson());

  /// 프로젝트 삭제. 연결한 GitHub 저장소·보드와 일정도 함께 지워진다.
  Future<void> deleteProject(int projectId) =>
      _dio.delete<String>('/projects/$projectId');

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
