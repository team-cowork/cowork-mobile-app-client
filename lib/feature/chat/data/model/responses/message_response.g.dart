// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MessageResponse _$MessageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_MessageResponse', json, ($checkedConvert) {
  final val = _MessageResponse(
    id: $checkedConvert('_id', (v) => v as String),
    channelId: $checkedConvert('channelId', (v) => (v as num).toInt()),
    authorId: $checkedConvert('authorId', (v) => (v as num?)?.toInt()),
    webhook: $checkedConvert(
      'webhook',
      (v) => v == null
          ? null
          : WebhookAuthorResponse.fromJson(v as Map<String, dynamic>),
    ),
    content: $checkedConvert('content', (v) => v as String? ?? ''),
    type: $checkedConvert('type', (v) => v as String? ?? 'TEXT'),
    attachments: $checkedConvert(
      'attachments',
      (v) =>
          (v as List<dynamic>?)
              ?.map(
                (e) => AttachmentResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    ),
    embeds: $checkedConvert(
      'embeds',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => EmbedResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    parentMessageId: $checkedConvert('parentMessageId', (v) => v as String?),
    clientMessageId: $checkedConvert('clientMessageId', (v) => v as String?),
    isPinned: $checkedConvert('isPinned', (v) => v as bool? ?? false),
    reactions: $checkedConvert(
      'reactions',
      (v) =>
          (v as List<dynamic>?)
              ?.map((e) => ReactionResponse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    ),
  );
  return val;
}, fieldKeyMap: const {'id': '_id'});

Map<String, dynamic> _$MessageResponseToJson(_MessageResponse instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'channelId': instance.channelId,
      'authorId': instance.authorId,
      'webhook': instance.webhook,
      'content': instance.content,
      'type': instance.type,
      'attachments': instance.attachments,
      'embeds': instance.embeds,
      'createdAt': instance.createdAt.toIso8601String(),
      'parentMessageId': instance.parentMessageId,
      'clientMessageId': instance.clientMessageId,
      'isPinned': instance.isPinned,
      'reactions': instance.reactions,
    };
