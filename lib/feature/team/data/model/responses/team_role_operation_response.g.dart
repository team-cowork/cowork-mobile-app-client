// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_role_operation_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TeamRoleOperationResponse _$TeamRoleOperationResponseFromJson(
  Map<String, dynamic> json,
) => _TeamRoleOperationResponse(
  operationId: json['operationId'] as String,
  status: json['status'] as String? ?? 'PENDING',
  role: json['role'] == null
      ? null
      : TeamRoleResponse.fromJson(json['role'] as Map<String, dynamic>),
  errorMessage: json['errorMessage'] as String?,
);

Map<String, dynamic> _$TeamRoleOperationResponseToJson(
  _TeamRoleOperationResponse instance,
) => <String, dynamic>{
  'operationId': instance.operationId,
  'status': instance.status,
  'role': instance.role,
  'errorMessage': instance.errorMessage,
};
