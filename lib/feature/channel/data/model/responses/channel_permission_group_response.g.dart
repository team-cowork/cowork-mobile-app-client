// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_permission_group_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelPermissionGroupResponse _$ChannelPermissionGroupResponseFromJson(
  Map<String, dynamic> json,
) => _ChannelPermissionGroupResponse(
  title: json['title'] as String? ?? '',
  permissions:
      (json['permissions'] as List<dynamic>?)
          ?.map(
            (e) =>
                ChannelPermissionResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$ChannelPermissionGroupResponseToJson(
  _ChannelPermissionGroupResponse instance,
) => <String, dynamic>{
  'title': instance.title,
  'permissions': instance.permissions,
};
