// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_participants_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VoiceParticipantsResponse _$VoiceParticipantsResponseFromJson(
  Map<String, dynamic> json,
) => _VoiceParticipantsResponse(
  participants:
      (json['participants'] as List<dynamic>?)
          ?.map(
            (e) => VoiceParticipantResponse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

Map<String, dynamic> _$VoiceParticipantsResponseToJson(
  _VoiceParticipantsResponse instance,
) => <String, dynamic>{'participants': instance.participants};

_VoiceParticipantResponse _$VoiceParticipantResponseFromJson(
  Map<String, dynamic> json,
) => _VoiceParticipantResponse(userId: (json['user_id'] as num).toInt());

Map<String, dynamic> _$VoiceParticipantResponseToJson(
  _VoiceParticipantResponse instance,
) => <String, dynamic>{'user_id': instance.userId};
