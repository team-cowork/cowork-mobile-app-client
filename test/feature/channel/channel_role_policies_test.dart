import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_role_policy_repository.dart';
import 'package:cowork_app/feature/channel/domain/enums/permission_override.dart';
import 'package:cowork_app/feature/channel/presentation/blocs/channel_role_policies/channel_role_policies_bloc.dart';
import 'package:cowork_app/feature/channel/presentation/views/channel_role_policies_view.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'channel_role_policy_test_server.dart';

const _policyPath = '/channel/channels/10/role-policies/3';

ChannelRolePoliciesBloc _bloc(FakePolicyServer server) =>
    ChannelRolePoliciesBloc(
      channelId: 10,
      channelRepository: channelRepositoryOf(server),
      policyRepository: policyRepositoryOf(server),
    );

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 기록은 비운다.
Future<ChannelRolePoliciesBloc> _loaded(FakePolicyServer server) async {
  final bloc = _bloc(server)..add(const ChannelRolePoliciesEvent.requested());
  await bloc.stream.firstWhere(
    (s) => s is AsyncSuccess<ChannelRolePoliciesData>,
  );
  server.calls.clear();
  return bloc;
}

ChannelRolePoliciesData _data(ChannelRolePoliciesBloc bloc) =>
    (bloc.state as AsyncSuccess<ChannelRolePoliciesData>).data;

/// [bloc] 이 [roleId] 역할 저장을 끝낼 때까지 기다린다.
Future<void> _saved(ChannelRolePoliciesBloc bloc, int roleId) =>
    bloc.stream.firstWhere(
      (s) =>
          s is AsyncSuccess<ChannelRolePoliciesData> &&
          !s.data.savingRoleIds.contains(roleId),
    );

void main() {
  group('저장소', () {
    test('역할마다 이 채널에서 덮어쓴 권한을 붙인다. 정책이 없으면 비어 있다', () async {
      final server = FakePolicyServer();

      final roles = await policyRepositoryOf(server).fetchRolePolicies(1, 10);

      expect(roles.map((r) => r.roleName), ['@everyone', '디자이너']);
      expect(roles[0].overrides, isEmpty);
      expect(roles[0].basePermissions['message_send'], isTrue);
      expect(roles[1].overrides, {'message_pin': false});
      expect(roles[1].overrideOf('message_pin'), PermissionOverride.deny);
      expect(roles[1].overrideOf('message_send'), PermissionOverride.inherit);
    });

    test('권한 목록은 채널 종류로 걸러 읽는다', () async {
      final server = FakePolicyServer();

      final groups = await policyRepositoryOf(
        server,
      ).fetchPermissionGroups('TEXT');

      expect(
        server.calls,
        contains(
          'GET /preference/preferences/role-permissions?channelType=TEXT',
        ),
      );
      expect(groups.single.title, '메시지');
      expect(groups.single.permissions.map((p) => p.key), [
        'message_send',
        'message_pin',
      ]);
    });

    test('채널 종류를 모르면 거르지 않고 읽는다', () async {
      final server = FakePolicyServer();

      await policyRepositoryOf(server).fetchPermissionGroups(null);

      expect(server.calls, ['GET /preference/preferences/role-permissions']);
    });

    test('정책을 바꾸면 PUT 으로 보내고, 작업이 끝날 때까지 다시 읽는다', () async {
      final server = FakePolicyServer()..pendingPolls = 2;

      final saved = await policyRepositoryOf(
        server,
      ).savePolicy(10, 3, {'message_pin': true});

      expect(saved, {'message_pin': true});
      expect(server.bodies['PUT $_policyPath'], {
        'permissions': {'message_pin': true},
      });
      expect(server.idempotencyKeys.single, isNotEmpty);
      expect(
        server.calls.where((c) => c.contains('/operations/')),
        hasLength(3),
      );
      expect(server.policies[3], {'message_pin': true});
    });

    test('요청마다 새 Idempotency-Key 를 보낸다', () async {
      final server = FakePolicyServer();
      final repository = policyRepositoryOf(server);

      await repository.savePolicy(10, 3, {'message_pin': true});
      await repository.savePolicy(10, 3, {'message_pin': false});

      expect(server.idempotencyKeys.toSet(), hasLength(2));
    });

    test('정책이 비면 지운다. 서버는 빈 정책을 받지 않는다', () async {
      final server = FakePolicyServer();

      final saved = await policyRepositoryOf(server).savePolicy(10, 3, {});

      expect(saved, isEmpty);
      expect(server.calls.first, 'DELETE $_policyPath');
      expect(server.policies.containsKey(3), isFalse);
    });

    test('서버가 작업을 거절하면 그 사유로 실패한다', () async {
      final server = FakePolicyServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신보다 낮은 역할의 채널 권한만 변경할 수 있습니다.';

      await expectLater(
        policyRepositoryOf(server).savePolicy(10, 3, {'message_pin': true}),
        throwsA(
          isA<ChannelRolePolicyFailure>()
              .having(
                (f) => f.kind,
                'kind',
                ChannelRolePolicyFailureKind.failed,
              )
              .having(
                (f) => f.detail,
                'detail',
                '자신보다 낮은 역할의 채널 권한만 변경할 수 있습니다.',
              ),
        ),
      );
      expect(server.policies[3], {'message_pin': false});
    });

    test('끝까지 안 끝나면 결과를 모른다고 실패한다', () async {
      final server = FakePolicyServer()..finalStatus = 'PENDING';

      await expectLater(
        policyRepositoryOf(
          server,
          maxPolls: 2,
        ).savePolicy(10, 3, {'message_pin': true}),
        throwsA(
          isA<ChannelRolePolicyFailure>().having(
            (f) => f.kind,
            'kind',
            ChannelRolePolicyFailureKind.timedOut,
          ),
        ),
      );
    });

    test('결과를 읽다 연결이 끊기면 결과를 모른다고 실패한다', () async {
      final server = FakePolicyServer()
        ..disconnected.add('GET $_policyPath/operations/op-1');

      await expectLater(
        policyRepositoryOf(server).savePolicy(10, 3, {'message_pin': true}),
        throwsA(
          isA<ChannelRolePolicyFailure>().having(
            (f) => f.kind,
            'kind',
            ChannelRolePolicyFailureKind.timedOut,
          ),
        ),
      );
    });

    test('결과를 읽다 서버가 거절하면 DioException 그대로 던진다', () async {
      final server = FakePolicyServer()
        ..failing.add('GET $_policyPath/operations/op-1')
        ..statusCode = 404;

      await expectLater(
        policyRepositoryOf(server).savePolicy(10, 3, {'message_pin': true}),
        throwsA(isA<DioException>()),
      );
    });

    test('요청 자체가 거절되면 DioException 그대로 던진다', () async {
      final server = FakePolicyServer()..failing.add('PUT $_policyPath');

      await expectLater(
        policyRepositoryOf(server).savePolicy(10, 3, {'message_pin': true}),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('Bloc', () {
    test('채널 종류에 맞는 권한 목록과 역할별 정책을 불러온다', () async {
      final server = FakePolicyServer();
      final bloc = _bloc(server)
        ..add(const ChannelRolePoliciesEvent.requested());
      addTearDown(bloc.close);

      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<ChannelRolePoliciesData>,
      );

      final data = _data(bloc);
      expect(data.roles.map((r) => r.roleId), [1, 3]);
      expect(data.groups.single.permissions, hasLength(2));
      expect(
        server.calls,
        contains(
          'GET /preference/preferences/role-permissions?channelType=TEXT',
        ),
      );
    });

    test('DM 채널이면 실패 상태가 된다', () async {
      final server = FakePolicyServer()..channel.remove('teamId');
      final bloc = _bloc(server)
        ..add(const ChannelRolePoliciesEvent.requested());
      addTearDown(bloc.close);

      final state = await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<ChannelRolePoliciesData>,
      );

      expect(
        (state as AsyncFailure<ChannelRolePoliciesData>).message,
        '팀 채널에서만 권한을 정할 수 있어요.',
      );
      expect(server.calls, ['GET /channel/channels/10']);
    });

    test('정책을 못 읽으면(권한 없음) 서버 사유로 실패한다', () async {
      final server = FakePolicyServer()
        ..failing.add('GET /channel/channels/10/role-policies');
      final bloc = _bloc(server)
        ..add(const ChannelRolePoliciesEvent.requested());
      addTearDown(bloc.close);

      final state = await bloc.stream.firstWhere(
        (s) => s is AsyncFailure<ChannelRolePoliciesData>,
      );

      expect(
        (state as AsyncFailure<ChannelRolePoliciesData>).message,
        '(403) 서버가 거절했다',
      );
    });

    test('허용으로 바꾸면 바로 보이고, 기존 정책에 더해 통째로 보낸다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_send',
          value: PermissionOverride.allow,
        ),
      );
      final saving = await bloc.stream.first;
      expect(
        (saving as AsyncSuccess<ChannelRolePoliciesData>).data.savingRoleIds,
        {3},
      );
      expect(
        saving.data.roleOf(3)!.overrideOf('message_send'),
        PermissionOverride.allow,
      );
      await _saved(bloc, 3);

      expect(server.bodies['PUT $_policyPath'], {
        'permissions': {'message_pin': false, 'message_send': true},
      });
      expect(_data(bloc).roleOf(3)!.overrides, {
        'message_pin': false,
        'message_send': true,
      });
      expect(_data(bloc).errorMessage, isNull);
    });

    test('그사이 다른 관리자가 바꾼 권한은 지우지 않고 고른 권한만 바꾼다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.policies[3] = {'message_pin': true};

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_send',
          value: PermissionOverride.deny,
        ),
      );
      await _saved(bloc, 3);

      expect(server.policies[3], {'message_pin': true, 'message_send': false});
      expect(_data(bloc).roleOf(3)!.overrides, server.policies[3]);
    });

    test('최신 정책을 읽지 못하면 보내지 않고 되돌린다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.failing.add('GET /channel/channels/10/role-policies');

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_send',
          value: PermissionOverride.allow,
        ),
      );
      await _saved(bloc, 3);

      expect(server.calls.where((c) => c.startsWith('PUT')), isEmpty);
      expect(_data(bloc).roleOf(3)!.overrides, {'message_pin': false});
      expect(_data(bloc).errorMessage, isNotNull);
    });

    test('마지막 덮어쓴 권한을 기본으로 돌리면 정책을 지운다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_pin',
          value: PermissionOverride.inherit,
        ),
      );
      await _saved(bloc, 3);

      expect(server.calls, contains('DELETE $_policyPath'));
      expect(_data(bloc).roleOf(3)!.overrides, isEmpty);
    });

    test('같은 값을 고르면 아무것도 보내지 않는다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_pin',
          value: PermissionOverride.deny,
        ),
      );
      await pumpEventQueue();

      expect(server.calls, isEmpty);
    });

    test('서버가 거절하면 서버 정책으로 되돌리고 사유를 알린다', () async {
      final server = FakePolicyServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신에게 없는 채널 권한을 부여할 수 없습니다.';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 1,
          key: 'message_pin',
          value: PermissionOverride.allow,
        ),
      );
      final failed = await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ChannelRolePoliciesData> &&
            s.data.errorMessage != null,
      );

      final data = (failed as AsyncSuccess<ChannelRolePoliciesData>).data;
      expect(data.errorMessage, '자신에게 없는 채널 권한을 부여할 수 없습니다.');
      expect(data.roleOf(1)!.overrides, isEmpty);
      expect(data.savingRoleIds, isEmpty);
      expect(server.calls.last, 'GET /channel/channels/10/role-policies');
    });

    test('끝나지 않으면 보낸 값을 두고 다시 확인하라고 알린다', () async {
      final server = FakePolicyServer()..finalStatus = 'PENDING';
      final bloc = ChannelRolePoliciesBloc(
        channelId: 10,
        channelRepository: channelRepositoryOf(server),
        policyRepository: policyRepositoryOf(server, maxPolls: 1),
      )..add(const ChannelRolePoliciesEvent.requested());
      addTearDown(bloc.close);
      await bloc.stream.firstWhere(
        (s) => s is AsyncSuccess<ChannelRolePoliciesData>,
      );

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_send',
          value: PermissionOverride.deny,
        ),
      );
      final failed = await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ChannelRolePoliciesData> &&
            s.data.errorMessage != null,
      );

      final data = (failed as AsyncSuccess<ChannelRolePoliciesData>).data;
      expect(data.errorMessage, '권한 변경이 아직 끝나지 않았어요. 잠시 후 다시 확인해 주세요.');
      // 늦게 반영될 수 있어 보낸 값을 그대로 둔다.
      expect(
        data.roleOf(3)!.overrideOf('message_send'),
        PermissionOverride.deny,
      );
      expect(data.savingRoleIds, isEmpty);
    });

    test('다시 읽기도 실패하면 보내기 전 값으로 돌린다', () async {
      final server = FakePolicyServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.failing.addAll({
        'PUT $_policyPath',
        'GET /channel/channels/10/role-policies',
      });

      bloc.add(
        const ChannelRolePoliciesEvent.overrideChanged(
          roleId: 3,
          key: 'message_pin',
          value: PermissionOverride.allow,
        ),
      );
      final failed = await bloc.stream.firstWhere(
        (s) =>
            s is AsyncSuccess<ChannelRolePoliciesData> &&
            s.data.errorMessage != null,
      );

      final data = (failed as AsyncSuccess<ChannelRolePoliciesData>).data;
      expect(data.errorMessage, '(403) 서버가 거절했다');
      expect(data.roleOf(3)!.overrides, {'message_pin': false});
    });

    test('저장하는 동안 같은 역할의 변경은 받지 않는다', () async {
      final server = FakePolicyServer();
      final gate = Completer<void>();
      server.operationGate = gate.future;
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      bloc
        ..add(
          const ChannelRolePoliciesEvent.overrideChanged(
            roleId: 3,
            key: 'message_send',
            value: PermissionOverride.allow,
          ),
        )
        ..add(
          const ChannelRolePoliciesEvent.overrideChanged(
            roleId: 3,
            key: 'message_pin',
            value: PermissionOverride.allow,
          ),
        );
      await pumpEventQueue();
      gate.complete();
      await _saved(bloc, 3);

      expect(server.calls.where((c) => c.startsWith('PUT')), hasLength(1));
      expect(_data(bloc).roleOf(3)!.overrides, {
        'message_pin': false,
        'message_send': true,
      });
    });
  });

  group('화면', () {
    Future<void> pumpView(WidgetTester tester, FakePolicyServer server) async {
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<ChannelRepository>.value(
              value: channelRepositoryOf(server),
            ),
            RepositoryProvider<ChannelRolePolicyRepository>.value(
              value: policyRepositoryOf(server),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const ChannelRolePoliciesView(channelId: 10),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('역할 목록과 역할마다 바꾼 권한 수를 보여 준다', (tester) async {
      await pumpView(tester, FakePolicyServer());

      expect(find.text('@everyone'), findsOneWidget);
      expect(find.text('디자이너'), findsOneWidget);
      expect(find.text('기본'), findsOneWidget);
      expect(find.text('1개 변경'), findsOneWidget);
    });

    testWidgets('역할을 눌러 권한을 허용하면 서버에 보내고 목록에도 반영된다', (tester) async {
      final server = FakePolicyServer();
      await pumpView(tester, server);

      await tester.tap(find.text('@everyone'));
      await tester.pumpAndSettle();

      expect(find.text('메시지 보내기'), findsOneWidget);
      expect(find.text('채널에 메시지를 보낼 수 있습니다.'), findsOneWidget);
      // 역할 기본값: 메시지 보내기는 허용, 고정은 거부.
      expect(find.text('기본(허용)'), findsOneWidget);
      expect(find.text('기본(거부)'), findsOneWidget);

      await tester.tap(find.text('허용').last);
      await tester.pumpAndSettle();

      expect(server.bodies['PUT /channel/channels/10/role-policies/1'], {
        'permissions': {'message_pin': true},
      });

      Navigator.of(tester.element(find.text('메시지 보내기'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('1개 변경'), findsNWidgets(2));
    });

    testWidgets('관리자 역할은 거부로 덮어써도 모두 허용으로 보이고 바꿀 수 없다', (tester) async {
      final server = FakePolicyServer();
      server.policies[5] = {'message_send': false};
      server.roles = [
        {
          'id': 5,
          'name': '관리자',
          'permissions': {'administrator': true, 'message_send': false},
        },
      ];
      await pumpView(tester, server);

      await tester.tap(find.text('관리자'));
      await tester.pumpAndSettle();

      expect(find.text('기본(허용)'), findsNWidgets(2));
      expect(find.text('기본(거부)'), findsNothing);
      expect(
        find.text('관리자 역할은 채널 권한 제한을 받지 않아 모든 권한이 늘 허용돼요.'),
        findsOneWidget,
      );
      expect(find.text('모두 허용', skipOffstage: false), findsOneWidget);

      await tester.tap(find.text('거부').first, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(server.calls.where((c) => c.startsWith('PUT')), isEmpty);
    });

    testWidgets('바꾸기가 실패하면 사유를 알린다', (tester) async {
      final server = FakePolicyServer()
        ..finalStatus = 'FAILED'
        ..errorMessage = '자신보다 낮은 역할의 채널 권한만 변경할 수 있습니다.';
      await pumpView(tester, server);

      await tester.tap(find.text('디자이너'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('거부').first);
      await tester.pumpAndSettle();

      expect(find.text('자신보다 낮은 역할의 채널 권한만 변경할 수 있습니다.'), findsOneWidget);
    });

    testWidgets('불러오지 못하면 에러 화면에서 다시 시도할 수 있다', (tester) async {
      final server = FakePolicyServer()
        ..failing.add('GET /channel/channels/10/role-policies');
      await pumpView(tester, server);

      expect(find.text('채널 권한을 불러오지 못했어요'), findsOneWidget);

      server.failing.clear();
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('디자이너'), findsOneWidget);
    });
  });
}
