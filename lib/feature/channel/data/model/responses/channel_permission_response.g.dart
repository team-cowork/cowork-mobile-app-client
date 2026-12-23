// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_permission_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelPermissionResponse _$ChannelPermissionResponseFromJson(
  Map<String, dynamic> json,
) => _ChannelPermissionResponse(
  key: json['key'] as String,
  title: json['title'] as String? ?? '',
  description: json['description'] as String? ?? '',
);

Map<String, dynamic> _$ChannelPermissionResponseToJson(
  _ChannelPermissionResponse instance,
) => <String, dynamic>{
  'key': instance.key,
  'title': instance.title,
  'description': instance.description,
};
