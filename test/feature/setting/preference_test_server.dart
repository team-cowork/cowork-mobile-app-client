import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// 팀·채널 세부 설정 테스트용 가짜 서버.
///
/// preference 서비스처럼 PUT 은 보낸 항목만 덮어쓰고 저장된 설정 전체를 돌려준다.
/// 채널 10 의 종류는 [channelViewType] 으로 정한다. 받은 요청을 `METHOD 경로` 로
/// 적어 둔다.
class FakePreferenceServer implements HttpClientAdapter {
  /// 팀 1 의 세부 설정. 처음에는 아무것도 정하지 않았다.
  final team = <String, dynamic>{'agent_access_allowed': true};

  /// 채널 10 의 텍스트 채널 설정.
  final textChannel = <String, dynamic>{};

  /// 채널 10 의 음성 채널 설정.
  final voiceChannel = <String, dynamic>{};

  /// `GET /channels/10` 이 돌려줄 `viewType`.
  String channelViewType = 'TEXT';

  final calls = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  /// 요청별로 걸어 두면 그 상태 코드와 사유(preference 형식 `error`)로 거절한다.
  final rejections = <String, (int, String)>{};

  /// 요청별로 걸어 두면 그 요청 한 번만 이 Future 가 끝날 때까지 붙잡고, 같이 걸어 둔
  /// [rejectionsOnce] 가 있으면 그것으로 거절한다. 늦게 실패하는 요청을 흉내 낸다.
  final gatesOnce = <String, Future<void>>{};
  final rejectionsOnce = <String, (int, String)>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final call =
        '${options.method} ${options.uri.path.replaceFirst('/api', '')}';
    calls.add(call);
    Map<String, dynamic>? sent;
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((c) => c).toList();
      if (bytes.isNotEmpty) {
        sent = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        bodies[call] = sent;
      }
    }
    final gate = gatesOnce.remove(call);
    final once = rejectionsOnce.remove(call);
    await gate;
    if (once ?? rejections[call] case (final status, final reason)) {
      return _json({'error': reason}, status);
    }

    return switch (call) {
      'GET /channels/10' => _json({
        'id': 10,
        'name': '백엔드',
        'viewType': channelViewType,
        'teamId': 1,
      }),
      'GET /preferences/team/1' => _json(team),
      'PUT /preferences/team/1' => _json(team..addAll(sent!)),
      'GET /preferences/text-channel/10' => _json(textChannel),
      'PUT /preferences/text-channel/10' => _json(textChannel..addAll(sent!)),
      'GET /preferences/voice-channel/10' => _json(voiceChannel),
      'PUT /preferences/voice-channel/10' => _json(voiceChannel..addAll(sent!)),
      _ => _json({'error': 'not found'}, 404),
    };
  }

  static ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

Dio preferenceDio(FakePreferenceServer server) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = server;
