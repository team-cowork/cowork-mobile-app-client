// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pull_request_file_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PullRequestFileResponse _$PullRequestFileResponseFromJson(
  Map<String, dynamic> json,
) => _PullRequestFileResponse(
  filename: json['filename'] as String,
  status: json['status'] as String? ?? 'modified',
  additions: (json['additions'] as num?)?.toInt() ?? 0,
  deletions: (json['deletions'] as num?)?.toInt() ?? 0,
  patch: json['patch'] as String?,
);

Map<String, dynamic> _$PullRequestFileResponseToJson(
  _PullRequestFileResponse instance,
) => <String, dynamic>{
  'filename': instance.filename,
  'status': instance.status,
  'additions': instance.additions,
  'deletions': instance.deletions,
  'patch': instance.patch,
};
