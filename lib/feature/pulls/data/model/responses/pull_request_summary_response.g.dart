// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pull_request_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PullRequestSummaryResponse _$PullRequestSummaryResponseFromJson(
  Map<String, dynamic> json,
) => _PullRequestSummaryResponse(
  number: (json['number'] as num).toInt(),
  title: json['title'] as String? ?? '',
  author: json['author'] as String? ?? '',
  draft: json['draft'] as bool? ?? false,
  htmlUrl: json['htmlUrl'] as String? ?? '',
  labels:
      (json['labels'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PullRequestSummaryResponseToJson(
  _PullRequestSummaryResponse instance,
) => <String, dynamic>{
  'number': instance.number,
  'title': instance.title,
  'author': instance.author,
  'draft': instance.draft,
  'htmlUrl': instance.htmlUrl,
  'labels': instance.labels,
  'createdAt': instance.createdAt.toIso8601String(),
};
