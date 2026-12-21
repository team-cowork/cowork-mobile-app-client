import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_role_policy_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_repository.dart';
import 'package:dio/dio.dart';

/// 채널 역할 정책 테스트용 가짜 게이트웨이.
///
/// 게이트웨이처럼 서비스 prefix(`/channel`, `/team`, `/preference`)로 요청을 가른다.
/// 정책 설정·삭제는 서버처럼 작업(202)으로 받고, 작업 결과를 [pendingPolls] 번 `PENDING`
/// 으로 준 뒤 [finalStatus] 로 끝낸다. 성공으로 끝날 때 [policies] 에 반영한다.
class FakePolicyServer implements HttpClientAdapter {
  /// 채널 10. 팀 1 의 텍스트 채널.
  final channel = <String, dynamic>{
    'id': 10,
    'name': '백엔드',
    'type': 'TEXT',
    'viewType': 'TEXT',
    'teamId': 1,
  };

  /// 팀 1 의 역할. 기본 역할(1)은 메시지 보내기가 켜져 있다.
  List<Map<String, dynamic>> roles = [
    {
      'id': 1,
      'name': '@everyone',
      'permissions': {'message_send': true, 'message_pin': false},
    },
    {
      'id': 3,
      'name': '디자이너',
      'permissions': {'message_send': true, 'message_pin': true},
    },
  ];

  /// 채널 10 의 역할 id 별 정책.
  final policies = <int, Map<String, bool>>{
    3: {'message_pin': false},
  };

  /// 텍스트 채널에서 덮어쓸 수 있는 권한.
  final permissionGroups = [
    {
      'key': 'MESSAGE',
      'title': '메시지',
      'permissions': [
        {
          'key': 'message_send',
          'title': '메시지 보내기',
          'description': '채널에 메시지를 보낼 수 있습니다.',
          'channelTypes': ['TEXT'],
        },
        {
          'key': 'message_pin',
          'title': '메시지 고정',
          'description': '메시지를 고정할 수 있습니다.',
          'channelTypes': ['TEXT'],
        },
      ],
    },
  ];

  /// 받은 요청. 쿼리가 있으면 `?` 뒤에 붙인다.
  final calls = <String>[];

  /// 요청 본문(JSON 디코드한 값).
  final bodies = <String, Object?>{};

  /// 정책 작업 요청마다 보낸 `Idempotency-Key`.
  final idempotencyKeys = <String?>[];

  /// 이 요청들은 응답 없이 연결이 끊긴다.
  final disconnected = <String>{};

  /// 이 요청들에는 [statusCode] 와 서버 사유로 실패한다.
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

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? const <int>[]
        : (await requestStream.toList()).expand((chunk) => chunk).toList();
    final uri = options.uri;
    final path = uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(uri.hasQuery ? '$call?${uri.query}' : call);
    if (bytes.isNotEmpty) bodies[call] = jsonDecode(utf8.decode(bytes));
    if (disconnected.contains(call)) throw const SocketException('연결 끊김');
    if (failing.contains(call)) {
      return _json({'message': '서버가 거절했다'}, statusCode);
    }

    switch (call) {
      case 'GET /channel/channels/10':
        return _ok(channel);
      case 'GET /team/teams/1/roles':
        return _ok(roles);
      case 'GET /channel/channels/10/role-policies':
        return _ok([
          for (final MapEntry(:key, :value) in policies.entries)
            {'roleId': key, 'priority': 0, 'permissions': value},
        ]);
      case 'GET /preference/preferences/role-permissions':
        return _ok(permissionGroups);
    }

    // api, channel 을 떼고 channels/10/role-policies/{roleId}(/operations/{id}) 만 본다.
    final segments = uri.pathSegments.skip(2).toList();
    if (segments.length < 4 || segments[2] != 'role-policies') {
      return _json({'message': '없는 경로: $call'}, 404);
    }
    final roleId = int.parse(segments[3]);
    if (segments.length == 6 && segments[4] == 'operations') {
      await operationGate;
      return _ok(_poll(segments[5]));
    }
    final apply = switch (options.method) {
      'PUT' => () {
        final permissions =
            ((bodies[call]! as Map<String, dynamic>)['permissions'] as Map)
                .cast<String, bool>();
        policies[roleId] = permissions;
        return permissions;
      },
      'DELETE' => () {
        policies.remove(roleId);
        return null;
      },
      _ => null,
    };
    if (apply == null) return _json({'message': '없는 경로: $call'}, 404);
    idempotencyKeys.add(options.headers['Idempotency-Key'] as String?);
    final id = 'op-${_operations.length + 1}';
    _operations[id] = _Operation(apply);
    return _json({
      'status': '202 ACCEPTED',
      'code': 202,
      'message': 'Accepted',
      'data': {'operationId': id, 'status': 'PENDING'},
    }, 202);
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
    final permissions = operation.result ??= operation.apply();
    return {
      'operationId': id,
      'status': 'SUCCEEDED',
      'permissions': permissions,
    };
  }

  ResponseBody _ok(Object data) => _json({
    'status': '200 OK',
    'code': 200,
    'message': 'OK',
    'data': data,
  }, 200);

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

class _Operation {
  _Operation(this.apply);

  final Map<String, bool>? Function() apply;
  Map<String, bool>? result;
  int polls = 0;
}

Dio _dio(HttpClientAdapter adapter, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = adapter;

/// [server] 로 요청을 보내는 저장소. 작업 결과를 기다리지 않고 바로 다시 읽는다.
ChannelRolePolicyRepository policyRepositoryOf(
  FakePolicyServer server, {
  int maxPolls = 20,
}) => ChannelRolePolicyRepository.withDio(
  channel: _dio(server, 'channel'),
  team: _dio(server, 'team'),
  preference: _dio(server, 'preference'),
  pollInterval: Duration.zero,
  maxPolls: maxPolls,
);

ChannelRepository channelRepositoryOf(FakePolicyServer server) =>
    ChannelRepository.withDio(_dio(server, 'channel'));

/// 팀 1 상세와 사용자 1 의 역할만 답하는 가짜 서버. 채널 설정의 `권한` 메뉴를 가르는 데 쓴다.
class FakeTeamAccessServer implements HttpClientAdapter {
  FakeTeamAccessServer({this.permissions = const {}, this.ownerId = 2});

  /// 사용자 1 의 역할에 켜진 권한.
  final Map<String, bool> permissions;

  /// 팀 1 의 소유자.
  final int ownerId;

  /// true 면 모든 요청에 500 을 준다.
  bool failing = false;

  /// 받은 요청.
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final call =
        '${options.method} ${options.uri.path.replaceFirst('/api', '')}';
    calls.add(call);
    if (failing) return ResponseBody.fromString('', 500);
    final data = switch (call) {
      'GET /team/teams/1' => {'id': 1, 'name': '팀', 'ownerId': ownerId},
      'GET /team/teams/1/members/1/roles' => [
        {'id': 3, 'name': '디자이너', 'permissions': permissions},
      ],
      _ => null,
    };
    if (data == null) return ResponseBody.fromString('', 404);
    return ResponseBody.fromString(
      jsonEncode({'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

TeamRepository teamRepositoryOf(FakeTeamAccessServer server) =>
    TeamRepository.withDio(_dio(server, 'team'));
