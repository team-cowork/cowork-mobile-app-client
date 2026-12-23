// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProjectDetailResponse _$ProjectDetailResponseFromJson(
  Map<String, dynamic> json,
) => _ProjectDetailResponse(
  id: (json['id'] as num).toInt(),
  teamId: (json['teamId'] as num).toInt(),
  name: json['name'] as String? ?? '',
  description: json['description'] as String?,
);

Map<String, dynamic> _$ProjectDetailResponseToJson(
  _ProjectDetailResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'teamId': instance.teamId,
  'name': instance.name,
  'description': instance.description,
};
