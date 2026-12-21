import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/presentation/blocs/channel_webhooks/channel_webhooks_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'webhook_test_server.dart';

void main() {
  const base = '/channel/channels/1/webhooks';

  /// [server] 로 목록을 읽어 둔 Bloc.
  Future<ChannelWebhooksBloc> loaded(FakeWebhookServer server) async {
    final bloc = ChannelWebhooksBloc(webhookRepositoryOf(server), channelId: 1)
      ..add(const ChannelWebhooksEvent.requested());
    await bloc.stream.firstWhere((state) => state is AsyncSuccess);
    addTearDown(bloc.close);
    return bloc;
  }

  ChannelWebhooksData dataOf(ChannelWebhooksBloc bloc) =>
      (bloc.state as AsyncSuccess<ChannelWebhooksData>).data;

  /// 이벤트를 넣고 그 웹훅의 요청이 끝날 때(busy 에서 빠질 때)까지 기다린다.
  Future<void> run(ChannelWebhooksBloc bloc, ChannelWebhooksEvent event) async {
    final done = bloc.stream
        .where((state) => state is AsyncSuccess<ChannelWebhooksData>)
        .map((state) => (state as AsyncSuccess<ChannelWebhooksData>).data)
        .firstWhere((data) => data.busy.isEmpty);
    bloc.add(event);
    await done;
  }

  test('목록을 못 읽으면 서버 사유로 실패한다', () async {
    final server = FakeWebhookServer()
      ..failing.add('GET $base')
      ..failure = (statusCode: 403, body: {'message': '채널 설정을 관리할 권한이 없습니다.'});
    final bloc = ChannelWebhooksBloc(webhookRepositoryOf(server), channelId: 1)
      ..add(const ChannelWebhooksEvent.requested());
    addTearDown(bloc.close);

    final state = await bloc.stream.firstWhere((s) => s is AsyncFailure);

    expect((state as AsyncFailure).message, '(403) 채널 설정을 관리할 권한이 없습니다.');
  });

  test('이름을 바꾸면 서버 답으로 목록을 고친다', () async {
    final server = FakeWebhookServer(
      webhooks: [
        webhookJson(),
        webhookJson(id: 2, name: '빌드'),
      ],
    );
    final bloc = await loaded(server);

    await run(bloc, const ChannelWebhooksEvent.renamed(2, '  릴리스 '));

    expect(server.bodies['PATCH $base/2'], {'name': '릴리스'});
    expect([for (final w in dataOf(bloc).webhooks) w.name], ['배포 알림', '릴리스']);
  });

  test('요청 중인 웹훅은 잠그고, 그 사이 들어온 같은 웹훅 변경은 버린다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final bloc = await loaded(server);
    final gate = Completer<void>();
    server.gate = gate.future;

    bloc.add(const ChannelWebhooksEvent.activeToggled(1, false));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<ChannelWebhooksData> && s.data.busy.contains(1),
    );
    bloc.add(const ChannelWebhooksEvent.deleted(1));
    await Future<void>.delayed(Duration.zero);
    gate.complete();
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<ChannelWebhooksData> && s.data.busy.isEmpty,
    );

    expect(server.calls, ['GET $base', 'PATCH $base/1']);
    expect(dataOf(bloc).webhooks.single.isActive, isFalse);
  });

  test('변경이 실패하면 목록은 두고 사유를 알린다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('PATCH $base/1')
      ..failure = (
        statusCode: 409,
        body: {'message': '보관된 채널의 웹훅은 변경할 수 없습니다.'},
      );
    final bloc = await loaded(server);
    final message = bloc.messages.first;

    await run(bloc, const ChannelWebhooksEvent.activeToggled(1, false));

    expect(await message, '(409) 보관된 채널의 웹훅은 변경할 수 없습니다.');
    expect(dataOf(bloc).webhooks.single.isActive, isTrue);
  });

  test('보안 모드를 켜면 새 비밀키를 secrets 로 한 번 내보내고 상태에는 두지 않는다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final bloc = await loaded(server);
    final secret = bloc.secrets.first;
    final message = bloc.messages.first;

    await run(bloc, const ChannelWebhooksEvent.securityModeToggled(1, true));

    expect(await secret, (webhookName: '배포 알림', secret: 'secret-1'));
    expect(await message, '보안 모드를 켰어요.');
    expect(dataOf(bloc).webhooks.single.isSecure, isTrue);
  });

  test('쿨다운에 걸리면 남은 초를 알리고, 다시 보낼 때는 새 멱등 키를 쓴다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('PUT $base/1/security-mode')
      ..failure = (statusCode: 429, body: cooldownBody);
    final bloc = await loaded(server);
    final message = bloc.messages.first;

    await run(bloc, const ChannelWebhooksEvent.securityModeToggled(1, true));
    expect(await message, '보안 모드는 12초 뒤에 다시 바꿀 수 있어요.');

    server.failing.clear();
    await run(bloc, const ChannelWebhooksEvent.securityModeToggled(1, true));

    final keys = server.keys.skip(1).toList();
    expect(keys, hasLength(2));
    expect(keys.first, isNot(keys.last));
  });

  test('응답 없이 실패한 보안 모드 요청은 같은 키로 다시 보낸다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('PUT $base/1/security-mode');
    final bloc = await loaded(server);

    await run(bloc, const ChannelWebhooksEvent.securityModeToggled(1, true));
    server.failing.clear();
    await run(bloc, const ChannelWebhooksEvent.securityModeToggled(1, true));

    final keys = server.keys.skip(1).toList();
    expect(keys.first, keys.last);
  });

  test('실행 URL 을 새로 발급하면 URL 을 바꾸고 알린다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final bloc = await loaded(server);
    final message = bloc.messages.first;

    await run(bloc, const ChannelWebhooksEvent.urlRotated(1));

    expect(dataOf(bloc).webhooks.single.url, contains('rotated-1'));
    expect(await message, startsWith('실행 URL을 새로 발급했어요.'));
  });

  test('삭제하면 목록에서 뺀다', () async {
    final server = FakeWebhookServer(
      webhooks: [webhookJson(), webhookJson(id: 2)],
    );
    final bloc = await loaded(server);

    await run(bloc, const ChannelWebhooksEvent.deleted(1));

    expect([for (final w in dataOf(bloc).webhooks) w.id], [2]);
  });

  test('URL 재발급이 409 로 거절되면 다시 보낼 때 새 키를, 5xx 면 같은 키를 쓴다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('POST $base/1/execution-id')
      ..failure = (statusCode: 409, body: {'message': '폐기된 요청'});
    final bloc = await loaded(server);

    await run(bloc, const ChannelWebhooksEvent.urlRotated(1));
    server.failure = (statusCode: 503, body: {'message': '준비 중'});
    await run(bloc, const ChannelWebhooksEvent.urlRotated(1));
    server.failing.clear();
    await run(bloc, const ChannelWebhooksEvent.urlRotated(1));

    final keys = server.keys.skip(1).toList();
    expect(keys[0], isNot(keys[1]));
    expect(keys[1], keys[2]);
  });

  test('이미 지워진 웹훅(404)을 지우면 목록에서 뺀다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()])
      ..failing.add('DELETE $base/1')
      ..failure = (statusCode: 404, body: {'message': '웹훅을 찾을 수 없습니다.'});
    final bloc = await loaded(server);

    await run(bloc, const ChannelWebhooksEvent.deleted(1));

    expect(dataOf(bloc).webhooks, isEmpty);
  });

  test('같은 id 를 다시 더하면 겹치지 않고 바꾼다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final bloc = await loaded(server);
    final first = dataOf(bloc).webhooks.single;

    bloc.add(ChannelWebhooksEvent.added(first));
    await Future<void>.delayed(Duration.zero);

    expect(dataOf(bloc).webhooks, [first]);
  });

  test('답을 기다리는 중에 닫혀도 예외 없이 끝난다', () async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    final bloc = ChannelWebhooksBloc(webhookRepositoryOf(server), channelId: 1)
      ..add(const ChannelWebhooksEvent.requested());
    await bloc.stream.firstWhere((state) => state is AsyncSuccess);
    final gate = Completer<void>();
    server.gate = gate.future;

    bloc.add(const ChannelWebhooksEvent.securityModeToggled(1, true));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<ChannelWebhooksData> && s.data.busy.contains(1),
    );
    final closing = bloc.close();
    gate.complete();

    await expectLater(closing, completes);
  });
}
