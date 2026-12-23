import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel_role_policy_operation_response.freezed.dart';
part 'channel_role_policy_operation_response.g.dart';

/// 채널 역할 정책 설정·삭제 응답이자
/// `GET /channels/{channelId}/role-policies/{roleId}/operations/{operationId}` 응답.
///
/// 서버는 정책을 바로 바꾸지 않고 작업으로 받아 둔 뒤(202) 따로 처리한다.
@freezed
abstract class ChannelRolePolicyOperationResponse
    with _$ChannelRolePolicyOperationResponse {
  const ChannelRolePolicyOperationResponse._();

  const factory ChannelRolePolicyOperationResponse({
    required String operationId,

    /// `PENDING` / `PROCESSING` / `SUCCEEDED` / `FAILED`.
    @Default('PENDING') String status,

    /// 설정이 성공하면 저장된 정책. 삭제나 실패면 null.
    Map<String, bool>? permissions,

    /// 실패했을 때 서버가 준 사유. 사용자에게 그대로 보여 준다.
    String? errorMessage,
  }) = _ChannelRolePolicyOperationResponse;

  factory ChannelRolePolicyOperationResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$ChannelRolePolicyOperationResponseFromJson(json);

  /// 아직 처리 중인지. 이때만 다시 읽는다.
  bool get isRunning => status == 'PENDING' || status == 'PROCESSING';

  bool get succeeded => status == 'SUCCEEDED';
}
