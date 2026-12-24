import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/project/data/model/requests/update_project_request.dart';
import 'package:cowork_app/feature/project/data/repositories/project_repository.dart';
import 'package:cowork_app/feature/project/presentation/blocs/project_settings/project_settings_bloc.dart';
import 'package:cowork_app/feature/project/presentation/views/project_settings_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../channel/chat_test_server.dart' show FakeChatSocket;

/// 프로젝트 7(팀 1) 하나를 들고 있는 가짜 게이트웨이.
class _FakeProjectGateway implements HttpClientAdapter {
  final project = <String, dynamic>{
    'id': 7,
    'teamId': 1,
    'name': '앱',
    'description': '모바일 앱',
    'status': 'ACTIVE',
    'memberCount': 2,
    'isPrivate': false,
  };

  /// 프로젝트를 볼 수 있는 사용자 id → 이름.
  final members = <int, String>{1: '나', 2: '민수'};

  final calls = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  /// 요청별로 걸어 두면 그 상태 코드와 서버 사유(`message`)로 거절한다.
  final rejections = <String, (int, String)>{};

  /// 요청별로 걸어 두면 그 응답을 Future 가 끝날 때까지 붙잡는다.
  final gates = <String, Future<void>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((c) => c).toList();
      if (bytes.isNotEmpty) {
        bodies[call] = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      }
    }
    await gates[call];
    if (rejections[call] case (final status, final message)) {
      return _json({'message': message}, status);
    }
    return switch (call) {
      'GET /project/projects/7' => _ok(project),
      'PATCH /project/projects/7' => _ok(project..addAll(bodies[call]!)),
      'DELETE /project/projects/7' => ResponseBody.fromString('', 204),
      'GET /project/projects/7/members' => _ok([
        for (final id in members.keys)
          {'projectId': 7, 'userId': id, 'write': id == 1},
      ]),
      'GET /user/users/batch' => _ok({
        'users': [
          for (final id in options.uri.queryParameters['ids']!.split(','))
            {'id': int.parse(id), 'name': members[int.parse(id)] ?? ''},
        ],
      }),
      _ => _json({'message': '없는 경로: $call'}, 404),
    };
  }

  static ResponseBody _ok(Object data) =>
      _json({'status': 'OK', 'code': 200, 'message': 'OK', 'data': data});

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

Dio _dioOf(_FakeProjectGateway gateway, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = gateway;

ProjectRepository _projects(_FakeProjectGateway gateway) =>
    ProjectRepository.withDio(_dioOf(gateway, 'project'));

ProfileRepository _profiles(_FakeProjectGateway gateway) =>
    ProfileRepository.withDio(_dioOf(gateway, 'user'));

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<ProjectSettingsBloc> _loaded(
  _FakeProjectGateway gateway, {
  FakeChatSocket? socket,
}) async {
  final bloc = ProjectSettingsBloc(
    projectId: 7,
    projectRepository: _projects(gateway),
    profileRepository: _profiles(gateway),
    socket: socket ?? FakeChatSocket(),
  )..add(const ProjectSettingsEvent.requested());
  await bloc.stream.firstWhere((s) => s is AsyncSuccess<ProjectSettingsData>);
  gateway.calls.clear();
  return bloc;
}

ProjectSettingsData _data(ProjectSettingsBloc bloc) =>
    (bloc.state as AsyncSuccess<ProjectSettingsData>).data;

void main() {
  group('저장소', () {
    test('프로젝트 상세에서 팀과 이름·설명을 읽는다', () async {
      final project = await _projects(_FakeProjectGateway()).fetchProject(7);

      expect(project.teamId, 1);
      expect(project.name, '앱');
      expect(project.description, '모바일 앱');
    });

    test('프로젝트 멤버는 사용자 id 목록이다', () async {
      final members = await _projects(_FakeProjectGateway()).fetchMembers(7);

      expect([for (final member in members) member.userId], [1, 2]);
    });

    test('프로젝트 수정은 바꾼 필드만 보내고, 빈 설명도 보낸다', () async {
      final gateway = _FakeProjectGateway();
      final repository = _projects(gateway);

      await repository.updateProject(7, const UpdateProjectRequest(name: '웹'));
      expect(gateway.bodies['PATCH /project/projects/7'], {'name': '웹'});

      await repository.updateProject(
        7,
        const UpdateProjectRequest(description: ''),
      );
      expect(gateway.bodies['PATCH /project/projects/7'], {'description': ''});
    });

    test('프로젝트 삭제는 DELETE 를 보낸다', () async {
      final gateway = _FakeProjectGateway();

      await _projects(gateway).deleteProject(7);

      expect(gateway.calls, ['DELETE /project/projects/7']);
    });
  });

  group('Bloc', () {
    test('프로젝트 정보와 멤버 이름을 불러온다', () async {
      final bloc = await _loaded(_FakeProjectGateway());
      addTearDown(bloc.close);

      final settings = _data(bloc).settings;
      expect(settings.name, '앱');
      expect(settings.description, '모바일 앱');
      expect([for (final member in settings.members) member.name], ['나', '민수']);
    });

    test('멤버 이름을 못 읽어도 화면은 열고 알 수 없음으로 둔다', () async {
      final gateway = _FakeProjectGateway()
        ..rejections['GET /user/users/batch'] = (503, '잠시 후');
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);

      expect(
        [for (final member in _data(bloc).settings.members) member.name],
        ['알 수 없음', '알 수 없음'],
      );
    });

    test('불러오기가 실패하면 서버 사유로 실패 상태가 된다', () async {
      final gateway = _FakeProjectGateway()
        ..rejections['GET /project/projects/7'] = (404, '프로젝트가 없습니다.');
      final bloc = ProjectSettingsBloc(
        projectId: 7,
        projectRepository: _projects(gateway),
        profileRepository: _profiles(gateway),
        socket: FakeChatSocket(),
      )..add(const ProjectSettingsEvent.requested());
      addTearDown(bloc.close);

      final state = await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<ProjectSettingsData>,
      );

      expect(
        (state as AsyncFailure<ProjectSettingsData>).message,
        '(404) 프로젝트가 없습니다.',
      );
    });

    test('이름을 바꾸면 앞뒤 공백을 떼고 이름만 보낸다', () async {
      final gateway = _FakeProjectGateway();
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);

      bloc.add(const ProjectSettingsEvent.nameChanged('  웹  '));
      await pumpEventQueue();

      expect(gateway.bodies['PATCH /project/projects/7'], {'name': '웹'});
      expect(_data(bloc).settings.name, '웹');
    });

    test('빈 이름은 보내지 않는다', () async {
      final gateway = _FakeProjectGateway();
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);

      bloc.add(const ProjectSettingsEvent.nameChanged('   '));
      await pumpEventQueue();

      expect(gateway.calls, isEmpty);
      expect(_data(bloc).settings.name, '앱');
    });

    test('설명을 비우면 빈 문자열을 보내 지운다', () async {
      final gateway = _FakeProjectGateway();
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);

      bloc.add(const ProjectSettingsEvent.descriptionChanged(''));
      await pumpEventQueue();

      expect(gateway.bodies['PATCH /project/projects/7'], {'description': ''});
      expect(_data(bloc).settings.description, '');
    });

    test('권한이 없어 거절되면 그 값만 되돌리고 서버 사유를 싣는다', () async {
      final gateway = _FakeProjectGateway()
        ..rejections['PATCH /project/projects/7'] = (403, '프로젝트 관리 권한이 없습니다.');
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);

      bloc.add(const ProjectSettingsEvent.nameChanged('웹'));
      await pumpEventQueue();

      expect(_data(bloc).settings.name, '앱');
      expect(_data(bloc).errorMessage, '(403) 프로젝트 관리 권한이 없습니다.');
    });

    test('이름을 연달아 바꾸고 나중 것이 실패하면 먼저 저장된 이름으로 되돌린다', () async {
      final gateway = _FakeProjectGateway();
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);
      const patch = 'PATCH /project/projects/7';
      final first = Completer<void>();
      final second = Completer<void>();
      gateway.gates[patch] = first.future;

      bloc.add(const ProjectSettingsEvent.nameChanged('B'));
      await pumpEventQueue();
      gateway.gates[patch] = second.future;
      bloc.add(const ProjectSettingsEvent.nameChanged('C'));
      await pumpEventQueue();
      // 앞 저장이 끝나기 전에는 다음 저장을 보내지 않는다.
      expect(gateway.calls, hasLength(1));

      first.complete();
      await pumpEventQueue();
      expect(gateway.calls, hasLength(2));
      gateway.rejections[patch] = (500, '서버 오류');
      second.complete();
      await pumpEventQueue();

      expect(_data(bloc).settings.name, 'B');
      expect(_data(bloc).errorMessage, '(500) 서버 오류');
    });

    test('먼저 바꾼 이름이 늦게 실패해도 나중에 저장된 이름을 지우지 않는다', () async {
      final gateway = _FakeProjectGateway();
      final bloc = await _loaded(gateway);
      addTearDown(bloc.close);
      const patch = 'PATCH /project/projects/7';
      final first = Completer<void>();
      final second = Completer<void>();
      gateway.rejections[patch] = (500, '서버 오류');
      gateway.gates[patch] = first.future;

      bloc.add(const ProjectSettingsEvent.nameChanged('B'));
      await pumpEventQueue();
      gateway.gates[patch] = second.future;
      bloc.add(const ProjectSettingsEvent.nameChanged('C'));
      await pumpEventQueue();
      first.complete();
      await pumpEventQueue();
      expect(gateway.calls, hasLength(2));
      expect(_data(bloc).settings.name, 'C');

      gateway.rejections.clear();
      second.complete();
      await pumpEventQueue();

      expect(_data(bloc).settings.name, 'C');
      expect(gateway.project['name'], 'C');
    });

    test('보던 프로젝트가 지워지면 닫을 사유를 싣는다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_FakeProjectGateway(), socket: socket);
      addTearDown(bloc.close);

      socket.push('project:deleted', {'projectId': 8, 'teamId': 1});
      await pumpEventQueue();
      expect(_data(bloc).closedReason, isNull);

      socket.push('project:deleted', {'projectId': 7, 'teamId': 1});
      await pumpEventQueue();
      expect(_data(bloc).closedReason, '프로젝트가 삭제됐어요.');
    });

    test('프로젝트의 팀에서 빠지면 닫을 사유를 싣고, 다른 팀이면 두지 않는다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(_FakeProjectGateway(), socket: socket);
      addTearDown(bloc.close);

      socket.push('team:access:revoked', {'teamId': 2});
      await pumpEventQueue();
      expect(_data(bloc).closedReason, isNull);

      socket.push('team:access:revoked', {'teamId': 1});
      await pumpEventQueue();
      expect(_data(bloc).closedReason, '팀에서 빠져서 이 프로젝트를 볼 수 없어요.');
    });
  });

  group('화면', () {
    /// 홈 자리의 화면 위에 프로젝트 설정을 띄운다. 돌려준 목록에 닫힐 때 결과가 남는다.
    Future<List<bool?>> pumpSettings(
      WidgetTester tester,
      _FakeProjectGateway gateway, {
      FakeChatSocket? socket,
    }) async {
      final results = <bool?>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () async => results.add(
                  await context.push<bool>('/projects/7/settings'),
                ),
                child: const Text('홈'),
              ),
            ),
          ),
          GoRoute(
            path: '/projects/7/settings',
            builder: (context, state) =>
                const ProjectSettingsView(projectId: 7),
          ),
        ],
      );
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: _projects(gateway)),
            RepositoryProvider.value(value: _profiles(gateway)),
            RepositoryProvider<ChatSocket>.value(
              value: socket ?? FakeChatSocket(),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: router,
          ),
        ),
      );
      await tester.tap(find.text('홈'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('프로젝트 이름·설명과 멤버를 보여 준다', (tester) async {
      await pumpSettings(tester, _FakeProjectGateway());

      expect(find.text('모바일 앱'), findsOneWidget);
      expect(find.text('멤버 2명'), findsOneWidget);
      expect(find.text('민수'), findsOneWidget);
    });

    testWidgets('프로젝트 이름을 눌러 고치면 서버에 보내고 새 이름이 보인다', (tester) async {
      final gateway = _FakeProjectGateway();
      await pumpSettings(tester, gateway);

      await tester.tap(find.text('프로젝트 이름'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '웹');
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(gateway.bodies['PATCH /project/projects/7'], {'name': '웹'});
      expect(find.text('웹'), findsWidgets);
    });

    testWidgets('바꾸기가 거절되면 서버 사유를 알린다', (tester) async {
      final gateway = _FakeProjectGateway()
        ..rejections['PATCH /project/projects/7'] = (403, '프로젝트 관리 권한이 없습니다.');
      await pumpSettings(tester, gateway);

      await tester.tap(find.text('프로젝트 설명'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '새 설명');
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(find.text('(403) 프로젝트 관리 권한이 없습니다.'), findsOneWidget);
      expect(find.text('모바일 앱'), findsOneWidget);
    });

    testWidgets('삭제를 확인하면 지우고 true 로 닫힌다', (tester) async {
      final gateway = _FakeProjectGateway();
      final results = await pumpSettings(tester, gateway);

      await tester.tap(find.text('프로젝트 삭제'));
      await tester.pumpAndSettle();
      expect(find.text('프로젝트를 삭제할까요?'), findsOneWidget);
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(gateway.calls, contains('DELETE /project/projects/7'));
      expect(results, [true]);
      expect(find.text('홈'), findsOneWidget);
    });

    testWidgets('삭제를 취소하면 보내지 않는다', (tester) async {
      final gateway = _FakeProjectGateway();
      await pumpSettings(tester, gateway);

      await tester.tap(find.text('프로젝트 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(gateway.calls, isNot(contains('DELETE /project/projects/7')));
      expect(find.text('프로젝트 설정'), findsOneWidget);
    });

    testWidgets('삭제가 거절되면 다이얼로그에 사유를 보이고 닫지 않는다', (tester) async {
      final gateway = _FakeProjectGateway()
        ..rejections['DELETE /project/projects/7'] = (403, '권한이 없습니다.');
      final results = await pumpSettings(tester, gateway);

      await tester.tap(find.text('프로젝트 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.text('프로젝트를 삭제하지 못했어요.\n(403) 권한이 없습니다.'), findsOneWidget);
      expect(results, isEmpty);
    });

    testWidgets('보는 동안 프로젝트가 지워지면 열린 시트까지 닫고 알린다', (tester) async {
      final socket = FakeChatSocket();
      final results = await pumpSettings(
        tester,
        _FakeProjectGateway(),
        socket: socket,
      );

      await tester.tap(find.text('프로젝트 설명'));
      await tester.pumpAndSettle();
      socket.push('project:deleted', {'projectId': 7, 'teamId': 1});
      await tester.pumpAndSettle();

      expect(find.text('프로젝트가 삭제됐어요.'), findsOneWidget);
      expect(find.text('홈'), findsOneWidget);
      expect(results, [null]);
    });

    testWidgets('삭제 응답보다 소켓 이벤트가 먼저 와도 한 번만 닫힌다', (tester) async {
      final socket = FakeChatSocket();
      final gateway = _FakeProjectGateway();
      final gate = Completer<void>();
      gateway.gates['DELETE /project/projects/7'] = gate.future;
      final results = await pumpSettings(tester, gateway, socket: socket);

      await tester.tap(find.text('프로젝트 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pump();
      socket.push('project:deleted', {'projectId': 7, 'teamId': 1});
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('프로젝트가 삭제됐어요.'), findsOneWidget);
      expect(find.text('홈'), findsOneWidget);
      expect(results, [null]);
    });

    testWidgets('직접 지운 뒤 소켓 이벤트가 와도 아래 화면은 닫지 않는다', (tester) async {
      final socket = FakeChatSocket();
      final results = await pumpSettings(
        tester,
        _FakeProjectGateway(),
        socket: socket,
      );

      await tester.tap(find.text('프로젝트 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      // 설정이 true 로 닫히기 시작할 때까지 한 프레임씩 넘긴다.
      for (var i = 0; i < 20 && results.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(results, [true]);
      // 닫히는 애니메이션 도중 서버가 보낸 삭제 이벤트가 온다.
      socket.push('project:deleted', {'projectId': 7, 'teamId': 1});
      await tester.pumpAndSettle();

      expect(results, [true]);
      expect(find.text('홈'), findsOneWidget);
    });
  });
}
