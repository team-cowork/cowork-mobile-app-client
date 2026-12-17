// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReactionResponse _$ReactionResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ReactionResponse', json, ($checkedConvert) {
      final val = _ReactionResponse(
        emoji: $checkedConvert('emoji', (v) => v as String),
        count: $checkedConvert(
          'count',
          (v) => (v as num?)?.toInt() ?? 0,
          readValue: _readCount,
        ),
        myReaction: $checkedConvert('myReaction', (v) => v as bool? ?? false),
        userIds: $checkedConvert(
          'userIds',
          (v) => (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReactionResponseToJson(_ReactionResponse instance) =>
    <String, dynamic>{
      'emoji': instance.emoji,
      'count': instance.count,
      'myReaction': instance.myReaction,
      'userIds': instance.userIds,
    };
