import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel_role_policy_response.freezed.dart';
part 'channel_role_policy_response.g.dart';

/// `GET /channels/{channelId}/role-policies` 응답 원소. 역할 하나의 채널 정책.
///
/// 정책이 없는 역할은 목록에 없다. 모든 권한이 역할 기본값을 따른다는 뜻이다.
@freezed
abstract class ChannelRolePolicyResponse with _$ChannelRolePolicyResponse {
  const factory ChannelRolePolicyResponse({
    required int roleId,

    /// 이 채널에서 덮어쓴 권한. true 는 허용, false 는 거부. 없는 키는 역할 기본값을 따른다.
    @Default({}) Map<String, bool> permissions,
  }) = _ChannelRolePolicyResponse;

  factory ChannelRolePolicyResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelRolePolicyResponseFromJson(json);
}
