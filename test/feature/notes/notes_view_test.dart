import 'package:cowork_app/feature/notes/presentation/views/notes_view.dart';
import 'package:cowork_app/feature/notes/presentation/widgets/note_choice_chip.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notes_test_server.dart';

/// 작성자 1(로그인 사용자)의 회의록.
const _mine = '2026 1분기 킥오프 회의';

/// 작성자 4의 회의록.
const _others = '스프린트 회고 #3';

void main() {
  setUp(() => ProfileStore.instance.currentUserId = 1);

  testWidgets('회의록 화면이 헤더와 서버가 준 카드를 렌더링한다', (tester) async {
    await tester.pumpWidget(notesTestApp(const NotesView(), FakeNotesServer()));
    await tester.pumpAndSettle();

    // 헤더
    expect(find.text('회의록'), findsWidgets);
    expect(find.text('새 노트'), findsOneWidget);
    // 서버가 준 카드 제목
    expect(find.text(_mine), findsOneWidget);
    expect(find.text(_others), findsOneWidget);
  });

  group('밀어서 삭제', () {
    late FakeNotesServer server;

    Future<void> swipe(WidgetTester tester, String title) async {
      await tester.drag(find.text(title), const Offset(-500, 0));
      await tester.pumpAndSettle();
    }

    /// 확인 다이얼로그에서 삭제를 누르고 서버 응답까지 반영한다.
    ///
    /// 카드가 빠지면 그릴 프레임이 없어 `pumpAndSettle` 이 바로 끝난다. 그 사이
    /// 삭제 요청은 아직 서버에 닿지 않았으므로 시간을 한 번 더 흘린다.
    Future<void> confirmDelete(WidgetTester tester) async {
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
    }

    bool deleted() => server.requests.any((r) => r.$1 == 'DELETE');

    setUp(() => server = FakeNotesServer());

    testWidgets('내 회의록은 확인 후 목록에서 빠지고 서버에 지운다', (tester) async {
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();

      await swipe(tester, _mine);
      expect(find.text('회의록을 삭제할까요?'), findsOneWidget);
      await confirmDelete(tester);

      expect(find.text(_mine), findsNothing);
      final deleteAt = server.requests.indexWhere((r) => r.$1 == 'DELETE');
      expect(
        server.requests[deleteAt].$2,
        '/channel/channels/10/meeting-notes/1',
      );
      // 지운 뒤 목록을 다시 읽어 서버와 맞춘다.
      expect(
        server.requests.skip(deleteAt + 1).map((r) => r.$1),
        contains('GET'),
      );
      expect(find.text(_mine), findsNothing);
    });

    testWidgets('취소하면 카드가 그대로 남고 서버에 묻지 않는다', (tester) async {
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();

      await swipe(tester, _mine);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(find.text(_mine), findsOneWidget);
      expect(deleted(), isFalse);
    });

    testWidgets('남의 회의록은 밀어도 삭제를 묻지 않는다', (tester) async {
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();

      await swipe(tester, _others);

      expect(find.text('회의록을 삭제할까요?'), findsNothing);
      expect(find.text(_others), findsOneWidget);
    });

    testWidgets('서버가 거절하면 카드를 되돌리고 사유를 알린다', (tester) async {
      server.failDelete = (403, '작성자만 삭제할 수 있습니다.');
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();

      await swipe(tester, _mine);
      await confirmDelete(tester);

      expect(deleted(), isTrue);
      expect(find.text(_mine), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('당겨서 새로고침', () {
    late FakeNotesServer server;

    setUp(() => server = FakeNotesServer());

    /// [finder] 를 아래로 당긴다. 조회가 끝나지 않으면 인디케이터가 계속 돌아
    /// `pumpAndSettle` 이 시간 초과로 실패한다.
    Future<void> pullDown(WidgetTester tester, Finder finder) async {
      await tester.fling(finder, const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
    }

    testWidgets('서버 목록을 다시 읽어 반영한다', (tester) async {
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();
      server.notes.first['title'] = '다른 사람이 고친 제목';

      await pullDown(tester, find.text(_mine));

      expect(find.text('다른 사람이 고친 제목'), findsOneWidget);
      expect(find.text(_mine), findsNothing);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });

    testWidgets('빈 화면에서도 당겨서 다시 읽는다', (tester) async {
      final seeded = [...server.notes];
      server.notes.clear();
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();
      expect(find.text('아직 회의록이 없어요'), findsOneWidget);
      server.notes.addAll(seeded);

      await pullDown(tester, find.text('아직 회의록이 없어요'));

      expect(find.text(_mine), findsOneWidget);
    });

    testWidgets('실패하면 보던 목록은 두고 사유를 알린 뒤 인디케이터를 멈춘다', (tester) async {
      await tester.pumpWidget(notesTestApp(const NotesView(), server));
      await tester.pumpAndSettle();
      server.failList = (500, '잠시 후 다시 시도해 주세요.');

      await pullDown(tester, find.text(_mine));

      expect(find.text('(500) 잠시 후 다시 시도해 주세요.'), findsOneWidget);
      expect(find.text(_mine), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('회의록 채널 화면', () {
    late FakeNotesServer server;

    // 기본 800x600 뷰에서는 시트 하단 CTA가 화면 밖이라 폰 크기로 맞춘다.
    setUp(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(400, 900);
      view.devicePixelRatio = 1;
      addTearDown(view.reset);
      server = FakeNotesServer()
        ..notes.add({
          'id': 9,
          'channelId': 11,
          'title': '주간 회의 기록',
          'createdBy': 2,
          'createdAt': '2026-03-20T09:00:00Z',
          'content': '{}',
        });
    });

    Future<void> pumpChannel(WidgetTester tester, int channelId) async {
      await tester.pumpWidget(
        notesRouterTestApp(
          notesTestRouter(home: NotesView(channelId: channelId)),
          server,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byTooltip('새 노트'));
      await tester.pumpAndSettle();
    }

    testWidgets('그 채널의 회의록만 보이고 앱바 대신 새 노트 버튼을 띄운다', (tester) async {
      await pumpChannel(tester, 10);

      expect(find.text(_mine), findsOneWidget);
      expect(find.text(_others), findsOneWidget);
      expect(find.text('주간 회의 기록'), findsNothing);
      // 머리는 채널 화면이 그린다.
      expect(find.text('회의 기록 · 템플릿 기반 작성'), findsNothing);
      expect(find.byTooltip('새 노트'), findsOneWidget);
      // 팀·채널 목록을 훑지 않는다.
      expect(
        server.requests.where((request) => request.$2.startsWith('/team/')),
        isEmpty,
      );
    });

    testWidgets('목록을 못 읽으면 빈 목록 대신 오류를 보인다', (tester) async {
      server.failList = (403, '채널 멤버만 볼 수 있습니다.');
      await pumpChannel(tester, 10);

      expect(find.text('회의록을 불러오지 못했어요'), findsOneWidget);
      expect(find.text('아직 회의록이 없어요'), findsNothing);
      expect(find.byTooltip('새 노트'), findsNothing);
    });

    testWidgets('새 노트는 채널을 고르지 않고 이 채널에 만든 뒤 목록을 다시 읽는다', (tester) async {
      await pumpChannel(tester, 10);
      await openSheet(tester);

      // 채널은 정해져 있어 칩이 없고, 이 채널의 기본 템플릿을 먼저 고른다.
      expect(find.byType(NoteChoiceChip), findsNothing);
      expect(
        tester
            .widget<CoworkOptionCard>(
              find.widgetWithText(CoworkOptionCard, '주간 회의'),
            )
            .selected,
        isTrue,
      );

      await tester.enterText(find.byType(TextFormField), '주간 스크럼');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CoworkButton, '노트 만들기'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, '이름을 쉼표로 구분해 적어 주세요'),
        '김준혁, 도윤',
      );
      await tester.enterText(
        find.widgetWithText(TextField, '논의할 주제를 입력하세요'),
        '배포 일정',
      );
      await tester.tap(find.widgetWithText(CoworkButton, '저장'));
      await tester.pumpAndSettle();

      expect(find.text('회의록을 만들었어요.'), findsOneWidget);
      expect(find.text('주간 스크럼'), findsOneWidget);
      expect(server.notes.first['channelId'], 10);
      // 시트도 채널 목록을 읽지 않는다.
      expect(
        server.requests.where((request) => request.$2.startsWith('/team/')),
        isEmpty,
      );
    });

    testWidgets('템플릿이 없는 채널이면 시트가 입력 전에 알린다', (tester) async {
      await pumpChannel(tester, 11);
      expect(find.text('주간 회의 기록'), findsOneWidget);
      await openSheet(tester);

      expect(find.text('이 채널에는 템플릿이 없어요'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(find.byType(TextFormField)).enabled,
        isFalse,
      );
      expect(
        tester
            .widget<CoworkButton>(find.widgetWithText(CoworkButton, '노트 만들기'))
            .enabled,
        isFalse,
      );
    });

    testWidgets('내 회의록을 밀어 지우면 이 채널만 다시 읽는다', (tester) async {
      await pumpChannel(tester, 10);
      server.requests.clear();

      await tester.drag(find.text(_mine), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();

      expect(find.text(_mine), findsNothing);
      expect(
        [
          for (final (method, path, _) in server.requests)
            if (!path.startsWith('/user/')) '$method $path',
        ],
        [
          'DELETE /channel/channels/10/meeting-notes/1',
          'GET /channel/channels/10/meeting-notes',
        ],
      );
    });

    testWidgets('카드를 누르면 상세로 간다', (tester) async {
      await pumpChannel(tester, 11);

      await tester.tap(find.text('주간 회의 기록'));
      await tester.pumpAndSettle();

      expect(find.text('주간 회의 기록'), findsOneWidget);
      expect(find.byTooltip('새 노트'), findsNothing);
    });
  });
}
