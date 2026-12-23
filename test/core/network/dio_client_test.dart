import 'dart:async';

import 'package:cowork_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _SecretServer implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('{"data":{"secret":"test-secret"}}', 200);

  @override
  void close({bool force = false}) {}
}

void main() {
  test('본문 로그를 끄면 응답의 비밀키가 디버그 로그에 남지 않는다', () async {
    Future<String> logOf({required bool logResponseBody}) async {
      final lines = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => lines.add(message ?? '');
      try {
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = _SecretServer()
          ..interceptors.add(
            debugLogInterceptor(
              ApiService.channel,
              logResponseBody: logResponseBody,
            ),
          );
        await runZoned(
          () => dio.get<String>('/webhooks'),
          zoneSpecification: ZoneSpecification(
            print: (_, _, _, line) => lines.add(line),
          ),
        );
      } finally {
        debugPrint = original;
      }
      return lines.join('\n');
    }

    expect(await logOf(logResponseBody: true), contains('test-secret'));
    expect(await logOf(logResponseBody: false), isNot(contains('test-secret')));
  });

  test('게이트웨이 주소 뒤에 서비스 prefix 를 붙인다', () {
    expect(
      serviceBaseUrl('https://example.test/api', ApiService.authorization),
      'https://example.test/api/authorization',
    );
    expect(
      serviceBaseUrl('https://example.test/api', ApiService.user),
      'https://example.test/api/user',
    );
  });

  test('게이트웨이 주소 끝의 / 는 겹치지 않는다', () {
    expect(
      serviceBaseUrl('https://example.test/api/', ApiService.user),
      'https://example.test/api/user',
    );
  });

  test('원소를 가리지 않는 목록은 감싼 응답과 그냥 배열 모두 읽는다', () {
    expect(unwrapRawListPayload('{"data":[2,5]}'), [2, 5]);
    expect(unwrapRawListPayload('[2,5]'), [2, 5]);
    expect(unwrapRawListPayload(''), isEmpty);
    expect(unwrapRawListPayload('{"data":{}}'), isEmpty);
  });

  test('객체 목록은 객체가 아닌 원소를 뺀다', () {
    expect(unwrapListPayload('{"data":[{"id":1},2]}'), [
      {'id': 1},
    ]);
  });
}
