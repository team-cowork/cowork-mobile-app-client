// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_shared_account_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateSharedAccountRequest _$UpdateSharedAccountRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateSharedAccountRequest(
  accountIdentifier: json['accountIdentifier'] as String?,
  credential: json['credential'] as String?,
  providerLabel: json['providerLabel'] as String?,
);

Map<String, dynamic> _$UpdateSharedAccountRequestToJson(
  _UpdateSharedAccountRequest instance,
) => <String, dynamic>{
  'accountIdentifier': ?instance.accountIdentifier,
  'credential': ?instance.credential,
  'providerLabel': ?instance.providerLabel,
};
