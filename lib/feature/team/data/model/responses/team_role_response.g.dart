// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_role_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TeamRoleResponse _$TeamRoleResponseFromJson(Map<String, dynamic> json) =>
    _TeamRoleResponse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      colorHex: json['colorHex'] as String? ?? '#99AAB5',
      priority: (json['priority'] as num?)?.toInt() ?? 0,
      isDefault: json['isDefault'] as bool? ?? false,
      permissions:
          (json['permissions'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, e as bool),
          ) ??
          const {},
    );

Map<String, dynamic> _$TeamRoleResponseToJson(_TeamRoleResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'colorHex': instance.colorHex,
      'priority': instance.priority,
      'isDefault': instance.isDefault,
      'permissions': instance.permissions,
    };
