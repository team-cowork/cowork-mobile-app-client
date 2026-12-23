import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/profile/presentation/widgets/user_profile_sheet.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../chat/dm_test_server.dart';

/// DM 게이트웨이에 `GET /users/{id}` 를 더한 가짜 서버.
class _ProfileGateway extends FakeDmGateway {
  final profiles = <int, Map<String, dynamic>>{
    1: {'id': 1, 'name': '나'},
    2: {
      'id': 2,
      'name': '서연',
      'nickname': 'seoyeon',
      'status': 'online',
      'status_message': '리뷰 환영',
      'description': '서버를 만들어요',
      'github_id': 'seoyeon-dev',
    },
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api', '');
    final match = RegExp(r'^/user/users/(\d+)$').firstMatch(path);
    if (options.method != 'GET' || match == null) {
      return super.fetch(options, requestStream, cancelFuture);
    }
    final call = 'GET $path';
    calls.add(call);
    final user = profiles[int.parse(match.group(1)!)];
    if (call == failing || user == null) {
      return _json({'message': '사용자를 찾을 수 없어요'}, 404);
    }
    return _json({'status': 'OK', 'code': 200, 'message': 'OK', 'data': user});
  }

  static ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
}

void main() {
  setUp(() => ProfileStore.instance.currentUserId = 1);
  tearDown(() => ProfileStore.instance.currentUserId = null);

  Future<void> pumpSheet(
    WidgetTester tester,
    _ProfileGateway gateway, {
    int userId = 2,
    int? currentChannelId,
  }) async {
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
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, _) => Scaffold(
                  body: TextButton(
                    onPressed: () => UserProfileSheet.show(
                      context,
                      userId,
                      currentChannelId: currentChannelId,
                    ),
                    child: const Text('열기'),
                  ),
                ),
              ),
              GoRoute(
                path: '/chat/channel/:channelId',
                builder: (_, state) => Text(
                  '대화 ${state.pathParameters['channelId']} '
                  '${state.uri.queryParameters['dmName']} '
                  'dm=${state.uri.queryParameters.containsKey('dm')}',
                ),
              ),
              GoRoute(
                path: '/profile/edit',
                builder: (_, _) => const Text('프로필 편집 화면'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  testWidgets('이름·상태·상태 메시지·소개·GitHub 를 보여 준다', (tester) async {
    final gateway = _ProfileGateway();
    await pumpSheet(tester, gateway);

    expect(gateway.calls, contains('GET /user/users/2'));
    expect(find.text('서연'), findsOneWidget);
    expect(find.text('@seoyeon'), findsOneWidget);
    expect(find.text('온라인'), findsOneWidget);
    expect(find.text('리뷰 환영'), findsOneWidget);
    expect(find.text('서버를 만들어요'), findsOneWidget);
    expect(find.text('GitHub @seoyeon-dev'), findsOneWidget);
    expect(find.text('메시지 보내기'), findsOneWidget);
  });

  testWidgets('메시지 보내기를 누르면 DM 을 열고 그 대화로 간다', (tester) async {
    final gateway = _ProfileGateway();
    await pumpSheet(tester, gateway);

    await tester.tap(find.text('메시지 보내기'));
    await tester.pumpAndSettle();

    expect(gateway.bodies['POST /channel/dms'], {'targetUserId': 2});
    expect(find.text('대화 77 서연 dm=true'), findsOneWidget);
  });

  testWidgets('이미 그 사람과의 DM 안이면 시트만 닫는다', (tester) async {
    final gateway = _ProfileGateway();
    await pumpSheet(tester, gateway, currentChannelId: 77);

    await tester.tap(find.text('메시지 보내기'));
    await tester.pumpAndSettle();

    expect(gateway.calls, contains('POST /channel/dms'));
    expect(find.text('서연'), findsNothing);
    expect(find.text('열기'), findsOneWidget);
  });

  testWidgets('DM 을 못 열면 시트 안에 사유를 보이고 그대로 둔다', (tester) async {
    final gateway = _ProfileGateway()..failing = 'POST /channel/dms';
    await pumpSheet(tester, gateway);

    await tester.tap(find.text('메시지 보내기'));
    await tester.pumpAndSettle();

    expect(find.text('대화를 열지 못했어요'), findsOneWidget);
    expect(find.text('(500) 서버 오류'), findsOneWidget);
    expect(find.text('메시지 보내기'), findsOneWidget);
  });

  testWidgets('내 프로필이면 메시지 보내기 대신 프로필 편집으로 간다', (tester) async {
    final gateway = _ProfileGateway();
    await pumpSheet(tester, gateway, userId: 1);

    expect(find.text('메시지 보내기'), findsNothing);
    await tester.tap(find.text('프로필 편집'));
    await tester.pumpAndSettle();

    expect(find.text('프로필 편집 화면'), findsOneWidget);
    expect(gateway.calls, isNot(contains('POST /channel/dms')));
  });

  testWidgets('프로필을 못 읽으면 사유와 다시 시도를 보인다', (tester) async {
    final gateway = _ProfileGateway()..failing = 'GET /user/users/2';
    await pumpSheet(tester, gateway);

    expect(find.text('프로필을 불러오지 못했어요'), findsOneWidget);
    expect(find.text('(404) 사용자를 찾을 수 없어요'), findsOneWidget);

    gateway.failing = null;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();

    expect(find.text('서연'), findsOneWidget);
  });

  test('작성자 id 가 없으면(웹훅·시스템) 프로필 여는 콜백이 없다', () {
    expect(UserProfileSheet.opener(_FakeContext(), null), isNull);
    expect(UserProfileSheet.opener(_FakeContext(), 2), isNotNull);
  });
}

class _FakeContext extends Fake implements BuildContext {}
