// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slash_command_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$SlashCommandRequestToJson(
  _SlashCommandRequest instance,
) => <String, dynamic>{
  'command': instance.command,
  'payload': instance.payload.toJson(),
};

Map<String, dynamic> _$GithubIssueCommandPayloadToJson(
  _GithubIssueCommandPayload instance,
) => <String, dynamic>{
  'projectId': instance.projectId,
  'title': instance.title,
  'body': ?instance.body,
};
