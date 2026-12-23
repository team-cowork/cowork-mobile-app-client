import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/responses/voice_join_response.dart';
import '../model/responses/voice_participants_response.dart';

/// 음성 채널 입장·퇴장 저장소. voice 서비스로 보낸다.
///
/// 실제 소리는 입장 응답의 토큰으로 LiveKit 방에서 주고받는다. 여기서는 서버에
/// 입장·퇴장을 알리고 참여자를 읽기만 한다.
class VoiceRepository {
  VoiceRepository(AuthRepository auth)
    : this.withDio(createAuthedDio(ApiService.voice, auth));

  VoiceRepository.withDio(this._voice);

  final Dio _voice;

  /// 음성 채널에 들어간다. 연결 권한이 없으면 403, 정원이 차면 409 로 던진다.
  Future<VoiceJoinResponse> join(int channelId) async {
    final body = (await _voice.post<String>(
      '/voice/channels/$channelId/join',
    )).data;
    return VoiceJoinResponse.fromJson(unwrapPayload(body ?? ''));
  }

  /// 음성 채널에서 나간다. 진행 중인 통화가 없으면 서버가 404 로 던진다.
  Future<void> leave(int channelId) =>
      _voice.post<String>('/voice/channels/$channelId/leave');

  /// 지금 음성 채널에 있는 사용자 id. 순서는 서버가 준 그대로다.
  Future<List<int>> fetchParticipants(int channelId) async {
    final body = (await _voice.get<String>(
      '/voice/channels/$channelId/participants',
    )).data;
    final response = VoiceParticipantsResponse.fromJson(
      unwrapPayload(body ?? ''),
    );
    return [for (final p in response.participants) p.userId];
  }
}
