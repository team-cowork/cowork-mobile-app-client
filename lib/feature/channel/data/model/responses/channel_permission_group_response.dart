import 'package:freezed_annotation/freezed_annotation.dart';

import 'channel_permission_response.dart';

part 'channel_permission_group_response.freezed.dart';
part 'channel_permission_group_response.g.dart';

/// `GET /preferences/role-permissions?channelType=` 응답 원소. 함께 보일 권한 묶음.
///
/// 서버가 그룹과 권한을 화면 표시 순서대로 준다.
@freezed
abstract class ChannelPermissionGroupResponse
    with _$ChannelPermissionGroupResponse {
  const factory ChannelPermissionGroupResponse({
    @Default('') String title,
    @Default([]) List<ChannelPermissionResponse> permissions,
  }) = _ChannelPermissionGroupResponse;

  factory ChannelPermissionGroupResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelPermissionGroupResponseFromJson(json);
}
