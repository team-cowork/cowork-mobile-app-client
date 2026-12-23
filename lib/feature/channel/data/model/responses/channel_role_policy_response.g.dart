// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_role_policy_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelRolePolicyResponse _$ChannelRolePolicyResponseFromJson(
  Map<String, dynamic> json,
) => _ChannelRolePolicyResponse(
  roleId: (json['roleId'] as num).toInt(),
  permissions:
      (json['permissions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const {},
);

Map<String, dynamic> _$ChannelRolePolicyResponseToJson(
  _ChannelRolePolicyResponse instance,
) => <String, dynamic>{
  'roleId': instance.roleId,
  'permissions': instance.permissions,
};
