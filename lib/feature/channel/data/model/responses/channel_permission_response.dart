import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel_permission_response.freezed.dart';
part 'channel_permission_response.g.dart';

/// 권한 목록의 권한 하나. `ChannelPermissionGroupResponse` 안에 온다.
@freezed
abstract class ChannelPermissionResponse with _$ChannelPermissionResponse {
  const factory ChannelPermissionResponse({
    /// 정책 `permissions` 의 키(`message_send` 등).
    required String key,
    @Default('') String title,
    @Default('') String description,
  }) = _ChannelPermissionResponse;

  factory ChannelPermissionResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelPermissionResponseFromJson(json);
}
