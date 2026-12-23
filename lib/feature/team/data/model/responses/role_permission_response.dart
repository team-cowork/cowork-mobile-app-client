import 'package:freezed_annotation/freezed_annotation.dart';

part 'role_permission_response.freezed.dart';
part 'role_permission_response.g.dart';

/// 역할 권한 카탈로그의 권한 하나. `RolePermissionGroupResponse` 안에 온다.
@freezed
abstract class RolePermissionResponse with _$RolePermissionResponse {
  const factory RolePermissionResponse({
    /// 역할의 `permissions` 키(`manage_team` 등).
    required String key,
    @Default('') String title,
    @Default('') String description,
  }) = _RolePermissionResponse;

  factory RolePermissionResponse.fromJson(Map<String, dynamic> json) =>
      _$RolePermissionResponseFromJson(json);
}
