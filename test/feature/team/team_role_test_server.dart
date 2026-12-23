import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_role_repository.dart';
import 'package:dio/dio.dart';

/// 팀 역할 테스트용 가짜 게이트웨이.
///
/// 게이트웨이처럼 서비스 prefix(`/team`, `/preference`, `/user`)로 요청을 가른다. 역할
/// 변경은 서버처럼 작업(202)으로 받고, 작업 결과를 [pendingPolls] 번 `PENDING` 으로 준 뒤
/// [finalStatus] 로 끝낸다. 성공으로 끝날 때 변경을 [roles]·[members] 에 반영한다.
class FakeRoleServer implements HttpClientAdapter {
  /// 팀 1 의 역할. 기본 역할(1), 소유자 역할(2), 일반 역할(3).
  final roles = <Map<String, dynamic>>[
    roleJson(id: 1, name: '@everyone', isDefault: true),
    roleJson(
      id: 2,
      name: '소유자',
      priority: 2147483647,
      permissions: {'transfer_team_ownership': true, 'administrator': true},
    ),
    roleJson(id: 3, name: '디자이너', priority: 10, colorHex: '#5865F2'),
  ];

  /// 팀 1 의 멤버와 가진 역할 id.
  final members = <int, Set<int>>{
    1: {1, 2},
    2: {1, 3},
    3: {1},
  };

  final names = <int, String>{1: '나', 2: '김철수', 3: '이영희'};

  final calls = <String>[];

  /// 요청 본문(JSON 디코드한 값).
  final bodies = <String, Object?>{};

  /// 역할 작업 요청마다 보낸 `Idempotency-Key`.
  final idempotencyKeys = <String?>[];

  /// 이 요청들에는 [statusCode] 실패를 돌려준다.
  final failing = <String>{};
  int statusCode = 403;

  /// 작업이 끝나기 전에 `PENDING` 으로 답할 횟수.
  int pendingPolls = 1;

  /// 작업이 끝난 상태. `FAILED` 면 아무것도 바꾸지 않는다. `PENDING` 이면 끝나지 않는다.
  String finalStatus = 'SUCCEEDED';
  String? errorMessage;

  /// 걸어 두면 작업 결과 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? operationGate;

  final _operations = <String, _Operation>{};
  var _nextRoleId = 10;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? const <int>[]
        : (await requestStream.toList()).expand((chunk) => chunk).toList();
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    if (bytes.isNotEmpty) bodies[call] = jsonDecode(utf8.decode(bytes));
    if (failing.contains(call)) {
      return _json({'message': '서버가 거절했다'}, statusCode);
    }

    // api, team 을 떼고 teams/1/... 만 본다.
    final segments = options.uri.pathSegments.skip(2).toList();
    if (call == 'GET /team/teams/1/roles') return _ok(roles);
    if (call == 'GET /team/teams/1/members') {
      return _ok([
        for (final MapEntry(key: userId, value: roleIds) in members.entries)
          {
            'id': userId,
            'userId': userId,
            'roles': [
              for (final role in roles)
                if (roleIds.contains(role['id'])) role,
            ],
          },
      ]);
    }
    if (call == 'GET /preference/preferences/role-permissions') {
      return _ok(permissionGroups);
    }
    if (call == 'GET /user/users/batch') {
      return _ok({
        'users': [
          for (final MapEntry(:key, :value) in names.entries)
            {'id': key, 'name': value},
        ],
      });
    }
    if (segments.length == 4 && segments[2] == 'role-operations') {
      await operationGate;
      return _ok(_poll(segments[3]));
    }
    if (_mutationOf(options.method, segments) case final apply?) {
      idempotencyKeys.add(options.headers['Idempotency-Key'] as String?);
      final id = 'op-${_operations.length + 1}';
      _operations[id] = _Operation(apply, bodies[call]);
      return _json({
        'status': '202 ACCEPTED',
        'code': 202,
        'message': 'Accepted',
        'data': {'operationId': id, 'status': 'PENDING'},
      }, 202);
    }
    return _json({'message': '없는 경로: $call ${options.uri.query}'}, 404);
  }

  /// 역할 작업 요청이면 성공했을 때 상태를 바꾸고 바뀐 역할(없으면 null)을 돌려줄 함수.
  Map<String, dynamic>? Function(Object? body)? _mutationOf(
    String method,
    List<String> segments,
  ) {
    // segments: teams, 1, roles(, roleId) / teams, 1, members, userId, roles, roleId
    if (segments.length == 3 && segments[2] == 'roles' && method == 'POST') {
      return (body) {
        final role = roleJson(
          id: _nextRoleId++,
          name: (body! as Map<String, dynamic>)['name'] as String,
        );
        roles.add(role);
        return role;
      };
    }
    if (segments.length == 4 && segments[2] == 'roles') {
      final roleId = int.parse(segments[3]);
      return switch (method) {
        'PATCH' => (body) {
          final role = roles.firstWhere((r) => r['id'] == roleId);
          final changes = body! as Map<String, dynamic>;
          for (final MapEntry(:key, :value) in changes.entries) {
            if (key == 'permissions') {
              role['permissions'] = {
                ...role['permissions'] as Map<String, dynamic>,
                ...value as Map<String, dynamic>,
              };
            } else {
              role[key] = value;
            }
          }
          return role;
        },
        'DELETE' => (_) {
          roles.removeWhere((r) => r['id'] == roleId);
          for (final roleIds in members.values) {
            roleIds.remove(roleId);
          }
          return null;
        },
        _ => null,
      };
    }
    if (segments.length == 6 && segments[2] == 'members') {
      final userId = int.parse(segments[3]);
      final roleId = int.parse(segments[5]);
      return switch (method) {
        'PUT' => (_) {
          members[userId]!.add(roleId);
          return null;
        },
        'DELETE' => (_) {
          members[userId]!.remove(roleId);
          return null;
        },
        _ => null,
      };
    }
    return null;
  }

  Map<String, dynamic> _poll(String id) {
    final operation = _operations[id]!;
    if (operation.polls++ < pendingPolls || finalStatus == 'PENDING') {
      return {'operationId': id, 'status': 'PROCESSING'};
    }
    if (finalStatus == 'FAILED') {
      return {
        'operationId': id,
        'status': 'FAILED',
        'errorCode': 'FORBIDDEN',
        'errorMessage': errorMessage,
      };
    }
    operation.result ??= operation.apply(operation.body);
    return {'operationId': id, 'status': 'SUCCEEDED', 'role': operation.result};
  }

  static ResponseBody _ok(Object? data) =>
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

class _Operation {
  _Operation(this.apply, this.body);

  final Map<String, dynamic>? Function(Object? body) apply;
  final Object? body;
  Map<String, dynamic>? result;
  int polls = 0;
}

/// 역할 응답 하나. [permissions] 에 없는 키는 꺼져 있다.
Map<String, dynamic> roleJson({
  required int id,
  String name = '역할',
  String colorHex = '#99AAB5',
  int priority = 0,
  bool isDefault = false,
  Map<String, bool> permissions = const {},
}) => {
  'id': id,
  'teamId': 1,
  'name': name,
  'colorHex': colorHex,
  'priority': priority,
  'mentionable': false,
  'permissions': {
    'administrator': false,
    'transfer_team_ownership': false,
    'manage_team': false,
    'manage_roles': false,
    ...permissions,
  },
  'createdAt': null,
  'updatedAt': null,
  'isDefault': isDefault,
};

/// preference 서비스의 역할 권한 카탈로그 일부.
const permissionGroups = [
  {
    'key': 'TEAM',
    'title': '팀 관리',
    'permissions': [
      {
        'key': 'administrator',
        'title': '관리자',
        'description': '소유권 이양을 제외한 팀 작업을 허용합니다.',
        'channelTypes': <String>[],
      },
      {
        'key': 'transfer_team_ownership',
        'title': '소유권 이양',
        'description': '소유자 정책에만 부여됩니다.',
        'channelTypes': <String>[],
      },
      {
        'key': 'manage_team',
        'title': '팀 관리',
        'description': '팀 이름, 설명, 아이콘을 변경할 수 있습니다.',
        'channelTypes': <String>[],
      },
    ],
  },
  {
    'key': 'MEMBER',
    'title': '멤버 관리',
    'permissions': [
      {
        'key': 'manage_invites',
        'title': '멤버 초대',
        'description': '초대 코드를 만들 수 있습니다.',
        'channelTypes': <String>[],
      },
    ],
  },
];

Dio _dioOf(FakeRoleServer server, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = server;

/// [server] 로 요청을 보내는 역할 저장소. 작업 결과를 기다리지 않고 바로 다시 읽는다.
TeamRoleRepository teamRoleRepositoryOf(
  FakeRoleServer server, {
  int maxPolls = 5,
}) => TeamRoleRepository.withDio(
  _dioOf(server, 'team'),
  _dioOf(server, 'preference'),
  pollInterval: Duration.zero,
  maxPolls: maxPolls,
);

TeamRepository teamRepositoryOfRoleServer(FakeRoleServer server) =>
    TeamRepository.withDio(_dioOf(server, 'team'));

ProfileRepository profileRepositoryOfRoleServer(FakeRoleServer server) =>
    ProfileRepository.withDio(_dioOf(server, 'user'));
