import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/channel/data/repositories/shared_account_repository.dart';
import 'package:dio/dio.dart';

/// 계정 공유 테스트용 가짜 channel 서비스. 채널 10 의 공유 계정을 들고 서버처럼
/// 등록·수정·삭제하고, 받은 요청을 `METHOD 경로` 로 적어 둔다. 모르는 경로는 404 다.
class FakeSharedAccountServer implements HttpClientAdapter {
  FakeSharedAccountServer({List<Map<String, dynamic>>? accounts})
    : accounts =
          accounts ??
          [
            accountJson(1, 'GITHUB', 'GitHub', identifier: 'team@cowork.dev'),
            accountJson(2, 'CUSTOM', '사내 Jenkins', label: '사내 Jenkins'),
          ];

  final List<Map<String, dynamic>> accounts;

  /// 계정 id → 비밀번호 원문. 없으면 서버처럼 404 로 답한다.
  final credentials = <int, String>{1: 'P@ssw0rd!'};

  final calls = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  /// 이 요청에는 [failStatus] 와 [failMessage] 로 답한다.
  String? failing;
  int failStatus = 500;
  String failMessage = '서버 오류';

  /// 요청별로 걸어 두면 그때의 응답을 만든 뒤 Future 가 끝날 때까지 붙잡는다.
  final gates = <String, Future<void>>{};

  static const _base = '/channel/channels/10/accounts';

  int _nextId = 100;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    Map<String, dynamic> body = const {};
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((c) => c).toList();
      if (bytes.isNotEmpty) {
        body = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        bodies[call] = body;
      }
    }
    if (call == failing) return _json({'message': failMessage}, failStatus);

    if (call == 'GET $_base') {
      return _ok([
        for (final account in accounts)
          {
            ...account,
            if (account['maskedCredential'] != null) 'maskedCredential': '••••',
          },
      ]);
    }
    if (call == 'POST $_base') {
      final account = accountJson(
        _nextId++,
        body['provider'] as String,
        body['providerLabel'] as String? ?? body['provider'] as String,
        label: body['providerLabel'] as String?,
        identifier: body['accountIdentifier'] as String?,
        masked: body['credential'] == null ? null : '••••new',
      );
      accounts.add(account);
      return _json({
        'status': '201 CREATED',
        'code': 201,
        'message': 'Created',
        'data': account,
      }, 201);
    }

    final match = RegExp(
      '^(\\w+) $_base/(\\d+)(/credential/copy)?\$',
    ).firstMatch(call);
    final id = int.tryParse(match?.group(2) ?? '');
    final index = accounts.indexWhere((account) => account['id'] == id);
    if (match == null || id == null || index < 0) {
      return _json({'message': '공유 계정을 찾을 수 없습니다.'}, 404);
    }
    if (match.group(3) != null) {
      final credential = credentials[id];
      if (credential == null) {
        return _json({'message': '저장된 credential이 없습니다.'}, 404);
      }
      return _ok({'credential': credential});
    }
    if (gates[call] case final gate?) {
      final response = _ok(accounts[index]);
      await gate;
      return response;
    }
    return switch (match.group(1)) {
      'GET' => _ok(accounts[index]),
      'PATCH' => _ok(
        accounts[index] = {
          ...accounts[index],
          if (body['accountIdentifier'] != null)
            'accountIdentifier': body['accountIdentifier'],
          if (body['providerLabel'] != null) ...{
            'providerLabel': body['providerLabel'],
            'displayName': body['providerLabel'],
          },
          if (body['credential'] != null) 'maskedCredential': '••••edit',
        },
      ),
      'DELETE' => () {
        accounts.removeAt(index);
        return ResponseBody.fromString('', 204);
      }(),
      _ => _json({'message': '없는 경로: $path'}, 404),
    };
  }

  static ResponseBody _ok(Object data) =>
      _json({'status': '200 OK', 'code': 200, 'message': 'OK', 'data': data});

  static ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

/// 서버 공유 계정 응답 하나. 상세 응답처럼 가린 비밀번호의 끝자리가 보인다.
Map<String, dynamic> accountJson(
  int id,
  String provider,
  String displayName, {
  String? label,
  String? identifier,
  String? masked = '••••w0rd!',
  bool oauth = false,
}) => {
  'id': id,
  'channelId': 10,
  'provider': provider,
  'providerLabel': label,
  'displayName': displayName,
  'loginUrl': provider == 'GITHUB' ? 'https://github.com/login' : null,
  'accountIdentifier': identifier,
  'maskedCredential': masked,
  'connectedViaOAuth': oauth,
  'createdBy': 1,
  'createdAt': '2026-12-01T10:00:00',
  'updatedAt': '2026-12-01T10:00:00',
};

SharedAccountRepository sharedAccountRepositoryOf(
  FakeSharedAccountServer server,
) => SharedAccountRepository.withDio(
  Dio(
    BaseOptions(
      baseUrl: 'https://example.test/api/channel',
      contentType: Headers.jsonContentType,
      responseType: ResponseType.plain,
    ),
  )..httpClientAdapter = server,
);
