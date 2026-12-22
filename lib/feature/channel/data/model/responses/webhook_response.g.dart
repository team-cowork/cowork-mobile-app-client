// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webhook_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WebhookResponse _$WebhookResponseFromJson(Map<String, dynamic> json) =>
    _WebhookResponse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isSecure: json['isSecure'] as bool? ?? false,
      executionPath: json['executionPath'] as String? ?? '',
      token: json['token'] as String?,
    );

Map<String, dynamic> _$WebhookResponseToJson(_WebhookResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'avatarUrl': instance.avatarUrl,
      'isActive': instance.isActive,
      'isSecure': instance.isSecure,
      'executionPath': instance.executionPath,
      'token': instance.token,
    };
