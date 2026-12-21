// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_repo_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubRepoSummaryResponse _$GithubRepoSummaryResponseFromJson(
  Map<String, dynamic> json,
) => _GithubRepoSummaryResponse(
  fullName: json['fullName'] as String,
  htmlUrl: json['htmlUrl'] as String,
  isPrivate: json['private'] as bool? ?? false,
);

Map<String, dynamic> _$GithubRepoSummaryResponseToJson(
  _GithubRepoSummaryResponse instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'htmlUrl': instance.htmlUrl,
  'private': instance.isPrivate,
};
