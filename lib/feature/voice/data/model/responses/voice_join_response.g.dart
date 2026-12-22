// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_join_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VoiceJoinResponse _$VoiceJoinResponseFromJson(Map<String, dynamic> json) =>
    _VoiceJoinResponse(
      token: json['token'] as String? ?? '',
      livekitUrl: json['livekit_url'] as String? ?? '',
      bitrate: (json['bitrate'] as num?)?.toInt(),
    );

Map<String, dynamic> _$VoiceJoinResponseToJson(_VoiceJoinResponse instance) =>
    <String, dynamic>{
      'token': instance.token,
      'livekit_url': instance.livekitUrl,
      'bitrate': instance.bitrate,
    };
