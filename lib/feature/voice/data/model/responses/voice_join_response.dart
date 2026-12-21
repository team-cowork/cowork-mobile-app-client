import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_join_response.freezed.dart';
part 'voice_join_response.g.dart';

/// `POST /voice/channels/{channelId}/join` 응답.
///
/// [token] 과 [livekitUrl] 로 LiveKit 방에 들어간다. 토큰에는 서버가 정한 말하기
/// 권한이 담겨 있어, 마이크를 켤 수 있는지는 방에 들어간 뒤 LiveKit 이 알려 준다.
@freezed
abstract class VoiceJoinResponse with _$VoiceJoinResponse {
  // 빠진 필드도 빈 값으로 받은 뒤 fromJson 에서 한꺼번에 검사한다.
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory VoiceJoinResponse({
    @Default('') String token,
    @JsonKey(name: 'livekit_url') @Default('') String livekitUrl,
    @Default('') String sessionId,

    /// 마이크 송출 bps. null 이면 LiveKit 기본값을 쓴다.
    int? bitrate,
  }) = _VoiceJoinResponse;

  /// 토큰이나 주소가 비면 던진다. 빈 값으로 연결하면 LiveKit 이 알아보기 어려운
  /// 오류를 내기 때문에 여기서 먼저 막는다.
  factory VoiceJoinResponse.fromJson(Map<String, dynamic> json) {
    final response = _$VoiceJoinResponseFromJson(json);
    if (response.token.isEmpty || response.livekitUrl.isEmpty) {
      throw const FormatException('음성 채널 입장 응답에 token/livekit_url 이 없습니다.');
    }
    return response;
  }
}
