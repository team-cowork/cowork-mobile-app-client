import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_participants_response.freezed.dart';
part 'voice_participants_response.g.dart';

/// `GET /voice/channels/{channelId}/participants` 응답.
///
/// 서버가 LiveKit 방을 직접 읽어 준 지금 참여자다. 아무도 없으면 빈 목록이다.
@freezed
abstract class VoiceParticipantsResponse with _$VoiceParticipantsResponse {
  const factory VoiceParticipantsResponse({
    @Default([]) List<VoiceParticipantResponse> participants,
  }) = _VoiceParticipantsResponse;

  factory VoiceParticipantsResponse.fromJson(Map<String, dynamic> json) =>
      _$VoiceParticipantsResponseFromJson(json);
}

/// 참여자 한 명. 이름은 주지 않아 user 서비스에서 따로 읽는다.
@freezed
abstract class VoiceParticipantResponse with _$VoiceParticipantResponse {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory VoiceParticipantResponse({required int userId}) =
      _VoiceParticipantResponse;

  factory VoiceParticipantResponse.fromJson(Map<String, dynamic> json) =>
      _$VoiceParticipantResponseFromJson(json);
}
