// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'embed_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EmbedResponse _$EmbedResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_EmbedResponse', json, ($checkedConvert) {
      final val = _EmbedResponse(
        url: $checkedConvert('url', (v) => v as String),
        siteName: $checkedConvert('siteName', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String?),
        imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
        color: $checkedConvert('color', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$EmbedResponseToJson(_EmbedResponse instance) =>
    <String, dynamic>{
      'url': instance.url,
      'siteName': instance.siteName,
      'title': instance.title,
      'description': instance.description,
      'imageUrl': instance.imageUrl,
      'color': instance.color,
    };
