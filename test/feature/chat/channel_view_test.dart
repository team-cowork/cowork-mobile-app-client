import 'dart:async';

import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/shared_account_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/chat/presentation/views/channel_view.dart';
import 'package:cowork_app/feature/chat/presentation/views/pinned_messages_view.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/shared/utils/external_url.dart';
import 'package:cowork_app/shared/utils/file_picking.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../channel/chat_test_server.dart';
import '../channel/shared_account_test_server.dart';
import '../notes/notes_test_server.dart';
import 'channel_message_test_server.dart';

void main() {
  Future<void> pumpChannel(
    WidgetTester tester,
    FakeMessageGateway gateway, {
    String? focusMessageId,
    String? dmName,
    bool isDirect = false,
    FakeChatSocket? socket,
    UrlOpener? openUrl,
    FakeFilesServer? files,
    UploadFilesPicker? pickFiles,
    FakeNotesServer? notes,
  }) async {
    final notesServer = notes ?? FakeNotesServer();
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: notesRepositoryOf(notesServer)),
          RepositoryProvider.value(
            value: noteTemplateRepositoryOf(notesServer),
          ),
          RepositoryProvider.value(
            value: ChannelRepository.withDio(messageDio(gateway, 'channel')),
          ),
          RepositoryProvider.value(
            value: MessageRepository.withDio(
              chat: messageDio(gateway, 'chat'),
              files: filesDio(files ?? FakeFilesServer()),
            ),
          ),
          RepositoryProvider.value(value: chatFileRepositoryOf(gateway)),
          RepositoryProvider<SharedAccountRepository>.value(
            value: sharedAccountRepositoryOf(FakeSharedAccountServer()),
          ),
          RepositoryProvider.value(
            value: DmRepository.withDio(
              chat: messageDio(gateway, 'chat'),
              channel: messageDio(gateway, 'channel'),
            ),
          ),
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
                  focusMessageId: focusMessageId,
                  dmName: dmName,
                  isDirect: isDirect,
                  openUrl: openUrl ?? (_) async => true,
                  pickFiles: pickFiles ?? ({images = false}) async => [],
                ),
              ),
              GoRoute(
                path: '/chat/channel/:channelId/thread',
                builder: (_, state) => Text(
                  '스레드 ${state.pathParameters['channelId']} '
                  '${state.uri.queryParameters['parentMessageId']}',
                ),
              ),
              GoRoute(
                path: '/chat/channel/:channelId/pins',
                builder: (_, state) => PinnedMessagesView(
                  channelId: int.parse(state.pathParameters['channelId']!),
                ),
              ),
              // 고정 목록에서 고른 메시지로 다시 연 채널. 무엇으로 열었는지만 보인다.
              GoRoute(
                path: '/chat/channel/:channelId',
                builder: (_, state) => Text(
                  '채널 ${state.pathParameters['channelId']} '
                  '${state.uri.queryParameters}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder messageText(String text) => find.text(text, findRichText: true);

  final myMessage = messageJson('m2', 1, '내 메시지');
  final otherMessage = messageJson('m1', 2, '남의 메시지');

  testWidgets('내 메시지를 길게 눌러 고치면 고친 내용으로 바뀐다', (tester) async {
    final gateway = FakeMessageGateway(messages: [myMessage, otherMessage]);
    await pumpChannel(tester, gateway);

    await tester.longPress(messageText('내 메시지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 수정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '고친 내용');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(gateway.bodies['PATCH /chat/chat/channels/10/messages/m2'], {
      'content': '고친 내용',
    });
    expect(messageText('고친 내용'), findsOneWidget);
    expect(messageText('내 메시지'), findsNothing);
  });

  testWidgets('내 메시지를 길게 눌러 삭제를 확인하면 목록에서 빠진다', (tester) async {
    final gateway = FakeMessageGateway(messages: [myMessage, otherMessage]);
    await pumpChannel(tester, gateway);

    await tester.longPress(messageText('내 메시지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 삭제'));
    await tester.pumpAndSettle();
    expect(find.text('메시지를 삭제할까요?'), findsOneWidget);
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(
      gateway.calls,
      contains('DELETE /chat/chat/channels/10/messages/m2'),
    );
    expect(messageText('내 메시지'), findsNothing);
    expect(messageText('남의 메시지'), findsOneWidget);
  });

  testWidgets('삭제 확인에서 취소하면 지우지 않는다', (tester) async {
    final gateway = FakeMessageGateway(messages: [myMessage]);
    await pumpChannel(tester, gateway);

    await tester.longPress(messageText('내 메시지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(gateway.calls, isNot(contains(startsWith('DELETE'))));
    expect(messageText('내 메시지'), findsOneWidget);
  });

  testWidgets('남의 메시지를 길게 누르면 반응·복사·고정만 있고 수정·삭제는 없다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(messages: [myMessage, otherMessage]),
    );

    await tester.longPress(messageText('남의 메시지'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('👍 반응'), findsOneWidget);
    expect(find.text('메시지 복사'), findsOneWidget);
    expect(find.text('메시지 고정'), findsOneWidget);
    expect(find.text('메시지 수정'), findsNothing);
    expect(find.text('메시지 삭제'), findsNothing);
  });

  group('반응', () {
    testWidgets('메뉴에서 이모지를 고르면 달고 메시지 아래에 보인다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      await pumpChannel(tester, gateway);

      await tester.longPress(messageText('남의 메시지'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('🎉 반응'));
      await tester.pumpAndSettle();

      expect(
        gateway.bodies['POST /chat/chat/channels/10/messages/m1/reactions'],
        {'emoji': '🎉'},
      );
      expect(find.bySemanticsLabel('🎉 반응 1개'), findsOneWidget);
    });

    testWidgets('폭 320 화면에서도 빠른 반응 여덟 개가 넘치지 않고 눌린다', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      await pumpChannel(tester, gateway);

      await tester.longPress(messageText('남의 메시지'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('✅ 반응'));
      await tester.pumpAndSettle();
      expect(
        gateway.bodies['POST /chat/chat/channels/10/messages/m1/reactions'],
        {'emoji': '✅'},
      );
    });

    testWidgets('내가 단 반응 칩을 누르면 뗀다', (tester) async {
      final gateway = FakeMessageGateway(
        messages: [
          messageJson(
            'm1',
            2,
            '남의 메시지',
            reactions: [reactionJson('👍', 2, mine: true)],
          ),
        ],
      );
      await pumpChannel(tester, gateway);

      await tester.tap(find.bySemanticsLabel('👍 반응 2개'));
      await tester.pumpAndSettle();

      expect(
        gateway.calls,
        contains(
          'DELETE /chat/chat/channels/10/messages/m1/reactions/'
          '${Uri.encodeComponent('👍')}',
        ),
      );
      expect(find.bySemanticsLabel('👍 반응 1개'), findsOneWidget);
    });
  });

  testWidgets('메시지 복사를 고르면 본문을 클립보드에 넣고 알린다', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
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
    await pumpChannel(tester, FakeMessageGateway(messages: [otherMessage]));

    await tester.longPress(messageText('남의 메시지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 복사'));
    await tester.pumpAndSettle();

    expect(copied, '남의 메시지');
    expect(find.text('메시지를 복사했어요.'), findsOneWidget);
  });

  testWidgets('파일만 있는 메시지는 복사할 게 없어 복사 메뉴가 없다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(
        messages: [
          {
            ...messageJson('m1', 2, '', type: 'FILE'),
            'attachments': [
              {'name': 'a.pdf', 'size': 10, 'mimeType': 'application/pdf'},
            ],
          },
        ],
      ),
    );

    await tester.longPress(find.text('a.pdf'));
    await tester.pumpAndSettle();

    expect(find.text('메시지 고정'), findsOneWidget);
    expect(find.text('메시지 복사'), findsNothing);
  });

  group('고정', () {
    testWidgets('메시지를 고정하면 고정됨 표시가 붙고, 다시 열면 고정 해제가 보인다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      await pumpChannel(tester, gateway);

      await tester.longPress(messageText('남의 메시지'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('메시지 고정'));
      await tester.pumpAndSettle();

      expect(gateway.calls, contains('POST /chat/chat/channels/10/pins/m1'));
      expect(find.text('고정됨'), findsOneWidget);

      await tester.longPress(messageText('남의 메시지'));
      await tester.pumpAndSettle();
      expect(find.text('고정 해제'), findsOneWidget);
    });

    testWidgets('머리의 고정 버튼으로 목록을 열고, 고른 메시지로 채널을 다시 연다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage])
        ..pins = [messageJson('m1', 2, '남의 메시지', isPinned: true)];
      await pumpChannel(tester, gateway);

      await tester.tap(find.bySemanticsLabel('고정된 메시지'));
      await tester.pumpAndSettle();

      expect(find.text('고정된 메시지'), findsOneWidget);
      expect(find.textContaining('도윤'), findsOneWidget);

      await tester.tap(messageText('남의 메시지'));
      await tester.pumpAndSettle();

      expect(find.text('채널 10 {messageId: m1}'), findsOneWidget);
    });

    testWidgets('고정 목록을 못 읽으면 다시 시도할 수 있다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage])
        ..pins = [messageJson('m1', 2, '남의 메시지', isPinned: true)]
        ..failingOnce.add('GET /chat/chat/channels/10/pins');
      await pumpChannel(tester, gateway);

      await tester.tap(find.bySemanticsLabel('고정된 메시지'));
      await tester.pumpAndSettle();
      expect(find.text('고정된 메시지를 불러오지 못했어요'), findsOneWidget);

      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(find.textContaining('도윤'), findsOneWidget);
    });

    testWidgets('고정된 메시지가 없으면 안내를 보인다', (tester) async {
      await pumpChannel(tester, FakeMessageGateway(messages: [otherMessage]));

      await tester.tap(find.bySemanticsLabel('고정된 메시지'));
      await tester.pumpAndSettle();

      expect(find.text('고정된 메시지가 없어요'), findsOneWidget);
    });

    testWidgets('DM 대화를 고정 목록에서 다시 열어도 DM 으로 연다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage])
        ..pins = [messageJson('m1', 2, '남의 메시지', isPinned: true)];
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);

      await tester.tap(find.bySemanticsLabel('고정된 메시지'));
      await tester.pumpAndSettle();
      await tester.tap(messageText('남의 메시지'));
      await tester.pumpAndSettle();

      expect(
        find.text('채널 10 {messageId: m1, dm: , dmName: 도윤}'),
        findsOneWidget,
      );
    });
  });

  group('채널 종류', () {
    testWidgets('일반 채팅 채널은 메시지와 입력창을 보인다', (tester) async {
      await pumpChannel(tester, FakeMessageGateway(messages: [otherMessage]));

      expect(messageText('남의 메시지'), findsOneWidget);
      expect(find.text('메시지를 입력하세요'), findsOneWidget);
    });

    testWidgets('웹훅 채널은 메시지만 보이고 입력창은 없다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      gateway.channel['viewType'] = 'WEBHOOK';
      await pumpChannel(tester, gateway);

      expect(messageText('남의 메시지'), findsOneWidget);
      expect(find.text('메시지를 입력하세요'), findsNothing);
    });

    testWidgets('계정 공유 채널은 공유 계정 목록을 보이고 입력창은 없다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      gateway.channel['viewType'] = 'ACCOUNT_SHARE';
      await pumpChannel(tester, gateway);

      expect(find.text('team@cowork.dev'), findsOneWidget);
      expect(find.text('계정 등록'), findsOneWidget);
      expect(messageText('남의 메시지'), findsNothing);
      expect(find.text('메시지를 입력하세요'), findsNothing);
    });

    testWidgets('회의록 채널은 이 채널의 회의록을 보이고 읽음은 알리지 않는다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      gateway.channel['viewType'] = 'MEETING_NOTE';
      final notes = FakeNotesServer();
      await pumpChannel(tester, gateway, notes: notes);

      expect(find.text('2026 1분기 킥오프 회의'), findsOneWidget);
      expect(find.byTooltip('새 노트'), findsOneWidget);
      expect(
        notes.requests.map((request) => request.$2),
        contains('/channel/channels/10/meeting-notes'),
      );
      expect(messageText('남의 메시지'), findsNothing);
      expect(find.text('메시지를 입력하세요'), findsNothing);
      expect(find.text('아직 앱에서 열 수 없는 채널이에요'), findsNothing);
      // 웹도 회의록 채널에서는 읽음을 기록하지 않는다.
      expect(
        gateway.calls,
        isNot(contains('POST /chat/chat/channels/10/read')),
      );
    });

    testWidgets('앱에서 아직 열 수 없는 종류는 안내를 보인다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      gateway.channel['viewType'] = 'VOICE';
      await pumpChannel(tester, gateway);

      expect(find.text('아직 앱에서 열 수 없는 채널이에요'), findsOneWidget);
      expect(messageText('남의 메시지'), findsNothing);
      expect(find.text('메시지를 입력하세요'), findsNothing);
    });
  });

  testWidgets('메시지를 누르면 이 채널에서 그 메시지의 스레드로 간다', (tester) async {
    await pumpChannel(tester, FakeMessageGateway(messages: [otherMessage]));

    await tester.tap(messageText('남의 메시지'));
    await tester.pumpAndSettle();

    expect(find.text('스레드 10 m1'), findsOneWidget);
  });

  testWidgets('메시지 수정 시트를 열면 입력창에 바로 포커스가 간다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(messages: [myMessage, otherMessage]),
    );

    await tester.longPress(messageText('내 메시지'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 수정'));
    await tester.pumpAndSettle();

    // 입력창에 포커스가 있으면 키보드(입력 연결)가 열려 있다.
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('파일만 있는 메시지는 빈 본문 자리를 만들지 않는다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(
        messages: [
          {
            ...messageJson('m1', 2, '', type: 'FILE'),
            'attachments': [
              {'name': '기획서.pdf', 'size': 2048, 'mimeType': 'application/pdf'},
            ],
          },
          messageJson('m0', 3, '본문이 있는 메시지'),
        ],
      ),
    );

    // 본문이 있는 메시지만 마크다운 본문을 그린다.
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == 'MarkdownBody'),
      findsOneWidget,
    );
    expect(find.text('기획서.pdf'), findsOneWidget);

    // 첨부 카드는 아바타 높이만큼 내려가지 않고 머리줄 바로 아래에 붙는다.
    final gap =
        tester.getTopLeft(find.byType(CoworkAttachmentCard)).dy -
        tester.getBottomLeft(find.textContaining('도윤 ·')).dy;
    expect(gap, AppSpacing.s8);
  });

  testWidgets('DM 대화는 머리에 상대 이름을 보이고 채널 이름·설명은 숨긴다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(messages: [otherMessage]),
      dmName: '서연',
    );

    expect(find.text('서연'), findsOneWidget);
    expect(find.text('백엔드'), findsNothing);
    expect(find.text('API 논의'), findsNothing);
  });

  testWidgets('상대 이름을 모르는 DM 대화는 머리에 다이렉트 메시지를 보인다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(messages: [otherMessage]),
      isDirect: true,
    );

    expect(find.text('다이렉트 메시지'), findsOneWidget);
    expect(find.text('백엔드'), findsNothing);
    expect(find.text('API 논의'), findsNothing);
  });

  testWidgets('파일 메시지는 첨부파일 이름과 크기를 보여 준다', (tester) async {
    await pumpChannel(
      tester,
      FakeMessageGateway(
        messages: [
          {
            ...messageJson('m1', 2, '', type: 'FILE'),
            'attachments': [
              {'name': '기획서.pdf', 'size': 2048, 'mimeType': 'application/pdf'},
            ],
          },
        ],
      ),
    );

    expect(find.text('기획서.pdf'), findsOneWidget);
    expect(find.text('2.0 KB'), findsOneWidget);
  });

  group('이미지 첨부는', () {
    FakeMessageGateway withImage({String mimeType = 'image/png'}) =>
        FakeMessageGateway(
          messages: [
            {
              ...messageJson('img1', 2, '', type: 'FILE'),
              'attachments': [
                {'name': '화면.png', 'size': 2048, 'mimeType': mimeType},
              ],
            },
          ],
        );

    testWidgets('카드 대신 그림으로 보인다', (tester) async {
      await pumpChannel(tester, withImage());
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(CoworkAttachmentCard), findsNothing);
    });

    testWidgets('그릴 수 없는 형식은 카드로 보인다', (tester) async {
      await pumpChannel(tester, withImage(mimeType: 'image/svg+xml'));

      expect(find.byType(Image), findsNothing);
      expect(find.byType(CoworkAttachmentCard), findsOneWidget);
    });

    testWidgets('받지 못하면 눌러서 다시 받는다', (tester) async {
      final files = FakeFilesServer()..failing = true;
      await pumpChannel(tester, withImage(), files: files);
      await tester.pumpAndSettle();
      expect(find.textContaining('눌러서 다시 시도'), findsOneWidget);

      files.failing = false;
      await tester.tap(find.textContaining('눌러서 다시 시도'));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(files.requests, hasLength(2));
    });

    testWidgets('누르면 임시 주소로 크게 볼 수 있게 연다', (tester) async {
      final opened = <Uri>[];
      await pumpChannel(
        tester,
        withImage(),
        openUrl: (url) async {
          opened.add(url);
          return true;
        },
      );
      await tester.pumpAndSettle();
      // 그림이 풀려야 크기가 생겨 누를 수 있다.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();

      await tester.tap(find.byType(Image));
      await tester.pumpAndSettle();

      expect(opened, [Uri.parse('https://files.test/img1.png')]);
    });
  });

  group('첨부파일을 누르면', () {
    FakeMessageGateway withAttachment() => FakeMessageGateway(
      messages: [
        {
          ...messageJson('m1', 2, '', type: 'FILE'),
          'attachments': [
            {'name': '기획서.pdf', 'size': 2048, 'mimeType': 'application/pdf'},
          ],
        },
      ],
    );

    testWidgets('임시 주소를 새로 받아 바로 연다', (tester) async {
      final opened = <Uri>[];
      final gateway = withAttachment();
      await pumpChannel(
        tester,
        gateway,
        openUrl: (url) async {
          opened.add(url);
          return true;
        },
      );

      await tester.tap(find.text('기획서.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('기획서.pdf'));
      await tester.pumpAndSettle();

      expect(opened, [
        Uri.parse('https://files.test/a.pdf'),
        Uri.parse('https://files.test/a.pdf'),
      ]);
      // 주소는 저장하지 않고 누를 때마다 새로 받는다.
      expect(
        gateway.calls.where((c) => c.endsWith('/download-url')),
        hasLength(2),
      );
    });

    testWidgets('주소를 받지 못하면 안내하고 열지 않는다', (tester) async {
      final opened = <Uri>[];
      final gateway = withAttachment()
        ..failing =
            'GET /chat/chat/channels/10/messages/m1/attachments/0/download-url';
      await pumpChannel(
        tester,
        gateway,
        openUrl: (url) async {
          opened.add(url);
          return true;
        },
      );

      await tester.tap(find.text('기획서.pdf'));
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('여는 중에 다시 누르면 주소를 또 받지 않는다', (tester) async {
      final gate = Completer<bool>();
      final gateway = withAttachment();
      await pumpChannel(tester, gateway, openUrl: (_) => gate.future);

      await tester.tap(find.text('기획서.pdf'));
      await tester.pump();
      await tester.tap(find.text('기획서.pdf'));
      gate.complete(true);
      await tester.pumpAndSettle();

      expect(
        gateway.calls.where((c) => c.endsWith('/download-url')),
        hasLength(1),
      );
    });

    testWidgets('열 수 있는 앱이 없으면 안내한다', (tester) async {
      await pumpChannel(tester, withAttachment(), openUrl: (_) async => false);

      await tester.tap(find.text('기획서.pdf'));
      await tester.pumpAndSettle();

      expect(find.text('파일을 열 수 있는 앱이 없어요.'), findsOneWidget);
    });
  });

  group('검색한 메시지로 열면', () {
    /// m1(가장 오래됨) ~ m200(가장 최근). 서버처럼 최신순이다.
    FakeMessageGateway twoHundred() => FakeMessageGateway(
      messages: [for (var i = 200; i > 0; i--) messageJson('m$i', 2, '메시지 $i')],
    );

    /// 화면에 실제로 보이는 메시지. 목록이 미리 만들어 둔 화면 밖 줄은 뺀다.
    Finder visible(String text) => messageText(text).hitTestable();

    testWidgets('그 메시지가 화면에 보인다', (tester) async {
      await pumpChannel(tester, twoHundred(), focusMessageId: 'm100');

      expect(visible('메시지 100'), findsOneWidget);
      expect(visible('메시지 150'), findsNothing);
    });

    testWidgets('그 메시지를 못 찾으면 최근 대화로 열었다고 알린다', (tester) async {
      await pumpChannel(tester, twoHundred(), focusMessageId: 'gone');

      expect(find.text('메시지를 찾을 수 없어 최근 대화를 보여 드려요.'), findsOneWidget);
      expect(visible('메시지 200'), findsOneWidget);
    });

    testWidgets('메시지를 고르지 않으면 최근 메시지가 아래에 보인다', (tester) async {
      await pumpChannel(tester, twoHundred());

      expect(visible('메시지 200'), findsOneWidget);
      expect(visible('메시지 100'), findsNothing);
    });

    testWidgets('그 메시지를 지워도 보던 자리에 머문다', (tester) async {
      final gateway = FakeMessageGateway(
        messages: [
          for (var i = 200; i > 0; i--)
            messageJson('m$i', i == 100 ? 1 : 2, '메시지 $i'),
        ],
      );
      await pumpChannel(tester, gateway, focusMessageId: 'm100');
      final newerBefore = tester.getTopLeft(messageText('메시지 101'));

      await tester.longPress(messageText('메시지 100'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('메시지 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(visible('메시지 100'), findsNothing);
      expect(visible('메시지 99'), findsOneWidget);
      expect(visible('메시지 101'), findsOneWidget);
      expect(
        tester.getTopLeft(messageText('메시지 101')),
        newerBefore,
        reason: '지운 줄만 빠지고 그 아래 최근 메시지는 움직이지 않는다',
      );
    });

    testWidgets('최근 메시지까지 내리면 새 메시지가 아래 끝에 보인다', (tester) async {
      final socket = FakeChatSocket();
      await pumpChannel(
        tester,
        twoHundred(),
        socket: socket,
        focusMessageId: 'm190',
      );
      expect(visible('메시지 190'), findsOneWidget);

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -2000),
        3000,
      );
      await tester.pumpAndSettle();
      expect(visible('메시지 200'), findsOneWidget);

      socket.push('message', messageJson('m201', 2, '방금 온 메시지'));
      await tester.pumpAndSettle();

      expect(visible('방금 온 메시지'), findsOneWidget);
    });

    testWidgets('채널 처음 근처를 열면 채널 첫 메시지가 위 끝에 붙고 그 위로 더 올라가지 않는다', (
      tester,
    ) async {
      await pumpChannel(tester, twoHundred(), focusMessageId: 'm2');
      final listTop = tester.getTopLeft(find.byType(CustomScrollView)).dy;

      expect(visible('메시지 2'), findsOneWidget);
      final firstTop = tester.getTopLeft(messageText('메시지 1')).dy;
      expect(firstTop - listTop, lessThan(40), reason: '첫 메시지 위가 비지 않는다');

      // 더 오래된 쪽으로 끌어도 첫 메시지는 위 끝에 머문다.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(messageText('메시지 1')).dy, firstTop);
    });

    testWidgets('메시지가 화면보다 적으면 고른 메시지로 열어도 최근 메시지가 아래 끝에 있다', (tester) async {
      final gateway = FakeMessageGateway(
        messages: [for (var i = 3; i > 0; i--) messageJson('m$i', 2, '메시지 $i')],
      );
      await pumpChannel(tester, gateway, focusMessageId: 'm1');
      final listBottom = tester.getBottomLeft(find.byType(CustomScrollView)).dy;

      final lastBottom = tester.getBottomLeft(messageText('메시지 3')).dy;
      expect(
        listBottom - lastBottom,
        lessThan(40),
        reason: '최근 메시지 아래가 비지 않는다',
      );
    });
  });

  group('파일 보내기', () {
    Future<void> attach(WidgetTester tester, String source) async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(CoworkMessageComposer),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(source));
      await tester.pumpAndSettle();
    }

    Future<void> send(WidgetTester tester) async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(CoworkMessageComposer),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pumpAndSettle();
    }

    const sendCall = 'POST /chat/chat/channels/10/messages';

    testWidgets('고른 파일은 입력창 위에 모아 두고, 보내기를 눌러야 글과 함께 보낸다', (tester) async {
      final gateway = FakeMessageGateway();
      await pumpChannel(
        tester,
        gateway,
        pickFiles: ({images = false}) async => [
          uploadFileOf('회의.pdf'),
          uploadFileOf('사진.png'),
        ],
      );

      await attach(tester, '파일');

      expect(find.text('회의.pdf'), findsOneWidget);
      expect(find.text('사진.png'), findsOneWidget);
      expect(gateway.calls, isNot(contains(sendCall)));
      expect(gateway.calls.where((c) => c.contains('/files/')), isEmpty);

      await tester.tap(find.byTooltip('사진.png 빼기'));
      await tester.pumpAndSettle();
      expect(find.text('사진.png'), findsNothing);

      await tester.enterText(find.byType(TextField), '자료 공유');
      await send(tester);

      expect(gateway.bodies[sendCall], {
        'content': '자료 공유',
        'clientMessageId': isA<String>(),
        'type': 'FILE',
        'attachments': [
          {'objectKey': 'chat-files/1'},
        ],
      });
      // 보냈으면 입력창 위의 파일도 비운다. 보낸 메시지의 파일 카드 하나만 남는다.
      expect(find.byTooltip('회의.pdf 빼기'), findsNothing);
    });

    testWidgets('보내기 전에 멈추면 글과 파일을 입력창에 되돌린다', (tester) async {
      final gateway = FakeMessageGateway()..failing = 'GET /user/users/me';
      await pumpChannel(
        tester,
        gateway,
        pickFiles: ({images = false}) async => [uploadFileOf('회의.pdf')],
      );

      await attach(tester, '파일');
      await tester.enterText(find.byType(TextField), '자료 공유');
      await send(tester);

      expect(
        find.text('내 정보를 불러오지 못해 보낼 수 없어요. 잠시 후 다시 시도해 주세요.'),
        findsOneWidget,
      );
      expect(find.byTooltip('회의.pdf 빼기'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '자료 공유',
      );
      expect(gateway.calls.where((c) => c.contains('/files/')), isEmpty);

      gateway.failing = null;
      await send(tester);

      expect(gateway.bodies[sendCall]!['content'], '자료 공유');
      expect(find.byTooltip('회의.pdf 빼기'), findsNothing);
    });

    testWidgets('한 번에 10개까지만 담고, 넘으면 알린다', (tester) async {
      final gateway = FakeMessageGateway();
      await pumpChannel(
        tester,
        gateway,
        pickFiles: ({images = false}) async => [
          for (var i = 0; i < 11; i++) uploadFileOf('$i.txt'),
        ],
      );

      await attach(tester, '파일');
      expect(find.text('파일은 한 번에 10개까지 보낼 수 있어요.'), findsOneWidget);

      await send(tester);

      expect(
        gateway.bodies[sendCall]!['attachments'] as List<Object?>,
        hasLength(10),
      );
    });

    testWidgets('사진을 고르면 올리는 동안 진행률을 보이고, 저장되면 파일 카드로 바뀐다', (tester) async {
      final gate = Completer<void>();
      final gateway = FakeMessageGateway()..uploadGate = gate.future;
      final socket = FakeChatSocket();
      bool? askedImages;
      await pumpChannel(
        tester,
        gateway,
        socket: socket,
        pickFiles: ({images = false}) async {
          askedImages = images;
          return [uploadFileOf('회의.pdf'), uploadFileOf('사진.png')];
        },
      );

      await attach(tester, '사진');
      await send(tester);

      expect(askedImages, isTrue);
      expect(find.byType(CoworkFileUploadProgress), findsOneWidget);
      expect(find.text('회의.pdf 외 1개'), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      final clientMessageId =
          gateway.bodies['POST /chat/chat/channels/10/messages']!['clientMessageId']
              as String;
      socket.push('message', {
        ...messageJson(
          'm9',
          1,
          '',
          type: 'FILE',
          clientMessageId: clientMessageId,
        ),
        'attachments': [
          {'name': '회의.pdf', 'size': 3, 'mimeType': 'application/pdf'},
        ],
      });
      await tester.pumpAndSettle();

      expect(find.byType(CoworkFileUploadProgress), findsNothing);
      expect(find.text('회의.pdf'), findsOneWidget);
    });

    testWidgets('보내지 못한 파일 메시지를 눌러 다시 보내거나 지운다', (tester) async {
      final gateway = FakeMessageGateway()
        ..failingOnce.addAll(['PUT /upload/tmp-1', 'PUT /upload/tmp-2']);
      await pumpChannel(
        tester,
        gateway,
        pickFiles: ({images = false}) async => [uploadFileOf('회의.pdf')],
      );

      await attach(tester, '파일');
      await send(tester);
      expect(find.text('보내지 못했어요. 눌러서 다시 보내거나 지울 수 있어요.'), findsOneWidget);

      await tester.tap(find.text('회의.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('다시 보내기'));
      await tester.pumpAndSettle();
      expect(gateway.calls, contains('PUT /upload/tmp-2'));
      expect(find.text('보내지 못했어요. 눌러서 다시 보내거나 지울 수 있어요.'), findsOneWidget);

      await tester.tap(find.text('회의.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.text('회의.pdf'), findsNothing);
      expect(
        gateway.calls,
        isNot(contains('POST /chat/chat/channels/10/messages')),
      );
    });

    testWidgets('파일을 읽지 못하면 알린다', (tester) async {
      await pumpChannel(
        tester,
        FakeMessageGateway(),
        pickFiles: ({images = false}) async => throw StateError('크기 모름'),
      );

      await attach(tester, '파일');

      expect(find.text('고른 파일을 읽지 못했어요.'), findsOneWidget);
    });
  });

  group('입력 중 표시', () {
    testWidgets('다른 사람이 입력하면 입력창 위에 이름을 보이고, 한동안 소식이 없으면 지운다', (tester) async {
      final socket = FakeChatSocket();
      await pumpChannel(tester, FakeMessageGateway(), socket: socket);

      socket.push('typing', {'channelId': 10, 'userId': 2, 'isTyping': true});
      await tester.pumpAndSettle();
      expect(find.text('도윤 님이 입력 중'), findsOneWidget);

      socket.push('typing', {'channelId': 10, 'userId': 3, 'isTyping': true});
      await tester.pumpAndSettle();
      expect(find.text('도윤 님 외 1명이 입력 중'), findsOneWidget);

      socket.push('typing', {'channelId': 10, 'userId': 2, 'isTyping': false});
      await tester.pumpAndSettle();
      expect(find.text('서연 님이 입력 중'), findsOneWidget);

      // 멈춤이 오지 않아도 지운다.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.textContaining('입력 중'), findsNothing);
    });

    testWidgets('글을 쓰면 입력 중을 알리고, 보내면 멈춤을 알린다', (tester) async {
      final socket = FakeChatSocket();
      await pumpChannel(tester, FakeMessageGateway(), socket: socket);

      await tester.enterText(find.byType(TextField), '안');
      await tester.enterText(find.byType(TextField), '안녕');
      await tester.pump();
      expect(socket.typing, ['typing:start 10']);

      await tester.tap(
        find
            .descendant(
              of: find.byType(CoworkMessageComposer),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pumpAndSettle();

      expect(socket.typing, ['typing:start 10', 'typing:stop 10']);
    });

    testWidgets('보내기 전에 멈춰 글을 되돌려도 입력 중을 다시 알리지 않는다', (tester) async {
      final socket = FakeChatSocket();
      final gateway = FakeMessageGateway()..failing = 'GET /user/users/me';
      await pumpChannel(tester, gateway, socket: socket);

      await tester.enterText(find.byType(TextField), '안녕');
      await tester.pump();
      await tester.tap(
        find
            .descendant(
              of: find.byType(CoworkMessageComposer),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '안녕',
      );
      expect(socket.typing, ['typing:start 10', 'typing:stop 10']);

      // 되돌린 글을 고쳐 쓰면 그때부터 다시 알린다.
      await tester.enterText(find.byType(TextField), '안녕하세요');
      await tester.pump();
      expect(socket.typing.last, 'typing:start 10');
      expect(socket.typing, hasLength(3));
    });

    testWidgets('입력 중에 채널 화면을 닫으면 채널 방에서 나가기 전에 멈춤을 알린다', (tester) async {
      final socket = FakeChatSocket();
      await pumpChannel(tester, FakeMessageGateway(), socket: socket);
      await tester.enterText(find.byType(TextField), '안녕');
      await tester.pump();

      await tester.pumpWidget(const SizedBox());

      expect(socket.channelCalls, [
        'join 10',
        'typing:start 10',
        'typing:stop 10',
        'leave 10',
      ]);
    });
  });

  testWidgets('링크 미리보기 카드를 누르면 그 주소를 연다', (tester) async {
    final opened = <Uri>[];
    await pumpChannel(
      tester,
      FakeMessageGateway(
        messages: [
          {
            ...messageJson('m1', 2, 'https://example.com/a'),
            'embeds': [
              {
                'url': 'https://example.com/a',
                'siteName': '예시',
                'title': '미리보기 제목',
                'description': null,
                'imageUrl': null,
                'color': null,
              },
            ],
          },
        ],
      ),
      openUrl: (url) async {
        opened.add(url);
        return false;
      },
    );

    await tester.tap(find.text('미리보기 제목'));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse('https://example.com/a')]);
    // 열 앱이 없으면 알린다. 스레드로 가지 않는다.
    expect(find.text('링크를 열 수 있는 앱이 없어요.'), findsOneWidget);
    expect(find.textContaining('스레드'), findsNothing);
  });

  group('슬래시 커맨드', () {
    TextEditingController input(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!;

    Future<void> tapComposerButton(
      WidgetTester tester, {
      bool last = true,
    }) async {
      final buttons = find.descendant(
        of: find.byType(CoworkMessageComposer),
        matching: find.byType(InkWell),
      );
      await tester.tap(last ? buttons.last : buttons.first);
      await tester.pumpAndSettle();
    }

    testWidgets('/ 를 쓰면 입력창 위에 커맨드를 추천하고, 고르면 이름을 채운다', (tester) async {
      await pumpChannel(tester, FakeMessageGateway());

      expect(find.text('/issue 제목'), findsNothing);
      await tester.enterText(find.byType(TextField), '/');
      await tester.pump();
      expect(find.text('/issue 제목'), findsOneWidget);

      await tester.tap(find.text('/issue 제목'));
      await tester.pump();

      expect(input(tester).text, '/issue ');
      expect(input(tester).selection.baseOffset, '/issue '.length);
      // 이름 뒤를 쓰기 시작했으니 추천을 닫는다.
      expect(find.text('/issue 제목'), findsNothing);
    });

    testWidgets('맞는 커맨드가 없으면 추천하지 않는다', (tester) async {
      await pumpChannel(tester, FakeMessageGateway());

      await tester.enterText(find.byType(TextField), '/x');
      await tester.pump();

      expect(find.text('/issue 제목'), findsNothing);
    });

    testWidgets('DM 에서는 커맨드를 추천하지 않는다', (tester) async {
      await pumpChannel(tester, FakeMessageGateway(), dmName: '도윤');

      await tester.enterText(find.byType(TextField), '/');
      await tester.pump();

      expect(find.text('/issue 제목'), findsNothing);
    });

    testWidgets('보내면 입력창을 비우고 요청했다고 알린다', (tester) async {
      final gateway = FakeMessageGateway();
      gateway.channel['projectId'] = 7;
      await pumpChannel(tester, gateway);

      await tester.enterText(find.byType(TextField), '/issue 로그인 버그');
      await tapComposerButton(tester);

      expect(gateway.bodies['POST /chat/chat/channels/10/slash-commands'], {
        'command': 'github.issue.create',
        'payload': {'projectId': 7, 'title': '로그인 버그'},
      });
      expect(input(tester).text, isEmpty);
      expect(
        find.text('GitHub 이슈 생성을 요청했어요. 결과는 채널 메시지로 알려 드려요.'),
        findsOneWidget,
      );
    });

    testWidgets('서버가 거절하면 사유를 알리고 글을 입력창에 되돌린다', (tester) async {
      final gateway = FakeMessageGateway();
      gateway.channel['projectId'] = 7;
      gateway.rejections['POST /chat/chat/channels/10/slash-commands'] = (
        403,
        'GitHub 이슈 생성 권한이 없습니다',
      );
      await pumpChannel(tester, gateway);

      await tester.enterText(find.byType(TextField), '/issue 로그인 버그');
      await tapComposerButton(tester);

      expect(find.text('(403) GitHub 이슈 생성 권한이 없습니다'), findsOneWidget);
      expect(input(tester).text, '/issue 로그인 버그');
    });

    testWidgets('파일과 함께 보내면 보내지 않고 글과 파일을 입력창에 남긴다', (tester) async {
      final gateway = FakeMessageGateway();
      gateway.channel['projectId'] = 7;
      await pumpChannel(
        tester,
        gateway,
        pickFiles: ({images = false}) async => [uploadFileOf('화면.png')],
      );

      await tapComposerButton(tester, last: false);
      await tester.tap(find.text('사진'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '/issue 버그');
      await tapComposerButton(tester);

      expect(find.text('커맨드는 파일과 함께 보낼 수 없어요. 파일을 빼고 보내 주세요.'), findsOneWidget);
      expect(input(tester).text, '/issue 버그');
      expect(find.byTooltip('화면.png 빼기'), findsOneWidget);
      expect(
        gateway.calls,
        isNot(contains('POST /chat/chat/channels/10/messages')),
      );
      expect(
        gateway.calls.where((c) => c.contains('/slash-commands')),
        isEmpty,
      );
      expect(gateway.calls.where((c) => c.contains('/files/')), isEmpty);
    });
  });

  group('DM 상대 차단', () {
    /// 나(1)와 도윤(2)의 DM 채널 10. 서버는 DM 채널에 팀을 두지 않는다.
    FakeMessageGateway dmGateway() =>
        FakeMessageGateway(messages: [otherMessage])
          ..memberIds.removeWhere((id) => id == 3)
          ..channel['teamId'] = null;

    testWidgets('메뉴에서 차단하면 한 번 더 묻고 차단한 뒤 입력창 위에 알린다', (tester) async {
      final gateway = dmGateway();
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);
      expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsNothing);

      await tester.tap(find.bySemanticsLabel('대화 설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('차단하기'));
      await tester.pumpAndSettle();
      expect(find.text('도윤님을 차단할까요?'), findsOneWidget);
      await tester.tap(find.text('차단'));
      await tester.pumpAndSettle();

      expect(gateway.blockedIds, {2});
      expect(find.text('차단했어요. 상대가 보내는 DM을 받지 않아요.'), findsOneWidget);
      expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsOneWidget);
      // 서버는 차단한 쪽이 보내는 메시지를 막지 않아 입력창은 그대로 둔다.
      expect(find.text('메시지를 입력하세요'), findsOneWidget);
    });

    testWidgets('차단 확인을 취소하면 요청을 보내지 않는다', (tester) async {
      final gateway = dmGateway();
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);

      await tester.tap(find.bySemanticsLabel('대화 설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('차단하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(gateway.blockedIds, isEmpty);
      expect(gateway.calls, isNot(contains('POST /chat/chat/block/2')));
    });

    testWidgets('차단한 상대면 메뉴에서 바로 차단을 푼다', (tester) async {
      final gateway = dmGateway()..blockedIds.add(2);
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);
      expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('대화 설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('차단 해제'));
      await tester.pumpAndSettle();

      expect(gateway.blockedIds, isEmpty);
      expect(find.text('차단을 풀었어요.'), findsOneWidget);
      expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsNothing);
    });

    testWidgets('상대가 나를 차단해 보내기가 거절되면 서버 사유를 알린다', (tester) async {
      final gateway = dmGateway()
        ..rejections['POST /chat/chat/channels/10/messages'] = (
          403,
          '상대방이 회원님을 차단하여 메시지를 보낼 수 없습니다',
        );
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);

      await tester.enterText(find.byType(TextField), '안녕');
      await tester.tap(
        find
            .descendant(
              of: find.byType(CoworkMessageComposer),
              matching: find.byType(InkWell),
            )
            .last,
      );
      await tester.pumpAndSettle();

      expect(find.text('(403) 상대방이 회원님을 차단하여 메시지를 보낼 수 없습니다'), findsOneWidget);
    });

    testWidgets('차단 상태를 못 읽었으면 메뉴 대신 알리고 다시 읽는다', (tester) async {
      final gateway = dmGateway()..failingOnce.add('GET /chat/chat/block');
      await pumpChannel(tester, gateway, dmName: '도윤', isDirect: true);

      await tester.tap(find.bySemanticsLabel('대화 설정'));
      await tester.pumpAndSettle();

      expect(find.text('차단 상태를 불러오지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
      expect(find.text('차단하기'), findsNothing);
      expect(
        gateway.calls.where((call) => call == 'GET /chat/chat/block'),
        hasLength(2),
      );
    });

    testWidgets('알림처럼 채널 id 만으로 열어도 서버가 DM 이라 하면 차단 메뉴를 둔다', (tester) async {
      final gateway = dmGateway()..blockedIds.add(2);
      await pumpChannel(tester, gateway);

      // 채널 이름(서버는 DM 채널 이름을 `DM` 으로 둔다) 대신 DM 머리를 보인다.
      expect(find.text('다이렉트 메시지'), findsOneWidget);
      expect(find.bySemanticsLabel('채널 설정'), findsNothing);
      expect(find.text('차단한 사용자예요. 상대가 보내는 DM을 받지 않아요.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('대화 설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('차단 해제'));
      await tester.pumpAndSettle();

      expect(gateway.blockedIds, isEmpty);
      expect(find.text('차단을 풀었어요.'), findsOneWidget);
    });

    testWidgets('채널이면 차단 상태를 읽지 않는다', (tester) async {
      final gateway = FakeMessageGateway(messages: [otherMessage]);
      await pumpChannel(tester, gateway);

      expect(gateway.calls, isNot(contains('GET /chat/chat/block')));
    });
  });
}
