import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/channel/data/repositories/webhook_repository.dart';
import 'package:dio/dio.dart';

/// 웹훅 관리 API 를 흉내 내는 가짜 게이트웨이. 채널은 하나(1)만 있다.
///
/// 받은 요청을 `METHOD 경로` 로, 멱등 키를 [keys] 에 적어 둔다. 같은 키로 다시 만들면
/// 처음 만든 웹훅을 그대로 돌려준다.
class FakeWebhookServer implements HttpClientAdapter {
  FakeWebhookServer({List<Map<String, dynamic>>? webhooks})
    : webhooks = webhooks ?? [];

  final List<Map<String, dynamic>> webhooks;

  final calls = <String>[];
  final bodies = <String, Object?>{};

  /// 요청마다 받은 `Idempotency-Key`. 없으면 null.
  final keys = <String?>[];

  /// 이 요청들에는 [failure] 를 돌려준다. (예: `PUT /channel/channels/1/webhooks/1/security-mode`)
  final failing = <String>{};
  ({int statusCode, Object body}) failure = (
    statusCode: 500,
    body: {'message': '서버가 거절했다'},
  );

  /// 걸어 두면 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? gate;

  int _nextId = 100;
  final _createdByKey = <String, Map<String, dynamic>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? const <int>[]
        : (await requestStream.toList()).expand((chunk) => chunk).toList();
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    keys.add(options.headers['Idempotency-Key'] as String?);
    final body = bytes.isEmpty
        ? null
        : jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    bodies[call] = body;
    await gate;

    if (failing.contains(call)) {
      return _json(failure.body, failure.statusCode);
    }

    const base = '/channel/channels/1/webhooks';
    if (call == 'GET $base') return _ok(webhooks);
    if (call == 'POST $base') {
      final key = keys.last!;
      final created = _createdByKey.putIfAbsent(key, () {
        final id = _nextId++;
        final webhook = webhookJson(
          id: id,
          name: body!['name'] as String,
          isSecure: body['isSecure'] as bool,
        );
        webhooks.add(webhook);
        return {
          ...webhook,
          'token': body['isSecure'] == true ? 'secret-$id' : null,
        };
      });
      return _ok(created, 201);
    }

    final match = RegExp(
      r'^(\w+) /channel/channels/1/webhooks/(\d+)(/[\w-]+)?$',
    ).firstMatch(call);
    final webhook = match == null
        ? null
        : webhooks
              .where((w) => w['id'] == int.parse(match.group(2)!))
              .firstOrNull;
    if (match == null || webhook == null) {
      return _json({'message': '없는 경로: $call'}, 404);
    }
    switch ((match.group(1), match.group(3))) {
      case ('PATCH', null):
        webhook.addAll(body!);
        return _ok(webhook);
      case ('DELETE', null):
        webhooks.remove(webhook);
        return ResponseBody.fromString('', 204);
      case ('PUT', '/security-mode'):
        final isSecure = body!['isSecure'] as bool;
        webhook['isSecure'] = isSecure;
        return _ok({
          ...webhook,
          'token': isSecure ? 'secret-${webhook['id']}' : null,
        });
      case ('POST', '/execution-id'):
        webhook['executionPath'] =
            '/api/chat/chat/webhooks/rotated-${webhook['id']}/sig/messages';
        return _ok(webhook);
    }
    return _json({'message': '없는 경로: $call'}, 404);
  }

  static ResponseBody _ok(Object? data, [int statusCode = 200]) => _json({
    'status': '$statusCode',
    'code': statusCode,
    'message': 'OK',
    'data': data,
  }, statusCode);

  static ResponseBody _json(Object body, [int statusCode = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

/// 서버 웹훅 응답 하나. token 은 조회 응답처럼 null 이다.
Map<String, dynamic> webhookJson({
  int id = 1,
  String name = '배포 알림',
  bool isSecure = false,
  bool isActive = true,
}) => {
  'id': id,
  'executionId': '00000000-0000-4000-8000-00000000000$id',
  'executionPath': '/api/chat/chat/webhooks/exec-$id/sig/messages',
  'channelId': 1,
  'name': name,
  'avatarUrl': null,
  'isActive': isActive,
  'isSecure': isSecure,
  'token': null,
  'createdBy': 1,
  'createdAt': '2026-12-01T00:00:00Z',
  'updatedAt': '2026-12-01T00:00:00Z',
};

/// 보안 모드 쿨다운 429 본문.
const cooldownBody = {
  'status': '429 TOO_MANY_REQUESTS',
  'code': 429,
  'message': '보안 모드는 잠시 후 다시 변경할 수 있습니다.',
  'data': {
    'reason': 'MODE_CHANGE_COOLDOWN',
    'retryAfterSeconds': 12,
    'nextAllowedAt': '2026-12-21T00:00:30Z',
  },
};

/// [server] 로 요청을 보내는 웹훅 저장소. 게이트웨이 주소는 `https://example.test/api`.
WebhookRepository webhookRepositoryOf(FakeWebhookServer server) =>
    WebhookRepository.withDio(
      Dio(
        BaseOptions(
          baseUrl: 'https://example.test/api/channel',
          contentType: Headers.jsonContentType,
          responseType: ResponseType.plain,
        ),
      )..httpClientAdapter = server,
    );
