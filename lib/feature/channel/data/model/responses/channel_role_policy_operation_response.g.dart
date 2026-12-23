// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_role_policy_operation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelRolePolicyOperationResponse
_$ChannelRolePolicyOperationResponseFromJson(Map<String, dynamic> json) =>
    _ChannelRolePolicyOperationResponse(
      operationId: json['operationId'] as String,
      status: json['status'] as String? ?? 'PENDING',
      permissions: (json['permissions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ),
      errorMessage: json['errorMessage'] as String?,
    );

Map<String, dynamic> _$ChannelRolePolicyOperationResponseToJson(
  _ChannelRolePolicyOperationResponse instance,
) => <String, dynamic>{
  'operationId': instance.operationId,
  'status': instance.status,
  'permissions': instance.permissions,
  'errorMessage': instance.errorMessage,
};
