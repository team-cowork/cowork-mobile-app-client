import 'package:freezed_annotation/freezed_annotation.dart';

part 'upsert_channel_role_policy_request.freezed.dart';
part 'upsert_channel_role_policy_request.g.dart';

/// `PUT /channels/{channelId}/role-policies/{roleId}` 요청 본문.
///
/// 서버는 이 역할의 채널 정책을 [permissions] 로 통째로 바꾼다. 빠진 키는 역할 기본
/// 권한을 따른다.
@Freezed(fromJson: false, toJson: true)
abstract class UpsertChannelRolePolicyRequest
    with _$UpsertChannelRolePolicyRequest {
  const factory UpsertChannelRolePolicyRequest({
    /// 권한 키(`message_send` 등)별 허용(true)·거부(false). 하나 이상이어야 한다.
    required Map<String, bool> permissions,
  }) = _UpsertChannelRolePolicyRequest;
}
