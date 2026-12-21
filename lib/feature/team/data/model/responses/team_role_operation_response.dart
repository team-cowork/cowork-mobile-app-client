import 'package:freezed_annotation/freezed_annotation.dart';

import 'team_role_response.dart';

part 'team_role_operation_response.freezed.dart';
part 'team_role_operation_response.g.dart';

/// 역할 작업(만들기·수정·삭제·부여·회수) 응답이자
/// `GET /teams/{teamId}/role-operations/{operationId}` 응답.
///
/// 서버는 역할 변경을 바로 하지 않고 작업으로 받아 둔 뒤(202) 따로 처리한다. 요청한
/// 사람만 [operationId] 로 결과를 읽을 수 있다.
@freezed
abstract class TeamRoleOperationResponse with _$TeamRoleOperationResponse {
  const TeamRoleOperationResponse._();

  const factory TeamRoleOperationResponse({
    required String operationId,

    /// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
    @Default('PENDING') String status,

    /// 만들기·수정이 성공하면 바뀐 역할. 그 밖에는 null.
    TeamRoleResponse? role,

    /// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
    String? errorMessage,
  }) = _TeamRoleOperationResponse;

  factory TeamRoleOperationResponse.fromJson(Map<String, dynamic> json) =>
      _$TeamRoleOperationResponseFromJson(json);

  /// 아직 처리 중인지. 이때만 다시 읽는다.
  bool get isRunning => status == 'PENDING' || status == 'PROCESSING';

  bool get succeeded => status == 'SUCCEEDED';
}
