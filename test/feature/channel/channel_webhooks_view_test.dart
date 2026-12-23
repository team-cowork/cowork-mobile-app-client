import 'package:cowork_app/feature/channel/data/repositories/webhook_repository.dart';
import 'package:cowork_app/feature/channel/presentation/views/channel_webhooks_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'webhook_test_server.dart';

void main() {
  const base = '/channel/channels/1/webhooks';

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(400, 900);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  /// 클립보드에 들어간 글을 [copied] 에 적는다.
  List<String> mockClipboard(WidgetTester tester) {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return copied;
  }

  Future<void> pumpWebhooks(
    WidgetTester tester,
    FakeWebhookServer server,
  ) async {
    await tester.pumpWidget(
      RepositoryProvider<WebhookRepository>.value(
        value: webhookRepositoryOf(server),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const ChannelWebhooksView(channelId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('웹훅이 없으면 빈 안내를 보여 준다', (tester) async {
    await pumpWebhooks(tester, FakeWebhookServer());

    expect(find.text('아직 웹훅이 없어요'), findsOneWidget);
    expect(find.text('웹훅 만들기'), findsOneWidget);
  });

  testWidgets('목록 줄에 이름과 보안·꺼짐 표시를 둔다', (tester) async {
    await pumpWebhooks(
      tester,
      FakeWebhookServer(
        webhooks: [
          webhookJson(isSecure: true),
          webhookJson(id: 2, name: '빌드', isActive: false),
        ],
      ),
    );

    expect(find.text('웹훅 2개'), findsOneWidget);
    expect(find.text('배포 알림'), findsOneWidget);
    expect(find.text('보안'), findsOneWidget);
    expect(find.text('꺼짐'), findsOneWidget);
  });

  testWidgets('목록을 못 읽으면 실패 화면을 보여 준다', (tester) async {
    final server = FakeWebhookServer()
      ..failing.add('GET $base')
      ..failure = (statusCode: 403, body: {'message': '채널 설정을 관리할 권한이 없습니다.'});

    await pumpWebhooks(tester, server);

    expect(find.text('웹훅을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('(403) 채널 설정을 관리할 권한이 없습니다.'), findsOneWidget);
  });

  testWidgets('보안 모드로 만들면 비밀키를 한 번 보여 주고 복사할 수 있다', (tester) async {
    final copied = mockClipboard(tester);
    final server = FakeWebhookServer();
    await pumpWebhooks(tester, server);

    await tester.tap(find.text('웹훅 만들기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '배포');
    await tester.pump();
    await tester.tap(find.byType(CoworkSwitch));
    await tester.pump();
    await tester.tap(find.widgetWithText(CoworkButton, '웹훅 만들기').last);
    await tester.pumpAndSettle();

    expect(server.bodies['POST $base'], {'name': '배포', 'isSecure': true});
    expect(find.text('비밀키를 저장해 주세요'), findsOneWidget);
    expect(find.text('secret-100'), findsOneWidget);

    await tester.tap(find.text('비밀키 복사'));
    await tester.pumpAndSettle();
    expect(copied, ['secret-100']);
    expect(find.text('복사했어요'), findsOneWidget);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('비밀키를 저장해 주세요'), findsNothing);
    expect(find.text('배포'), findsOneWidget);
  });

  testWidgets('만들기가 실패하면 시트에 사유를 두고, 다시 누르면 같은 키로 보낸다', (tester) async {
    final server = FakeWebhookServer()..failing.add('POST $base');
    await pumpWebhooks(tester, server);

    await tester.tap(find.text('웹훅 만들기'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '배포');
    await tester.pump();
    await tester.tap(find.widgetWithText(CoworkButton, '웹훅 만들기').last);
    await tester.pumpAndSettle();
    expect(find.text('웹훅을 만들지 못했어요'), findsOneWidget);

    server.failing.clear();
    await tester.tap(find.widgetWithText(CoworkButton, '웹훅 만들기').last);
    await tester.pumpAndSettle();

    final keys = server.keys.skip(1).toList();
    expect(keys, hasLength(2));
    expect(keys.first, keys.last);
    // 공개 모드라 비밀키 시트 없이 목록에 붙는다.
    expect(find.text('비밀키를 저장해 주세요'), findsNothing);
    expect(find.text('배포'), findsOneWidget);
  });

  testWidgets('상세에서 실행 URL 을 복사한다', (tester) async {
    final copied = mockClipboard(tester);
    await pumpWebhooks(tester, FakeWebhookServer(webhooks: [webhookJson()]));

    await tester.tap(find.text('배포 알림'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is CoworkIconButton && widget.semanticLabel == '실행 URL 복사',
      ),
    );
    await tester.pumpAndSettle();

    expect(copied, [
      'https://example.test/api/chat/chat/webhooks/exec-1/sig/messages',
    ]);
    expect(find.text('실행 URL을 복사했어요.'), findsOneWidget);
  });

  testWidgets('상세에서 보안 모드를 켜면 비밀키 시트가 뜬다', (tester) async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    await pumpWebhooks(tester, server);

    await tester.tap(find.text('배포 알림'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is CoworkSwitch && widget.semanticLabel == '보안 모드',
      ),
    );
    await tester.pumpAndSettle();

    expect(server.bodies['PUT $base/1/security-mode'], {'isSecure': true});
    expect(find.text('secret-1'), findsOneWidget);
  });

  testWidgets('상세에서 삭제를 확인하면 지우고 목록으로 돌아간다', (tester) async {
    final server = FakeWebhookServer(webhooks: [webhookJson()]);
    await pumpWebhooks(tester, server);

    await tester.tap(find.text('배포 알림'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('웹훅 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(server.calls.last, 'DELETE $base/1');
    expect(find.text('아직 웹훅이 없어요'), findsOneWidget);
    expect(find.text('웹훅을 삭제했어요.'), findsOneWidget);
  });
}
