// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_account_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SharedAccountResponse _$SharedAccountResponseFromJson(
  Map<String, dynamic> json,
) => _SharedAccountResponse(
  id: (json['id'] as num).toInt(),
  provider: json['provider'] as String?,
  providerLabel: json['providerLabel'] as String?,
  displayName: json['displayName'] as String?,
  loginUrl: json['loginUrl'] as String?,
  accountIdentifier: json['accountIdentifier'] as String?,
  maskedCredential: json['maskedCredential'] as String?,
  connectedViaOAuth: json['connectedViaOAuth'] as bool? ?? false,
);

Map<String, dynamic> _$SharedAccountResponseToJson(
  _SharedAccountResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'provider': instance.provider,
  'providerLabel': instance.providerLabel,
  'displayName': instance.displayName,
  'loginUrl': instance.loginUrl,
  'accountIdentifier': instance.accountIdentifier,
  'maskedCredential': instance.maskedCredential,
  'connectedViaOAuth': instance.connectedViaOAuth,
};
