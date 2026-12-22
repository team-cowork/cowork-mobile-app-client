import 'package:freezed_annotation/freezed_annotation.dart';

import 'role_permission_response.dart';

part 'role_permission_group_response.freezed.dart';
part 'role_permission_group_response.g.dart';

/// `GET /preferences/role-permissions` 응답 원소. 화면에 함께 보일 권한 묶음.
///
/// 서버가 그룹과 권한을 화면 표시 순서대로 준다.
@freezed
abstract class RolePermissionGroupResponse with _$RolePermissionGroupResponse {
  const factory RolePermissionGroupResponse({
    @Default('') String title,
    @Default([]) List<RolePermissionResponse> permissions,
  }) = _RolePermissionGroupResponse;

  factory RolePermissionGroupResponse.fromJson(Map<String, dynamic> json) =>
      _$RolePermissionGroupResponseFromJson(json);
}
