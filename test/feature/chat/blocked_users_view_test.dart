import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/chat/presentation/views/blocked_users_view.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dm_test_server.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, FakeDmGateway gateway) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<DmRepository>.value(
            value: dmRepositoryOf(gateway),
          ),
          RepositoryProvider<ProfileRepository>.value(
            value: dmProfileRepositoryOf(gateway),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const BlockedUsersView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('차단한 사용자를 이름순으로 보인다', (tester) async {
    await pumpView(tester, FakeDmGateway()..blockedIds.addAll([3, 2]));

    expect(find.text('도윤'), findsOneWidget);
    expect(find.text('서연'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('도윤')).dy,
      lessThan(tester.getTopLeft(find.text('서연')).dy),
    );
  });

  testWidgets('차단한 사용자가 없으면 빈 화면을 보인다', (tester) async {
    await pumpView(tester, FakeDmGateway());

    expect(find.text('차단한 사용자가 없어요'), findsOneWidget);
  });

  testWidgets('차단 해제를 확인하면 풀고 목록에서 뺀다', (tester) async {
    final gateway = FakeDmGateway()..blockedIds.addAll([2, 3]);
    await pumpView(tester, gateway);

    await tester.tap(find.text('차단 해제').first);
    await tester.pumpAndSettle();
    expect(find.text('도윤님의 차단을 풀까요?'), findsOneWidget);
    await tester.tap(find.text('차단 해제').last);
    await tester.pumpAndSettle();

    expect(gateway.blockedIds, {2});
    expect(find.text('도윤'), findsNothing);
    expect(find.text('서연'), findsOneWidget);
  });

  testWidgets('차단 해제 확인을 취소하면 그대로 둔다', (tester) async {
    final gateway = FakeDmGateway()..blockedIds.add(2);
    await pumpView(tester, gateway);

    await tester.tap(find.text('차단 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(gateway.blockedIds, {2});
    expect(find.text('서연'), findsOneWidget);
  });

  testWidgets('해제가 실패하면 사유를 알리고 목록에 둔다', (tester) async {
    final gateway = FakeDmGateway()
      ..blockedIds.add(2)
      ..failing = 'DELETE /chat/chat/block/2';
    await pumpView(tester, gateway);

    await tester.tap(find.text('차단 해제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('차단 해제').last);
    await tester.pumpAndSettle();

    expect(find.text('(500) 서버 오류'), findsOneWidget);
    expect(find.text('서연'), findsOneWidget);
  });

  testWidgets('목록을 못 읽으면 다시 시도할 수 있다', (tester) async {
    final gateway = FakeDmGateway()
      ..blockedIds.add(2)
      ..failing = 'GET /chat/chat/block';
    await pumpView(tester, gateway);
    expect(find.text('차단 목록을 불러오지 못했어요'), findsOneWidget);

    gateway.failing = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('서연'), findsOneWidget);
  });

  group('이름으로 구분할 수 없으면 id 를 함께 보인다', () {
    testWidgets('이름을 못 읽으면 목록과 확인창에 id 를 보인다', (tester) async {
      final gateway = FakeDmGateway()
        ..blockedIds.addAll([2, 3])
        ..failing = 'GET /user/users/batch';
      await pumpView(tester, gateway);

      expect(find.text('알 수 없음'), findsNWidgets(2));
      expect(find.text('ID 2'), findsOneWidget);
      expect(find.text('ID 3'), findsOneWidget);

      // id 순으로 놓여 3 이 아래다.
      await tester.tap(find.text('차단 해제').last);
      await tester.pumpAndSettle();
      expect(find.text('알 수 없음(ID 3)님의 차단을 풀까요?'), findsOneWidget);
      await tester.tap(find.text('차단 해제').last);
      await tester.pumpAndSettle();

      expect(gateway.blockedIds, {2});
      expect(find.text('ID 3'), findsNothing);
      expect(find.text('ID 2'), findsOneWidget);
    });

    testWidgets('이름이 같은 사람끼리는 id 를 보인다', (tester) async {
      final gateway = FakeDmGateway()
        ..users[4] = '서연'
        ..blockedIds.addAll([2, 3, 4]);
      await pumpView(tester, gateway);

      expect(find.text('서연'), findsNWidgets(2));
      expect(find.text('ID 2'), findsOneWidget);
      expect(find.text('ID 4'), findsOneWidget);
      // 이름이 하나뿐인 사람은 이름만 보인다.
      expect(find.text('ID 3'), findsNothing);

      await tester.tap(find.text('차단 해제').last);
      await tester.pumpAndSettle();
      expect(find.text('서연(ID 4)님의 차단을 풀까요?'), findsOneWidget);
    });

    testWidgets('이름으로 구분되면 확인창에 id 를 넣지 않는다', (tester) async {
      await pumpView(tester, FakeDmGateway()..blockedIds.add(2));

      expect(find.text('ID 2'), findsNothing);
      await tester.tap(find.text('차단 해제'));
      await tester.pumpAndSettle();
      expect(find.text('서연님의 차단을 풀까요?'), findsOneWidget);
    });
  });
}
