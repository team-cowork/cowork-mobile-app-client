import 'package:cowork_app/feature/channel/data/model/requests/create_webhook_request.dart';
import 'package:cowork_app/feature/channel/data/model/requests/update_webhook_request.dart';
import 'package:cowork_app/feature/channel/data/repositories/webhook_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'webhook_test_server.dart';

void main() {
  const base = '/channel/channels/1/webhooks';

  test('목록을 읽고 실행 경로를 게이트웨이 주소 뒤에 붙여 URL 로 만든다', () async {
    final server = FakeWebhookServer(
      webhooks: [webhookJson(), webhookJson(id: 2, isSecure: true)],
    );

    final webhooks = await webhookRepositoryOf(server).fetchWebhooks(1);

    expect(server.calls, ['GET $base']);
    expect([for (final w in webhooks) w.id], [1, 2]);
    expect(
      webhooks.first.url,
      'https://example.test/api/chat/chat/webhooks/exec-1/sig/messages',
    );
    expect(webhooks.last.isSecure, isTrue);
  });

  test('만들 때 멱등 키를 싣고, 보안 모드면 비밀키를 함께 돌려준다', () async {
    final server = FakeWebhookServer();

    final issued = await webhookRepositoryOf(server).createWebhook(
      1,
      const CreateWebhookRequest(name: '배포', isSecure: true),
      idempotencyKey: 'key-1',
    );

    expect(server.calls, ['POST $base']);
    expect(server.keys, ['key-1']);
    expect(server.bodies['POST $base'], {'name': '배포', 'isSecure': true});
    expect(issued.webhook.name, '배포');
    expect(issued.secret, 'secret-100');
  });

  test('공개 모드로 만들면 비밀키가 없다', () async {
    final issued = await webhookRepositoryOf(FakeWebhookServer()).createWebhook(
      1,
      const CreateWebhookRequest(name: '배포', isSecure: false),
      idempotencyKey: 'key-1',
    );

    expect(issued.secret, isNull);
  });

  test('수정은 보낸 필드만 싣고 avatarUrl 은 보내지 않는다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);

    final webhook = await webhookRepositoryOf(
      server,
    ).updateWebhook(1, 1, const UpdateWebhookRequest(isActive: false));

    expect(server.bodies['PATCH $base/1'], {'isActive': false});
    expect(webhook.isActive, isFalse);
  });

  test('보안 모드를 켜면 새 비밀키를, 끄면 null 을 준다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final repository = webhookRepositoryOf(server);

    final on = await repository.changeSecurityMode(
      1,
      1,
      isSecure: true,
      idempotencyKey: 'k1',
    );
    final off = await repository.changeSecurityMode(
      1,
      1,
      isSecure: false,
      idempotencyKey: 'k2',
    );

    expect(server.bodies['PUT $base/1/security-mode'], {'isSecure': false});
    expect(server.keys, ['k1', 'k2']);
    expect((on.webhook.isSecure, on.secret), (true, 'secret-1'));
    expect((off.webhook.isSecure, off.secret), (false, null));
  });

  test('보안 모드 쿨다운 429 는 남은 초를 담은 WebhookModeCooldown 으로 던진다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('PUT $base/1/security-mode')
      ..failure = (statusCode: 429, body: cooldownBody);

    await expectLater(
      webhookRepositoryOf(
        server,
      ).changeSecurityMode(1, 1, isSecure: true, idempotencyKey: 'k'),
      throwsA(
        isA<WebhookModeCooldown>().having(
          (e) => e.retryAfterSeconds,
          'retryAfterSeconds',
          12,
        ),
      ),
    );
  });

  test('쿨다운이 아닌 429 는 DioException 그대로 던진다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('PUT $base/1/security-mode')
      ..failure = (statusCode: 429, body: {'message': '요청 한도 초과'});

    await expectLater(
      webhookRepositoryOf(
        server,
      ).changeSecurityMode(1, 1, isSecure: true, idempotencyKey: 'k'),
      throwsA(isA<DioException>()),
    );
  });

  test('실행 URL 재발급은 멱등 키를 싣고 새 URL 을 돌려준다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);

    final webhook = await webhookRepositoryOf(
      server,
    ).rotateExecutionId(1, 1, idempotencyKey: 'rotate');

    expect(server.calls, ['POST $base/1/execution-id']);
    expect(server.keys, ['rotate']);
    expect(webhook.url, endsWith('/webhooks/rotated-1/sig/messages'));
  });

  test('삭제는 DELETE 를 보낸다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);

    await webhookRepositoryOf(server).deleteWebhook(1, 1);

    expect(server.calls, ['DELETE $base/1']);
    expect(server.webhooks, isEmpty);
  });
}
