import 'dart:async';

import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/chat/presentation/views/channel_view.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/voice/data/repositories/voice_repository.dart';
import 'package:cowork_app/feature/voice/presentation/views/voice_channel_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../channel/chat_test_server.dart' show FakeChatSocket;
import '../chat/channel_message_test_server.dart';
import 'voice_test_server.dart';

void main() {
  Future<void> pumpVoice(
    WidgetTester tester,
    FakeVoiceGateway gateway,
    FakeVoiceRoom room,
  ) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<VoiceRepository>.value(
            value: voiceRepositoryOf(gateway),
          ),
          RepositoryProvider<ProfileRepository>.value(
            value: voiceProfileRepositoryOf(gateway),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: VoiceChannelView(channelId: 10, createRoom: () => room),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 사용자 [userId] 아바타 둘레의 테두리 색.
  Color ringOf(WidgetTester tester, int userId) {
    final ring = tester.widget<Container>(
      find.byKey(ValueKey('voice-avatar-$userId')),
    );
    return ((ring.decoration! as BoxDecoration).border! as Border).top.color;
  }

  testWidgets('참여 전에는 지금 참여자와 참여하기 버튼을 보인다', (tester) async {
    await pumpVoice(tester, FakeVoiceGateway(), FakeVoiceRoom());

    expect(find.text('1명이 대화 중'), findsOneWidget);
    expect(find.text('도윤'), findsOneWidget);
    expect(find.text('참여하기'), findsOneWidget);
    expect(find.text('나가기'), findsNothing);
  });

  testWidgets('아무도 없으면 빈 화면 안내를 보인다', (tester) async {
    await pumpVoice(
      tester,
      FakeVoiceGateway()..participants = [],
      FakeVoiceRoom(),
    );

    expect(find.text('지금 음성 채널에 아무도 없어요'), findsOneWidget);
    expect(find.text('참여하기'), findsOneWidget);
  });

  testWidgets('참여하면 나를 포함한 참여자와 마이크·나가기 버튼을 보인다', (tester) async {
    await pumpVoice(tester, FakeVoiceGateway(), FakeVoiceRoom());

    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(find.text('참여 중 · 2명'), findsOneWidget);
    expect(find.text('나 (나)'), findsOneWidget);
    expect(find.text('도윤'), findsOneWidget);
    expect(find.bySemanticsLabel('마이크 끄기'), findsOneWidget);
    expect(find.byIcon(Icons.mic), findsOneWidget);
    expect(find.text('나가기'), findsOneWidget);
    expect(find.text('참여하기'), findsNothing);
  });

  testWidgets('입장 응답을 기다리는 동안 연결 중을 보인다', (tester) async {
    final gateway = FakeVoiceGateway();
    final room = FakeVoiceRoom()..holdConnect = Completer();
    await pumpVoice(tester, gateway, room);

    await tester.tap(find.text('참여하기'));
    await tester.pump();
    await tester.pump();

    expect(find.text('연결 중'), findsOneWidget);
    expect(find.text('참여하기'), findsNothing);

    room.holdConnect!.complete();
    await tester.pumpAndSettle();
    expect(find.text('나가기'), findsOneWidget);
  });

  testWidgets('말하는 사람은 아바타 테두리로, 마이크를 끈 사람은 아이콘으로 보인다', (tester) async {
    final room = FakeVoiceRoom();
    await pumpVoice(tester, FakeVoiceGateway(), room);
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(ringOf(tester, 2), Colors.transparent);
    expect(find.byIcon(Icons.mic_off), findsNothing);

    room
      ..speaking.add(2)
      ..mutedOthers.add(2)
      ..notify();
    await tester.pumpAndSettle();

    expect(ringOf(tester, 2), AppColors.green500);
    expect(ringOf(tester, 1), Colors.transparent);
    expect(find.byIcon(Icons.mic_off), findsOneWidget);
  });

  testWidgets('마이크 버튼으로 끄면 마이크 켜기 버튼으로 바뀐다', (tester) async {
    final room = FakeVoiceRoom();
    await pumpVoice(tester, FakeVoiceGateway(), room);
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('마이크 끄기'));
    await tester.pumpAndSettle();

    expect(room.micEnabled, isFalse);
    expect(find.bySemanticsLabel('마이크 켜기'), findsOneWidget);
    expect(find.byIcon(Icons.mic_off), findsWidgets);
  });

  testWidgets('말하기 권한이 없으면 안내를 보이고 마이크 버튼을 잠근다', (tester) async {
    final room = FakeVoiceRoom(canSpeak: false);
    await pumpVoice(tester, FakeVoiceGateway(), room);
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(find.text('말하기 권한이 없어 듣기만 할 수 있어요'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('마이크 켜기'));
    await tester.pumpAndSettle();
    expect(room.micEnabled, isFalse);
  });

  testWidgets('말하기 권한이 있으면 듣기 안내를 보이지 않는다', (tester) async {
    await pumpVoice(tester, FakeVoiceGateway(), FakeVoiceRoom());
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(find.text('말하기 권한이 없어 듣기만 할 수 있어요'), findsNothing);
  });

  testWidgets('입장을 거절하면 사유를 스낵바로 알린다', (tester) async {
    final gateway = FakeVoiceGateway()..failJoin = (403, '음성 채널 연결 권한이 없습니다.');
    await pumpVoice(tester, gateway, FakeVoiceRoom());

    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    expect(find.text('(403) 음성 채널 연결 권한이 없습니다.'), findsOneWidget);
    expect(find.text('참여하기'), findsOneWidget);
  });

  testWidgets('나가기를 누르면 참여 전 화면으로 돌아간다', (tester) async {
    final gateway = FakeVoiceGateway();
    final room = FakeVoiceRoom();
    await pumpVoice(tester, gateway, room);
    await tester.tap(find.text('참여하기'));
    await tester.pumpAndSettle();

    // 방 변경 구독을 끊는 Future 는 테스트의 가짜 시간 밖에서 끝나, 실제 시간으로 기다린다.
    await tester.tap(find.text('나가기'));
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();

    expect(room.disconnected, isTrue);
    expect(find.text('참여하기'), findsOneWidget);
    expect(find.text('1명이 대화 중'), findsOneWidget);
  });

  testWidgets('음성 채널 화면은 안내 대신 음성 채널 본문을 연다', (tester) async {
    final gateway = FakeMessageGateway();
    gateway.channel['viewType'] = 'VOICE';
    final voice = FakeVoiceGateway();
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
          RepositoryProvider.value(value: voiceProfileRepositoryOf(voice)),
          RepositoryProvider.value(value: voiceRepositoryOf(voice)),
          RepositoryProvider<ChatSocket>.value(value: FakeChatSocket()),
        ],
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const ChannelView(channelId: 10),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VoiceChannelView), findsOneWidget);
    expect(find.text('참여하기'), findsOneWidget);
    expect(find.text('아직 앱에서 열 수 없는 채널이에요'), findsNothing);
  });
}
