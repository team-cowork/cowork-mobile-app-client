// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_webhook_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateWebhookRequest _$UpdateWebhookRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateWebhookRequest(
  name: json['name'] as String?,
  isActive: json['isActive'] as bool?,
);

Map<String, dynamic> _$UpdateWebhookRequestToJson(
  _UpdateWebhookRequest instance,
) => <String, dynamic>{'name': ?instance.name, 'isActive': ?instance.isActive};
