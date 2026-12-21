import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../shared/utils/client_message_id.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/requests/create_team_role_request.dart';
import '../model/requests/update_team_role_request.dart';
import '../model/responses/role_permission_group_response.dart';
import '../model/responses/team_role_operation_response.dart';
import '../model/responses/team_role_response.dart';

/// 역할 작업이 끝까지 성공하지 못한 종류.
enum TeamRoleOperationFailureKind {
  /// 서버가 처리하다 거절했다. (권한·우선순위 검사 등)
  failed,

  /// 기다리는 동안 끝나지 않았거나, 결과를 읽다 연결이 끊겼다. 요청은 받아졌으므로
  /// 나중에 반영될 수도 있다.
  timedOut,
}

/// 요청은 받아졌지만 역할 작업이 성공으로 끝나지 않았다.
class TeamRoleOperationFailure implements Exception {
  const TeamRoleOperationFailure(this.kind, {this.detail});

  final TeamRoleOperationFailureKind kind;

  /// 서버가 준 실패 사유. 없으면 null.
  final String? detail;

  @override
  String toString() => detail == null
      ? 'TeamRoleOperationFailure(${kind.name})'
      : 'TeamRoleOperationFailure(${kind.name}): $detail';
}

/// 팀 역할 저장소. 역할은 team 서비스가, 권한 목록(이름·설명)은 preference 서비스가
/// 갖고 있어 둘을 함께 부른다.
///
/// 역할 만들기·수정·삭제·부여·회수는 서버가 작업으로 받아(202) 따로 처리한다. 이 저장소는
/// 작업이 끝날 때까지 결과를 다시 읽어, 부르는 쪽에는 끝난 결과만 돌려준다.
class TeamRoleRepository {
  TeamRoleRepository(AuthRepository auth)
    : this.withDio(
        createAuthedDio(ApiService.team, auth),
        createAuthedDio(ApiService.preference, auth),
      );

  TeamRoleRepository.withDio(
    this._dio,
    this._preferenceDio, {
    this.pollInterval = const Duration(milliseconds: 500),
    this.maxPolls = 20,
  });

  final Dio _dio;
  final Dio _preferenceDio;

  /// 작업 결과를 다시 읽는 간격과 최대 횟수. 다 읽어도 안 끝나면
  /// [TeamRoleOperationFailureKind.timedOut] 으로 실패한다.
  final Duration pollInterval;
  final int maxPolls;

  /// [teamId] 팀의 역할 전체. 기본 역할도 들어 있다. 팀 멤버면 누구나 읽을 수 있다.
  Future<List<TeamRoleResponse>> fetchRoles(int teamId) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>('/teams/$teamId/roles')).data ?? '',
    ))
      TeamRoleResponse.fromJson(json),
  ];

  /// 역할에 켜고 끌 수 있는 권한. 서버가 준 순서가 화면 표시 순서다.
  Future<List<RolePermissionGroupResponse>> fetchPermissionGroups() async => [
    for (final json in unwrapListPayload(
      (await _preferenceDio.get<String>(
            '/preferences/role-permissions',
          )).data ??
          '',
    ))
      RolePermissionGroupResponse.fromJson(json),
  ];

  /// 역할을 만들고 만든 역할을 돌려준다. 서버가 역할을 싣지 않으면 null.
  ///
  /// `manage_roles` 권한이 없으면 403.
  Future<TeamRoleResponse?> createRole(
    int teamId,
    CreateTeamRoleRequest request,
  ) async => (await _run(
    teamId,
    (options) => _dio.post<String>(
      '/teams/$teamId/roles',
      data: request.toJson(),
      options: options,
    ),
  )).role;

  /// 역할의 이름·색상·권한을 바꾸고 바뀐 역할을 돌려준다. 서버가 역할을 싣지 않으면 null.
  Future<TeamRoleResponse?> updateRole(
    int teamId,
    int roleId,
    UpdateTeamRoleRequest request,
  ) async => (await _run(
    teamId,
    (options) => _dio.patch<String>(
      '/teams/$teamId/roles/$roleId',
      data: request.toJson(),
      options: options,
    ),
  )).role;

  /// 역할을 지운다. 가진 멤버에게서도 빠진다.
  Future<void> deleteRole(int teamId, int roleId) => _run(
    teamId,
    (options) =>
        _dio.delete<String>('/teams/$teamId/roles/$roleId', options: options),
  );

  /// [userId] 멤버에게 역할을 준다.
  Future<void> assignRole(int teamId, int userId, int roleId) => _run(
    teamId,
    (options) => _dio.put<String>(
      '/teams/$teamId/members/$userId/roles/$roleId',
      options: options,
    ),
  );

  /// [userId] 멤버에게서 역할을 뺀다.
  Future<void> revokeRole(int teamId, int userId, int roleId) => _run(
    teamId,
    (options) => _dio.delete<String>(
      '/teams/$teamId/members/$userId/roles/$roleId',
      options: options,
    ),
  );

  /// 작업 요청을 보내고 끝날 때까지 결과를 다시 읽는다.
  ///
  /// 서버는 `Idempotency-Key` 를 요구한다. 같은 키로 다시 보내면 새 작업 대신 처음 작업을
  /// 돌려주므로, 요청 하나마다 새 키를 만든다.
  Future<TeamRoleOperationResponse> _run(
    int teamId,
    Future<Response<String>> Function(Options options) send,
  ) async {
    var operation = TeamRoleOperationResponse.fromJson(
      unwrapPayload(
        (await send(
              Options(headers: {'Idempotency-Key': newClientMessageId()}),
            )).data ??
            '',
      ),
    );
    // 화면이 닫혀도 남은 횟수만큼 읽고 끝난다. 결과는 버려질 뿐이라 따로 끊지 않는다.
    for (var polls = 0; operation.isRunning && polls < maxPolls; polls++) {
      await Future<void>.delayed(pollInterval);
      try {
        operation = TeamRoleOperationResponse.fromJson(
          unwrapPayload(
            (await _dio.get<String>(
                  '/teams/$teamId/role-operations/${operation.operationId}',
                )).data ??
                '',
          ),
        );
      } on DioException {
        // 작업은 이미 받아졌다. 요청 단계의 거절과 섞이지 않게 결과를 모른다고 알린다.
        throw const TeamRoleOperationFailure(
          TeamRoleOperationFailureKind.timedOut,
        );
      }
    }
    if (operation.succeeded) return operation;
    final detail = operation.errorMessage?.trim() ?? '';
    throw TeamRoleOperationFailure(
      operation.isRunning
          ? TeamRoleOperationFailureKind.timedOut
          : TeamRoleOperationFailureKind.failed,
      detail: detail.isEmpty ? null : detail,
    );
  }
}
