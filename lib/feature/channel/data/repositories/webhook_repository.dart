import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../../domain/webhook.dart';
import '../model/requests/create_webhook_request.dart';
import '../model/requests/update_webhook_request.dart';
import '../model/requests/webhook_security_mode_request.dart';
import '../model/responses/webhook_response.dart';

/// 비밀키를 새로 받을 수 있는 요청(생성·보안 모드 변경)의 결과.
///
/// [secret] 은 보안 모드를 켜서 비밀키가 새로 발급됐을 때만 있다.
typedef IssuedWebhook = ({Webhook webhook, String? secret});

/// 채널 웹훅 저장소.
///
/// 웹훅은 preference 서비스가 맡지만 게이트웨이는 `/api/channel/channels/{id}/webhooks`
/// 로 받는다(Swagger 경로별 servers). 그래서 channel 서비스 dio 를 쓴다.
///
/// 생성·보안 모드 변경·실행 URL 재발급은 `Idempotency-Key` 헤더가 필수다. 같은 키로 다시
/// 보내면 서버가 처음 결과를 돌려주므로, 응답을 못 받고 재시도할 때는 호출부가 같은 키를
/// 다시 넘긴다.
class WebhookRepository {
  WebhookRepository(AuthRepository auth)
    : this.withDio(
        // 생성·재발급 응답에 서명된 실행 주소와 비밀키가 들어 있다.
        createAuthedDio(ApiService.channel, auth, logResponseBody: false),
      );

  WebhookRepository.withDio(this._dio);

  final Dio _dio;

  /// 실행 경로를 붙일 게이트웨이 주소.
  Uri get _gateway => Uri.parse(_dio.options.baseUrl);

  Future<List<Webhook>> fetchWebhooks(int channelId) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>(_path(channelId))).data ?? '',
    ))
      WebhookResponse.fromJson(json).toWebhook(_gateway),
  ];

  Future<IssuedWebhook> createWebhook(
    int channelId,
    CreateWebhookRequest request, {
    required String idempotencyKey,
  }) async => _issued(
    await _dio.post<String>(
      _path(channelId),
      data: request.toJson(),
      options: _idempotent(idempotencyKey),
    ),
  );

  Future<Webhook> updateWebhook(
    int channelId,
    int webhookId,
    UpdateWebhookRequest request,
  ) async => _webhook(
    await _dio.patch<String>(
      _path(channelId, webhookId),
      data: request.toJson(),
    ),
  );

  /// 보안 모드를 바꾼다. 켜면 새 비밀키가 [IssuedWebhook.secret] 에 온다.
  ///
  /// 바꾼 지 얼마 안 돼 서버가 막으면 [WebhookModeCooldown] 을 던진다. 그 밖의 실패는
  /// 그대로 던진다.
  Future<IssuedWebhook> changeSecurityMode(
    int channelId,
    int webhookId, {
    required bool isSecure,
    required String idempotencyKey,
  }) async {
    try {
      return _issued(
        await _dio.put<String>(
          '${_path(channelId, webhookId)}/security-mode',
          data: WebhookSecurityModeRequest(isSecure: isSecure).toJson(),
          options: _idempotent(idempotencyKey),
        ),
      );
    } on DioException catch (e) {
      final cooldown = _cooldownOf(e);
      if (cooldown == null) rethrow;
      throw cooldown;
    }
  }

  /// 실행 URL 을 새로 발급한다. 이전 URL 은 곧 막힌다.
  Future<Webhook> rotateExecutionId(
    int channelId,
    int webhookId, {
    required String idempotencyKey,
  }) async => _webhook(
    await _dio.post<String>(
      '${_path(channelId, webhookId)}/execution-id',
      options: _idempotent(idempotencyKey),
    ),
  );

  Future<void> deleteWebhook(int channelId, int webhookId) =>
      _dio.delete<String>(_path(channelId, webhookId));

  static String _path(int channelId, [int? webhookId]) =>
      '/channels/$channelId/webhooks${webhookId == null ? '' : '/$webhookId'}';

  static Options _idempotent(String key) =>
      Options(headers: {'Idempotency-Key': key});

  WebhookResponse _responseOf(Response<String> response) =>
      WebhookResponse.fromJson(unwrapPayload(response.data ?? ''));

  Webhook _webhook(Response<String> response) =>
      _responseOf(response).toWebhook(_gateway);

  IssuedWebhook _issued(Response<String> response) {
    final body = _responseOf(response);
    final secret = body.token;
    return (
      webhook: body.toWebhook(_gateway),
      secret: secret == null || secret.isEmpty ? null : secret,
    );
  }

  /// 429 본문의 `data.reason` 이 `MODE_CHANGE_COOLDOWN` 이면 남은 시간을 담아 돌려준다.
  /// 그냥 요청이 많아 막힌 429 는 null.
  static WebhookModeCooldown? _cooldownOf(DioException e) {
    final response = e.response;
    if (response?.statusCode != 429) return null;
    try {
      final decoded = jsonDecode(response?.data?.toString() ?? '');
      if (decoded is! Map) return null;
      final data = decoded['data'];
      if (data is! Map || data['reason'] != 'MODE_CHANGE_COOLDOWN') return null;
      final seconds = data['retryAfterSeconds'];
      return WebhookModeCooldown(
        seconds is int && seconds > 0 ? seconds : null,
      );
    } on FormatException {
      // 본문이 JSON 이 아니면 쿨다운인지 알 수 없어 원래 오류로 둔다.
      return null;
    }
  }
}

/// 멱등 요청이 [error] 로 실패했을 때 재시도에 같은 `Idempotency-Key` 를 써도 되는지.
///
/// 응답을 못 받았거나(서버가 처리했을 수도 있다) 5xx 면 같은 키로 다시 보내, 서버가 처리한
/// 결과(비밀키 포함)를 다시 받게 한다. 그 밖의 거절(409 키 재사용·폐기, 쿨다운 등)은 같은
/// 키로 보내도 같은 거절이 돌아올 수 있어 새 키를 쓴다.
bool keepsIdempotencyKey(Object error) {
  if (error is! DioException) return false;
  final status = error.response?.statusCode;
  return status == null || status >= 500;
}

/// 보안 모드를 바꾼 지 얼마 안 돼 서버가 다시 바꾸지 못하게 막았다.
class WebhookModeCooldown implements Exception {
  const WebhookModeCooldown(this.retryAfterSeconds);

  /// 다시 바꿀 수 있을 때까지 남은 초. 서버가 안 주면 null.
  final int? retryAfterSeconds;

  @override
  String toString() => 'WebhookModeCooldown($retryAfterSeconds)';
}
