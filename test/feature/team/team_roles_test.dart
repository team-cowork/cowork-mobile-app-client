import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/team/data/model/requests/create_team_role_request.dart';
import 'package:cowork_app/feature/team/data/model/requests/update_team_role_request.dart';
import 'package:cowork_app/feature/team/data/repositories/team_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_role_repository.dart';
import 'package:cowork_app/feature/team/presentation/blocs/team_role_detail/team_role_detail_bloc.dart';
import 'package:cowork_app/feature/team/presentation/blocs/team_roles/team_roles_bloc.dart';
import 'package:cowork_app/feature/team/presentation/views/team_role_detail_view.dart';
import 'package:cowork_app/feature/team/presentation/views/team_roles_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'team_role_test_server.dart';

TeamRolesBloc _rolesBloc(FakeRoleServer server) =>
    TeamRolesBloc(teamId: 1, teamRoleRepository: teamRoleRepositoryOf(server));

TeamRoleDetailBloc _detailBloc(FakeRoleServer server, {int roleId = 3}) =>
    TeamRoleDetailBloc(
      teamId: 1,
      roleId: roleId,
      teamRoleRepository: teamRoleRepositoryOf(server),
      teamRepository: teamRepositoryOfRoleServer(server),
      profileRepository: profileRepositoryOfRoleServer(server),
    );

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 기록은 비운다.
Future<B> _loaded<B extends Bloc<Object?, AsyncState<Object?>>>(
  B bloc,
  Object event,
  FakeRoleServer server,
) async {
  bloc.add(event);
  await bloc.stream.firstWhere((s) => s is AsyncSuccess || s is AsyncFailure);
  server.calls.clear();
  return bloc;
}

TeamRolesData _roles(TeamRolesBloc bloc) =>
    (bloc.state as AsyncSuccess<TeamRolesData>).data;

TeamRoleDetailData _detail(TeamRoleDetailBloc bloc) =>
    (bloc.state as AsyncSuccess<TeamRoleDetailData>).data;

/// 저장이 끝날 때까지 기다린다.
Future<void> _settled(TeamRoleDetailBloc bloc) => bloc.stream.firstWhere(
  (s) => s is AsyncSuccess<TeamRoleDetailData> && !s.data.saving,
);

void main() {
  group('저장소', () {
    test('역할과 권한 카탈로그를 읽는다', () async {
      final repository = teamRoleRepositoryOf(FakeRoleServer());

      final roles = await repository.fetchRoles(1);
      final groups = await repository.fetchPermissionGroups();

      expect(roles.map((r) => r.name), ['@everyone', '소유자', '디자이너']);
      expect(roles.last.colorHex, '#5865F2');
      expect(roles.last.priority, 10);
      expect(roles.first.isDefault, isTrue);
      expect(groups.map((g) => g.title), ['팀 관리', '멤버 관리']);
      expect(groups.first.permissions.last.key, 'manage_team');
      expect(groups.first.permissions.last.title, '팀 관리');
    });

    test('역할 작업은 멱등 키를 붙여 보내고 끝날 때까지 결과를 다시 읽는다', () async {
      final server = FakeRoleServer()..pendingPolls = 2;
      final repository = teamRoleRepositoryOf(server);

      final role = await repository.createRole(
        1,
        const CreateTeamRoleRequest(name: '리뷰어'),
      );

      expect(server.calls, [
        'POST /team/teams/1/roles',
        'GET /team/teams/1/role-operations/op-1',
        'GET /team/teams/1/role-operations/op-1',
        'GET /team/teams/1/role-operations/op-1',
      ]);
      expect(server.bodies['POST /team/teams/1/roles'], {'name': '리뷰어'});
      expect(server.idempotencyKeys.single, hasLength(36));
      expect(role?.name, '리뷰어');
    });

    test('요청마다 새 멱등 키를 쓴다', () async {
      final server = FakeRoleServer();
      final repository = teamRoleRepositoryOf(server);

      await repository.assignRole(1, 3, 3);
      await repository.revokeRole(1, 3, 3);

      expect(server.calls, contains('PUT /team/teams/1/members/3/roles/3'));
      expect(server.calls, contains('DELETE /team/teams/1/members/3/roles/3'));
      expect(server.idempotencyKeys.toSet(), hasLength(2));
    });

    test('수정은 보낸 필드만 보내고 바뀐 역할을 돌려준다', () async {
      final server = FakeRoleServer();

      final role = await teamRoleRepositoryOf(server).updateRole(
        1,
        3,
        const UpdateTeamRoleRequest(permissions: {'manage_team': true}),
      );

      expect(server.bodies['PATCH /team/teams/1/roles/3'], {
        'permissions': {'manage_team': true},
      });
      expect(role?.permissions['manage_team'], isTrue);
      expect(role?.name, '디자이너');
    });

    test('작업이 실패하면 서버 사유를 담아 던진다', () async {
      final server = FakeRoleServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신의 최상위 역할보다 높거나 같은 역할은 관리할 수 없습니다.';

      await expectLater(
        teamRoleRepositoryOf(server).deleteRole(1, 3),
        throwsA(
          isA<TeamRoleOperationFailure>()
              .having(
                (e) => e.kind,
                'kind',
                TeamRoleOperationFailureKind.failed,
              )
              .having(
                (e) => e.detail,
                'detail',
                '자신의 최상위 역할보다 높거나 같은 역할은 관리할 수 없습니다.',
              ),
        ),
      );
      expect(server.roles.map((r) => r['id']), contains(3));
    });

    test('실패 사유가 비어 있으면 넘기지 않는다', () async {
      final server = FakeRoleServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '  ';

      await expectLater(
        teamRoleRepositoryOf(server).deleteRole(1, 3),
        throwsA(
          isA<TeamRoleOperationFailure>().having(
            (e) => e.detail,
            'detail',
            isNull,
          ),
        ),
      );
    });

    test('결과를 읽다 연결이 끊기면 거절이 아니라 결과를 모른다고 던진다', () async {
      final server = FakeRoleServer()
        ..failing.add('GET /team/teams/1/role-operations/op-1');

      await expectLater(
        teamRoleRepositoryOf(server).deleteRole(1, 3),
        throwsA(
          isA<TeamRoleOperationFailure>().having(
            (e) => e.kind,
            'kind',
            TeamRoleOperationFailureKind.timedOut,
          ),
        ),
      );
    });

    test('정해 둔 횟수만큼 읽어도 안 끝나면 시간 초과로 던진다', () async {
      final server = FakeRoleServer()..finalStatus = 'PENDING';

      await expectLater(
        teamRoleRepositoryOf(server, maxPolls: 3).deleteRole(1, 3),
        throwsA(
          isA<TeamRoleOperationFailure>().having(
            (e) => e.kind,
            'kind',
            TeamRoleOperationFailureKind.timedOut,
          ),
        ),
      );
      expect(
        server.calls.where((c) => c.contains('role-operations')),
        hasLength(3),
      );
    });
  });

  group('역할 목록 Bloc', () {
    test('상위 역할부터 늘어놓고 기본 역할은 맨 아래로 둔다', () async {
      final server = FakeRoleServer();
      server.roles.add(roleJson(id: 4, name: '리뷰어', priority: 10));
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      expect(_roles(bloc).roles.map((r) => r.name), [
        '소유자',
        '디자이너',
        '리뷰어',
        '@everyone',
      ]);
      expect(_roles(bloc).roles.first.isOwner, isTrue);
      expect(_roles(bloc).roles.last.isDefault, isTrue);
    });

    test('불러오지 못하면 실패를 보인다', () async {
      final server = FakeRoleServer()..failing.add('GET /team/teams/1/roles');
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      expect(bloc.state, isA<AsyncFailure<TeamRolesData>>());
    });

    test('다시 읽다 실패하면 목록을 두고 사유만 알린다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      server.failing.add('GET /team/teams/1/roles');
      bloc.add(const TeamRolesEvent.requested());
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRolesData> && s.data.errorMessage != null,
      );

      expect(_roles(bloc).roles, hasLength(3));
      expect(_roles(bloc).errorMessage, '(403) 서버가 거절했다');
    });

    test('역할을 만들면 목록에 넣는다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRolesEvent.created('  리뷰어 '));
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRolesData> && s.data.creating,
      );
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRolesData> && !s.data.creating,
      );

      expect(server.bodies['POST /team/teams/1/roles'], {'name': '리뷰어'});
      expect(_roles(bloc).roles.map((r) => r.name), [
        '소유자',
        '디자이너',
        '리뷰어',
        '@everyone',
      ]);
    });

    test('빈 이름은 보내지 않는다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRolesEvent.created('   '));
      await Future<void>.delayed(Duration.zero);

      expect(server.calls, isEmpty);
    });

    test('만들기가 실패하면 서버 사유를 알리고 목록은 그대로 둔다', () async {
      final server = FakeRoleServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '역할 관리 권한이 없습니다.';
      final bloc = await _loaded(
        _rolesBloc(server),
        const TeamRolesEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRolesEvent.created('리뷰어'));
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRolesData> && s.data.errorMessage != null,
      );

      expect(_roles(bloc).errorMessage, '역할 관리 권한이 없습니다.');
      expect(_roles(bloc).creating, isFalse);
      expect(_roles(bloc).roles, hasLength(3));
    });
  });

  group('역할 상세 Bloc', () {
    test('역할·권한 묶음·멤버를 함께 읽는다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      final data = _detail(bloc);
      expect(data.role.name, '디자이너');
      expect(data.role.isOwner, isFalse);
      expect(data.permissionGroups.map((g) => g.title), ['팀 관리', '멤버 관리']);
      expect(data.holders.map((m) => m.name), ['김철수']);
      expect(data.candidates.map((m) => m.name), ['나', '이영희']);
    });

    test('이름을 못 읽어도 멤버는 보인다', () async {
      final server = FakeRoleServer()..failing.add('GET /user/users/batch');
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      expect(_detail(bloc).holders.single.userId, 2);
      expect(_detail(bloc).holders.single.name, '');
    });

    test('그 사이 지워진 역할이면 실패를 보인다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _detailBloc(server, roleId: 99),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      expect(
        bloc.state,
        const AsyncFailure<TeamRoleDetailData>('역할을 찾을 수 없어요.'),
      );
    });

    test('권한을 켜면 먼저 보이고 바꾼 키만 보낸다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(
        const TeamRoleDetailEvent.permissionChanged(
          'manage_team',
          allowed: true,
        ),
      );
      final saving = await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRoleDetailData> && s.data.saving,
      );
      expect(
        (saving as AsyncSuccess<TeamRoleDetailData>).data.role.allows(
          'manage_team',
        ),
        isTrue,
      );
      await _settled(bloc);

      expect(server.bodies['PATCH /team/teams/1/roles/3'], {
        'permissions': {'manage_team': true},
      });
      expect(_detail(bloc).role.allows('manage_team'), isTrue);
    });

    test('권한 변경이 실패하면 되돌리고 서버 사유를 알린다', () async {
      final server = FakeRoleServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신이 보유하지 않은 권한은 부여할 수 없습니다.';
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(
        const TeamRoleDetailEvent.permissionChanged(
          'manage_team',
          allowed: true,
        ),
      );
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamRoleDetailData> &&
            s.data.errorMessage != null,
      );

      expect(_detail(bloc).role.allows('manage_team'), isFalse);
      expect(_detail(bloc).saving, isFalse);
      expect(_detail(bloc).errorMessage, '자신이 보유하지 않은 권한은 부여할 수 없습니다.');
    });

    test('요청 단계에서 거절되면 상태 코드와 사유를 알린다', () async {
      final server = FakeRoleServer()
        ..failing.add('PATCH /team/teams/1/roles/3');
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRoleDetailEvent.renamed('새 이름'));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamRoleDetailData> &&
            s.data.errorMessage != null,
      );

      expect(_detail(bloc).role.name, '디자이너');
      expect(_detail(bloc).errorMessage, '(403) 서버가 거절했다');
    });

    test('끝나지 않으면 되돌리지 않고 아직 처리 중이라고 알린다', () async {
      final server = FakeRoleServer()..finalStatus = 'PENDING';
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRoleDetailEvent.colorChanged('#ED4245'));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamRoleDetailData> &&
            s.data.errorMessage != null,
      );

      // 서버가 나중에 반영할 수 있어 보인 값을 둔다.
      expect(_detail(bloc).role.colorHex, '#ED4245');
      expect(_detail(bloc).saving, isFalse);
      expect(_detail(bloc).errorMessage, '아직 처리 중이에요. 잠시 후 다시 확인해 주세요.');
    });

    test('이름은 앞뒤 공백을 떼고, 비거나 그대로면 보내지 않는다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const TeamRoleDetailEvent.renamed('  '))
        ..add(const TeamRoleDetailEvent.renamed('디자이너'));
      await Future<void>.delayed(Duration.zero);
      expect(server.calls, isEmpty);

      bloc.add(const TeamRoleDetailEvent.renamed(' 리드 디자이너 '));
      await _settled(bloc);

      expect(server.bodies['PATCH /team/teams/1/roles/3'], {'name': '리드 디자이너'});
      expect(_detail(bloc).role.name, '리드 디자이너');
    });

    test('멤버에게 역할을 주고 뺀다', () async {
      final server = FakeRoleServer();
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRoleDetailEvent.memberAdded(3));
      await _settled(bloc);
      expect(_detail(bloc).holders.map((m) => m.userId), [2, 3]);
      expect(server.members[3], contains(3));

      bloc.add(const TeamRoleDetailEvent.memberRemoved(2));
      await _settled(bloc);
      expect(_detail(bloc).holders.map((m) => m.userId), [3]);
      expect(server.calls, [
        'PUT /team/teams/1/members/3/roles/3',
        'GET /team/teams/1/role-operations/op-1',
        'GET /team/teams/1/role-operations/op-1',
        'DELETE /team/teams/1/members/2/roles/3',
        'GET /team/teams/1/role-operations/op-2',
        'GET /team/teams/1/role-operations/op-2',
      ]);
    });

    test('역할 주기가 실패하면 멤버를 되돌린다', () async {
      final server = FakeRoleServer()
        ..failing.add('PUT /team/teams/1/members/3/roles/3');
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRoleDetailEvent.memberAdded(3));
      await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<TeamRoleDetailData> &&
            s.data.errorMessage != null,
      );

      expect(_detail(bloc).holders.map((m) => m.userId), [2]);
    });

    test('처리 중에는 다른 변경을 받지 않는다', () async {
      final gate = Completer<void>();
      final server = FakeRoleServer()..operationGate = gate.future;
      final bloc = await _loaded(
        _detailBloc(server),
        const TeamRoleDetailEvent.requested(),
        server,
      );
      addTearDown(bloc.close);

      bloc.add(const TeamRoleDetailEvent.renamed('하나'));
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<TeamRoleDetailData> && s.data.saving,
      );
      bloc.add(const TeamRoleDetailEvent.renamed('둘'));
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      await _settled(bloc);

      expect(server.calls.where((c) => c.startsWith('PATCH')), [
        'PATCH /team/teams/1/roles/3',
      ]);
      expect(_detail(bloc).role.name, '하나');
    });
  });

  group('화면', () {
    Future<void> pump(WidgetTester tester, FakeRoleServer server) async {
      final router = GoRouter(
        initialLocation: '/teams/1/roles',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: Text('홈')),
          ),
          GoRoute(
            path: '/teams/1/roles',
            builder: (context, state) => const TeamRolesView(teamId: 1),
          ),
          GoRoute(
            path: '/teams/1/roles/:roleId',
            builder: (context, state) => TeamRoleDetailView(
              teamId: 1,
              roleId: int.parse(state.pathParameters['roleId']!),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<TeamRoleRepository>.value(
              value: teamRoleRepositoryOf(server),
            ),
            RepositoryProvider<TeamRepository>.value(
              value: teamRepositoryOfRoleServer(server),
            ),
            RepositoryProvider<ProfileRepository>.value(
              value: profileRepositoryOfRoleServer(server),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.dark(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('역할을 눌러 권한을 켜고, 돌아오면 목록을 다시 읽는다', (tester) async {
      final server = FakeRoleServer();
      await pump(tester, server);

      expect(find.text('역할 3개'), findsOneWidget);
      expect(find.text('모든 멤버'), findsOneWidget);
      expect(find.text('소유자'), findsWidgets);

      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();

      // 소유권 이양은 소유자 역할에서만 보인다.
      expect(find.text('소유권 이양'), findsNothing);
      expect(find.text('김철수'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('팀 관리').last);
      await tester.pumpAndSettle();
      expect(server.bodies['PATCH /team/teams/1/roles/3'], {
        'permissions': {'manage_team': true},
      });

      server.calls.clear();
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();
      expect(server.calls, contains('GET /team/teams/1/roles'));
      expect(find.text('역할 3개'), findsOneWidget);
    });

    testWidgets('기본 역할은 이름·멤버·삭제 없이 권한만 바꾼다', (tester) async {
      await pump(tester, FakeRoleServer());

      await tester.tap(find.text('@everyone'));
      await tester.pumpAndSettle();

      expect(find.text('기본 역할의 권한은 팀의 모든 멤버에게 적용돼요.'), findsOneWidget);
      expect(find.text('역할 삭제'), findsNothing);
      expect(find.text('멤버 추가'), findsNothing);
      expect(find.text('관리자'), findsOneWidget);
    });

    testWidgets('소유자 역할은 읽기 전용이다', (tester) async {
      final server = FakeRoleServer();
      await pump(tester, server);

      await tester.tap(find.text('소유자').first);
      await tester.pumpAndSettle();

      expect(
        find.text('소유자 역할은 바꿀 수 없어요. 소유권을 넘기면 새 소유자에게 옮겨 가요.'),
        findsOneWidget,
      );
      expect(find.text('소유권 이양'), findsOneWidget);
      expect(find.text('역할 삭제'), findsNothing);
      expect(find.text('멤버 추가'), findsNothing);

      await tester.tap(find.bySemanticsLabel('팀 관리').last);
      await tester.pumpAndSettle();
      expect(server.calls.where((c) => c.startsWith('PATCH')), isEmpty);
    });

    testWidgets('멤버 추가 시트에서 고른 멤버에게 역할을 준다', (tester) async {
      final server = FakeRoleServer();
      await pump(tester, server);
      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('멤버 추가'), 200);
      await tester.tap(find.text('멤버 추가'));
      await tester.pumpAndSettle();
      expect(find.text('역할을 줄 멤버'), findsOneWidget);
      await tester.tap(find.text('이영희'));
      await tester.pumpAndSettle();

      expect(server.calls, contains('PUT /team/teams/1/members/3/roles/3'));
      expect(find.text('멤버 2명'), findsOneWidget);
    });

    testWidgets('이름이 같거나 비면 멤버와 추가 시트에 id 를 붙여 가린다', (tester) async {
      final server = FakeRoleServer();
      server.members[4] = {1};
      server.names
        ..[3] = '김철수'
        ..[4] = '';
      await pump(tester, server);
      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('멤버 추가'), 200);
      expect(find.text('김철수 (ID 2)'), findsOneWidget);
      await tester.tap(find.text('멤버 추가'));
      await tester.pumpAndSettle();

      expect(find.text('김철수 (ID 3)'), findsOneWidget);
      expect(find.text('알 수 없음 (ID 4)'), findsOneWidget);
      expect(find.text('나'), findsOneWidget);
    });

    testWidgets('역할을 만들면 이름을 받아 목록에 넣는다', (tester) async {
      final server = FakeRoleServer();
      await pump(tester, server);

      await tester.tap(find.text('역할 만들기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '리뷰어');
      // 빈 이름이면 저장 버튼이 잠겨 있어, 입력이 반영되게 한 번 그린다.
      await tester.pump();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();

      expect(server.bodies['POST /team/teams/1/roles'], {'name': '리뷰어'});
      expect(find.text('리뷰어'), findsOneWidget);
      expect(find.text('역할 4개'), findsOneWidget);
    });

    testWidgets('역할 삭제가 처리 중에 거절되면 다이얼로그에 서버 사유를 보인다', (tester) async {
      final server = FakeRoleServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신의 최상위 역할보다 높거나 같은 역할은 관리할 수 없습니다.';
      await pump(tester, server);
      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('역할 삭제'), 200);
      await tester.tap(find.text('역할 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(
        find.text('역할을 삭제하지 못했어요.\n자신의 최상위 역할보다 높거나 같은 역할은 관리할 수 없습니다.'),
        findsOneWidget,
      );
      expect(server.roles.map((r) => r['id']), contains(3));
    });

    testWidgets('역할을 지우면 상세가 닫히고 목록에서 빠진다', (tester) async {
      final server = FakeRoleServer();
      await pump(tester, server);
      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('역할 삭제'), 200);
      await tester.tap(find.text('역할 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(server.calls, contains('DELETE /team/teams/1/roles/3'));
      expect(find.text('역할 2개'), findsOneWidget);
      expect(find.text('디자이너'), findsNothing);
    });
  });
}
