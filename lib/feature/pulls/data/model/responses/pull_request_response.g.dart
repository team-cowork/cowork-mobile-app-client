// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pull_request_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PullRequestResponse _$PullRequestResponseFromJson(Map<String, dynamic> json) =>
    _PullRequestResponse(
      number: (json['number'] as num).toInt(),
      title: json['title'] as String? ?? '',
      body: json['body'] as String?,
      author: json['author'] as String? ?? '',
      state: json['state'] as String? ?? 'open',
      mergeable: json['mergeable'] as bool?,
      reviewDecision: json['reviewDecision'] as String?,
      headRef: json['headRef'] as String? ?? '',
      baseRef: json['baseRef'] as String? ?? '',
      htmlUrl: json['htmlUrl'] as String? ?? '',
    );

Map<String, dynamic> _$PullRequestResponseToJson(
  _PullRequestResponse instance,
) => <String, dynamic>{
  'number': instance.number,
  'title': instance.title,
  'body': instance.body,
  'author': instance.author,
  'state': instance.state,
  'mergeable': instance.mergeable,
  'reviewDecision': instance.reviewDecision,
  'headRef': instance.headRef,
  'baseRef': instance.baseRef,
  'htmlUrl': instance.htmlUrl,
};
