// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_shared_account_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateSharedAccountRequest _$CreateSharedAccountRequestFromJson(
  Map<String, dynamic> json,
) => _CreateSharedAccountRequest(
  provider: json['provider'] as String,
  providerLabel: json['providerLabel'] as String?,
  accountIdentifier: json['accountIdentifier'] as String?,
  credential: json['credential'] as String?,
);

Map<String, dynamic> _$CreateSharedAccountRequestToJson(
  _CreateSharedAccountRequest instance,
) => <String, dynamic>{
  'provider': instance.provider,
  'providerLabel': ?instance.providerLabel,
  'accountIdentifier': ?instance.accountIdentifier,
  'credential': ?instance.credential,
};
