// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_permission_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RolePermissionResponse _$RolePermissionResponseFromJson(
  Map<String, dynamic> json,
) => _RolePermissionResponse(
  key: json['key'] as String,
  title: json['title'] as String? ?? '',
  description: json['description'] as String? ?? '',
);

Map<String, dynamic> _$RolePermissionResponseToJson(
  _RolePermissionResponse instance,
) => <String, dynamic>{
  'key': instance.key,
  'title': instance.title,
  'description': instance.description,
};
