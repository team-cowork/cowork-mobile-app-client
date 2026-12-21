import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../shared/utils/client_message_id.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../team/data/model/responses/team_role_response.dart';
import '../../domain/channel_permission_group.dart';
import '../../domain/channel_role_policy.dart';
import '../model/requests/upsert_channel_role_policy_request.dart';
import '../model/responses/channel_permission_group_response.dart';
import '../model/responses/channel_role_policy_operation_response.dart';
import '../model/responses/channel_role_policy_response.dart';

/// 채널 정책 작업이 끝까지 성공하지 못한 종류.
enum ChannelRolePolicyFailureKind {
  /// 서버가 처리하다 거절했다. (권한·역할 순위 검사 등)
  failed,

  /// 기다리는 동안 끝나지 않았거나, 결과를 읽다 연결이 끊겼다. 요청은 받아졌으므로
  /// 나중에 반영될 수도 있다.
  timedOut,
}

/// 요청은 받아졌지만 채널 정책 작업이 성공으로 끝나지 않았다.
class ChannelRolePolicyFailure implements Exception {
  const ChannelRolePolicyFailure(this.kind, {this.detail});

  final ChannelRolePolicyFailureKind kind;

  /// 서버가 준 실패 사유. 없으면 null.
  final String? detail;

  @override
  String toString() => detail == null
      ? 'ChannelRolePolicyFailure(${kind.name})'
      : 'ChannelRolePolicyFailure(${kind.name}): $detail';
}

/// 채널 역할 정책 저장소. 정책은 channel 서비스, 역할은 team 서비스, 권한 목록(이름·설명)은
/// preference 서비스가 갖고 있어 셋을 함께 부른다.
///
/// 정책 설정·삭제는 서버가 작업으로 받아(202) 따로 처리한다. 이 저장소는 작업이 끝날
/// 때까지 결과를 다시 읽어, 부르는 쪽에는 끝난 결과만 돌려준다.
class ChannelRolePolicyRepository {
  ChannelRolePolicyRepository(AuthRepository auth)
    : this.withDio(
        channel: createAuthedDio(ApiService.channel, auth),
        team: createAuthedDio(ApiService.team, auth),
        preference: createAuthedDio(ApiService.preference, auth),
      );

  ChannelRolePolicyRepository.withDio({
    required Dio channel,
    required Dio team,
    required Dio preference,
    this.pollInterval = const Duration(milliseconds: 500),
    this.maxPolls = 20,
  }) : _channelDio = channel,
       _teamDio = team,
       _preferenceDio = preference;

  final Dio _channelDio;
  final Dio _teamDio;
  final Dio _preferenceDio;

  /// 작업 결과를 다시 읽는 간격과 최대 횟수. 다 읽어도 안 끝나면
  /// [ChannelRolePolicyFailureKind.timedOut] 으로 실패한다.
  final Duration pollInterval;
  final int maxPolls;

  /// [teamId] 팀의 역할마다 [channelId] 채널에서 덮어쓴 권한. 역할은 서버 순서 그대로다.
  ///
  /// 정책 목록은 `manage_roles` 권한이 있고 채널에 들어갈 수 있어야 읽힌다. 아니면 403.
  Future<List<ChannelRolePolicy>> fetchRolePolicies(
    int teamId,
    int channelId,
  ) async {
    final rolesRequest = _teamDio.get<String>('/teams/$teamId/roles');
    final overridesRequest = fetchOverrides(channelId);
    await Future.wait([rolesRequest, overridesRequest], eagerError: true);
    final overrides = await overridesRequest;
    return [
      for (final role in unwrapListPayload(
        (await rolesRequest).data ?? '',
      ).map(TeamRoleResponse.fromJson))
        ChannelRolePolicy(
          roleId: role.id,
          roleName: role.name,
          basePermissions: role.permissions,
          overrides: overrides[role.id] ?? const {},
        ),
    ];
  }

  /// [channelId] 채널에서 역할 id 별로 덮어쓴 권한. 정책이 없는 역할은 빠진다.
  Future<Map<int, Map<String, bool>>> fetchOverrides(int channelId) async => {
    for (final policy in unwrapListPayload(
      (await _channelDio.get<String>(
            '/channels/$channelId/role-policies',
          )).data ??
          '',
    ).map(ChannelRolePolicyResponse.fromJson))
      policy.roleId: policy.permissions,
  };

  /// [channelType] 채널(`TEXT`·`VOICE`)에서 역할마다 덮어쓸 수 있는 권한. 서버가 준 순서가
  /// 화면 표시 순서다. [channelType] 이 null 이면 서버가 거르지 않는다.
  Future<List<ChannelPermissionGroup>> fetchPermissionGroups(
    String? channelType,
  ) async => [
    for (final group in unwrapListPayload(
      (await _preferenceDio.get<String>(
            '/preferences/role-permissions',
            queryParameters: {'channelType': ?channelType},
          )).data ??
          '',
    ).map(ChannelPermissionGroupResponse.fromJson))
      ChannelPermissionGroup(
        title: group.title,
        permissions: [
          for (final permission in group.permissions)
            ChannelPermission(
              key: permission.key,
              title: permission.title,
              description: permission.description,
            ),
        ],
      ),
  ];

  /// [roleId] 역할의 이 채널 정책을 [permissions] 로 바꾸고 저장된 정책을 돌려준다.
  ///
  /// 서버는 빈 정책을 받지 않으므로, [permissions] 가 비면 정책을 지운다. 지울 정책이
  /// 없으면 404 다.
  Future<Map<String, bool>> savePolicy(
    int channelId,
    int roleId,
    Map<String, bool> permissions,
  ) async {
    final path = '/channels/$channelId/role-policies/$roleId';
    if (permissions.isEmpty) {
      await _run(
        path,
        (options) => _channelDio.delete<String>(path, options: options),
      );
      return const {};
    }
    final operation = await _run(
      path,
      (options) => _channelDio.put<String>(
        path,
        data: UpsertChannelRolePolicyRequest(permissions: permissions).toJson(),
        options: options,
      ),
    );
    return operation.permissions ?? permissions;
  }

  /// 작업 요청을 보내고 끝날 때까지 결과를 다시 읽는다. [path] 는 정책 경로다.
  ///
  /// 서버는 `Idempotency-Key` 를 요구한다. 같은 키로 다시 보내면 새 작업 대신 처음 작업을
  /// 돌려주므로, 요청 하나마다 새 키를 만든다.
  Future<ChannelRolePolicyOperationResponse> _run(
    String path,
    Future<Response<String>> Function(Options options) send,
  ) async {
    var operation = ChannelRolePolicyOperationResponse.fromJson(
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
        operation = ChannelRolePolicyOperationResponse.fromJson(
          unwrapPayload(
            (await _channelDio.get<String>(
                  '$path/operations/${operation.operationId}',
                )).data ??
                '',
          ),
        );
      } on DioException catch (e) {
        // 서버가 답했으면(4xx·5xx) 그 사유를 그대로 알린다. 연결이 끊긴 거면 작업은 이미
        // 받아졌으므로 결과를 모른다고 알린다.
        if (e.response != null) rethrow;
        throw const ChannelRolePolicyFailure(
          ChannelRolePolicyFailureKind.timedOut,
        );
      }
    }
    if (operation.succeeded) return operation;
    final detail = operation.errorMessage?.trim() ?? '';
    throw ChannelRolePolicyFailure(
      operation.isRunning
          ? ChannelRolePolicyFailureKind.timedOut
          : ChannelRolePolicyFailureKind.failed,
      detail: detail.isEmpty ? null : detail,
    );
  }
}
