import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/chat/presentation/views/channel_view.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/shared/utils/file_picking.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../channel/chat_test_server.dart';
import 'channel_files_test_server.dart';
import 'channel_message_test_server.dart';

void main() {
  tearDown(() => ProfileStore.instance.currentUserId = null);

  const sendCall = 'POST /chat/chat/channels/10/messages';

  Future<void> pumpChannel(
    WidgetTester tester,
    FakeFileShareGateway gateway, {
    FakeChatSocket? socket,
    List<Uri>? opened,
    UploadFilesPicker? pickFiles,
  }) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(
            value: ChannelRepository.withDio(messageDio(gateway, 'channel')),
          ),
          RepositoryProvider.value(
            value: MessageRepository.withDio(
              chat: messageDio(gateway, 'chat'),
              files: filesDio(FakeFilesServer()),
            ),
          ),
          RepositoryProvider.value(value: chatFileRepositoryOf(gateway)),
          RepositoryProvider.value(
            value: ProfileRepository.withDio(messageDio(gateway, 'user')),
          ),
          RepositoryProvider<ChatSocket>.value(
            value: socket ?? FakeChatSocket(),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => ChannelView(
                  channelId: 10,
                  openUrl: (uri) async {
                    opened?.add(uri);
                    return true;
                  },
                  pickFiles: pickFiles ?? ({images = false}) async => [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('올라온 파일을 최신순으로 보이고, 입력창은 없다', (tester) async {
    final gateway = FakeFileShareGateway(
      messages: [messageJson('m1', 2, '채팅 메시지')],
      files: [
        fileJson('m2', '회의록.pdf', uploaderName: '서연', fileSize: 3 * 1024),
        fileJson('m1', '사진.png', mimeType: 'image/png', spoiler: true),
      ],
    );
    await pumpChannel(tester, gateway);

    expect(find.text('회의록.pdf'), findsOneWidget);
    // 올린 때는 지금 시각과 시간대에 따라 달라 이름과 크기만 본다.
    expect(find.textContaining(RegExp(r'^서연 · .+ · 3\.0 KB$')), findsOneWidget);
    expect(find.textContaining('스포일러 · 도윤'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('회의록.pdf')).dy,
      lessThan(tester.getTopLeft(find.text('사진.png')).dy),
    );
    expect(find.text('채팅 메시지', findRichText: true), findsNothing);
    expect(find.text('메시지를 입력하세요'), findsNothing);
    expect(find.text('아직 앱에서 열 수 없는 채널이에요'), findsNothing);
  });

  testWidgets('목록이 화면보다 짧아도 더 보기로 이전 파일을 읽는다', (tester) async {
    final gateway = FakeFileShareGateway(
      files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
    )..pageSize = 1;
    await pumpChannel(tester, gateway);

    expect(find.text('a.pdf'), findsNothing);
    await tester.tap(find.text('더 보기'));
    await tester.pumpAndSettle();

    expect(find.text('a.pdf'), findsOneWidget);
    expect(find.text('더 보기'), findsNothing);
  });

  testWidgets('불러온 파일이 모두 지워져도 이전 파일이 있으면 더 보기를 둔다', (tester) async {
    final gateway = FakeFileShareGateway(
      files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
    )..pageSize = 1;
    final socket = FakeChatSocket();
    await pumpChannel(tester, gateway, socket: socket);

    socket.push('message:deleted', {'messageId': 'm2'});
    await tester.pumpAndSettle();
    expect(find.text('b.pdf'), findsNothing);
    expect(find.text('아직 올라온 파일이 없어요'), findsNothing);
    await tester.tap(find.text('더 보기'));
    await tester.pumpAndSettle();

    expect(find.text('a.pdf'), findsOneWidget);
  });

  testWidgets('파일이 없으면 빈 화면 안내를 보인다', (tester) async {
    await pumpChannel(tester, FakeFileShareGateway());

    expect(find.text('아직 올라온 파일이 없어요'), findsOneWidget);
    expect(find.text('파일 올리기'), findsOneWidget);
  });

  testWidgets('목록을 못 읽으면 다시 시도할 수 있다', (tester) async {
    final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')])
      ..failing = 'GET /chat/chat/channels/10/files';
    await pumpChannel(tester, gateway);

    expect(find.text('파일 목록을 불러오지 못했어요'), findsOneWidget);

    gateway.failing = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('a.pdf'), findsOneWidget);
  });

  testWidgets('파일을 누르면 받을 주소를 새로 받아 연다', (tester) async {
    final opened = <Uri>[];
    final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')]);
    await pumpChannel(tester, gateway, opened: opened);

    await tester.tap(find.text('a.pdf'));
    await tester.pumpAndSettle();

    expect(
      gateway.calls,
      contains(
        'GET /chat/chat/channels/10/messages/m1/attachments/0/download-url',
      ),
    );
    expect(opened, [Uri.parse('https://files.test/a.pdf')]);
  });

  testWidgets('내가 올린 파일만 삭제 버튼이 있고, 확인하면 목록에서 빠진다', (tester) async {
    final gateway = FakeFileShareGateway(
      files: [
        fileJson('m2', '내 파일.pdf', uploaderId: 1, uploaderName: '나'),
        fileJson('m1', '남의 파일.pdf'),
      ],
    );
    await pumpChannel(tester, gateway);

    expect(find.byTooltip('파일 삭제'), findsOneWidget);

    await tester.tap(find.byTooltip('파일 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('파일을 삭제할까요?'), findsOneWidget);
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(
      gateway.calls,
      contains('DELETE /chat/chat/channels/10/files/m2%3A0'),
    );
    expect(find.text('내 파일.pdf'), findsNothing);
    expect(find.text('남의 파일.pdf'), findsOneWidget);
  });

  testWidgets('삭제를 취소하면 요청하지 않는다', (tester) async {
    final gateway = FakeFileShareGateway(
      files: [fileJson('m2', '내 파일.pdf', uploaderId: 1)],
    );
    await pumpChannel(tester, gateway);

    await tester.tap(find.byTooltip('파일 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(gateway.calls.where((c) => c.startsWith('DELETE')), isEmpty);
    expect(find.text('내 파일.pdf'), findsOneWidget);
  });

  testWidgets('파일을 올리면 첨부 메시지로 보내고, 저장되면 목록에 뜬다', (tester) async {
    final socket = FakeChatSocket();
    final gateway = FakeFileShareGateway();
    await pumpChannel(
      tester,
      gateway,
      socket: socket,
      pickFiles: ({images = false}) async => [uploadFileOf('회의.pdf')],
    );

    await tester.tap(find.text('파일 올리기'));
    await tester.pumpAndSettle();

    expect(gateway.bodies[sendCall], {
      'content': '',
      'clientMessageId': isA<String>(),
      'type': 'FILE',
      'attachments': [
        {'objectKey': 'chat-files/1'},
      ],
    });
    // 저장되기 전에는 올리는 중으로 보인다.
    expect(find.byType(CoworkFileUploadProgress), findsOneWidget);

    gateway.files = [fileJson('m9', '회의.pdf', uploaderId: 1)];
    socket.push(
      'message',
      fileMessageJson(
        'm9',
        1,
        ['회의.pdf'],
        clientMessageId: gateway.bodies[sendCall]!['clientMessageId'] as String,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CoworkFileUploadProgress), findsNothing);
    expect(find.text('회의.pdf'), findsOneWidget);
    expect(find.byTooltip('파일 삭제'), findsOneWidget);
  });

  testWidgets('한 번에 고른 파일이 10개를 넘으면 나눠 보낸다', (tester) async {
    final gateway = FakeFileShareGateway();
    await pumpChannel(
      tester,
      gateway,
      pickFiles: ({images = false}) async => [
        for (var i = 0; i < 11; i++) uploadFileOf('$i.txt'),
      ],
    );

    await tester.tap(find.text('파일 올리기'));
    await tester.pumpAndSettle();

    expect(gateway.calls.where((c) => c == sendCall), hasLength(2));
    expect(find.byType(CoworkFileUploadProgress), findsNWidgets(2));
    expect(find.text('0.txt 외 9개'), findsOneWidget);
    expect(find.text('10.txt'), findsOneWidget);
  });

  testWidgets('올리지 못한 파일은 다시 올리거나 지울 수 있다', (tester) async {
    final gateway = FakeFileShareGateway()
      ..failingOnce.add('POST /chat/chat/channels/10/files/presigned-url');
    await pumpChannel(
      tester,
      gateway,
      pickFiles: ({images = false}) async => [uploadFileOf('회의.pdf')],
    );

    await tester.tap(find.text('파일 올리기'));
    await tester.pumpAndSettle();

    expect(find.text('올리지 못했어요'), findsOneWidget);
    expect(gateway.calls, isNot(contains(sendCall)));

    await tester.tap(find.text('다시 올리기'));
    await tester.pumpAndSettle();

    expect(gateway.calls, contains(sendCall));
    expect(find.text('올리지 못했어요'), findsNothing);
    expect(find.byType(CoworkFileUploadProgress), findsOneWidget);
  });

  testWidgets('올리지 못한 파일을 지우면 목록에서 빠진다', (tester) async {
    final gateway = FakeFileShareGateway()
      ..failing = 'POST /chat/chat/channels/10/files/presigned-url';
    await pumpChannel(
      tester,
      gateway,
      pickFiles: ({images = false}) async => [uploadFileOf('회의.pdf')],
    );

    await tester.tap(find.text('파일 올리기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();

    expect(find.text('올리지 못했어요'), findsNothing);
    expect(find.text('아직 올라온 파일이 없어요'), findsOneWidget);
  });

  testWidgets('고른 파일을 읽지 못하면 알린다', (tester) async {
    final gateway = FakeFileShareGateway();
    await pumpChannel(
      tester,
      gateway,
      pickFiles: ({images = false}) async => throw StateError('크기 모름'),
    );

    await tester.tap(find.text('파일 올리기'));
    await tester.pumpAndSettle();

    expect(find.text('고른 파일을 읽지 못했어요.'), findsOneWidget);
    expect(gateway.calls.where((c) => c.contains('/files/')), isEmpty);
  });

  testWidgets('열면 채널의 최근 메시지까지 읽음으로 알린다', (tester) async {
    final gateway = FakeFileShareGateway(
      messages: [messageJson('m2', 2, '파일'), messageJson('m1', 3, '파일')],
    );
    await pumpChannel(tester, gateway);

    expect(gateway.bodies['POST /chat/chat/channels/10/read'], {
      'lastReadMessageId': 'm2',
    });
  });
}
