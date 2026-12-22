// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_permission_group_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RolePermissionGroupResponse _$RolePermissionGroupResponseFromJson(
  Map<String, dynamic> json,
) => _RolePermissionGroupResponse(
  title: json['title'] as String? ?? '',
  permissions:
      (json['permissions'] as List<dynamic>?)
          ?.map(
            (e) => RolePermissionResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$RolePermissionGroupResponseToJson(
  _RolePermissionGroupResponse instance,
) => <String, dynamic>{
  'title': instance.title,
  'permissions': instance.permissions,
};
