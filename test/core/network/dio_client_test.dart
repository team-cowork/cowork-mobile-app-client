import 'package:cowork_app/core/network/dio_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
