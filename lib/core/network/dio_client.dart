import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../feature/auth/data/auth_repository.dart';
import '../../feature/auth/data/dgsm_oauth_config.dart';
import 'auth_interceptor.dart';

/// 게이트웨이가 라우팅하는 백엔드 서비스. [name] 이 게이트웨이 경로 prefix 다.
///
/// 게이트웨이는 `/api/<service>/...` 로 서비스를 가른다. Swagger 의 서비스별
/// basePath(`/v3/api-docs/<service>`)와 같은 값이라, 저장소의 요청 경로를 스펙과
/// 똑같이 적을 수 있다. 쓰는 서비스만 둔다.
enum ApiService {
  authorization,
  user,
  team,
  channel,
  chat,
  preference,
  notification,
  project,
}

/// [service] 를 향하는 Cowork API 게이트웨이 dio 인스턴스를 만든다.
///
/// 인증 헤더는 붙지 않는다. `/auth/*` 를 부르는 [AuthRepository] 전용이고, 그 밖의
/// API 는 [createAuthedDio] 를 쓴다.
///
/// 저장소마다 각자 `Dio()` 를 세우면 baseUrl 과 로깅 설정이 갈라지므로 여기로 모은다.
///
/// 응답에 비밀번호나 비밀키가 오는 저장소는 [logResponseBody] 를 꺼 디버그 로그에 남지
/// 않게 한다.
Dio createDio(ApiService service, {bool logResponseBody = true}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: serviceBaseUrl(DgsmOAuthConfig.apiBaseUrl, service),
      contentType: Headers.jsonContentType,
      // 본문을 문자열 그대로 받는다. 응답을 벗겨내는 쪽이 raw JSON 을 파싱하는 구조라
      // dio 의 자동 디코딩을 끄는 편이 분기가 하나 줄어든다.
      responseType: ResponseType.plain,
      // 응답 없는 요청을 끝없이 기다리지 않는다. 토큰 갱신이 걸려 있으면 그 사이
      // 로그아웃·재로그인이 끼어들 틈도 길어진다. 시간이 지나면 응답 없는 실패라
      // 네트워크 오류와 똑같이 다뤄진다.
      // ponytail: sendTimeout 은 두지 않는다. 느린 망에서 사진 업로드가 끊긴다.
      // 스트림 응답(SSE 등)을 받을 때는 receiveTimeout 을 그 요청에서 꺼야 한다.
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      debugLogInterceptor(service, logResponseBody: logResponseBody),
    );
  }
  return dio;
}

/// 디버그 빌드에서 요청과 응답을 남기는 인터셉터.
///
/// ponytail: 본문과 헤더는 일부러 뺐다. 요청 본문엔 refresh_token 이, 헤더엔
/// Bearer 토큰과 로그인 시도 쿠키가 들어 있어 logcat 에 그대로 남는다. 본문까지 봐야 하는
/// 순간이 오면 그때만 requestBody 를 잠깐 켜고 되돌린다.
/// 응답 본문은 authorization 과 [logResponseBody] 를 끈 곳만 뺀다. authorization 응답엔
/// access/refresh token 이 들어 있다.
@visibleForTesting
LogInterceptor debugLogInterceptor(
  ApiService service, {
  bool logResponseBody = true,
}) => LogInterceptor(
  requestHeader: false,
  requestBody: false,
  responseHeader: false,
  responseBody: logResponseBody && service != ApiService.authorization,
);

/// 게이트웨이 주소(`.../api`) 뒤에 서비스 prefix 를 붙인다. 끝의 `/` 는 겹치지 않게 뗀다.
@visibleForTesting
String serviceBaseUrl(String apiBaseUrl, ApiService service) {
  final base = apiBaseUrl.endsWith('/')
      ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
      : apiBaseUrl;
  return '$base/${service.name}';
}

/// 서명된 임시 주소의 파일을 받는 dio. 인증 헤더도 게이트웨이 prefix 도 없다.
///
/// [createDio] 와 같은 이유로 응답이 멈춰도 끝없이 기다리지 않게 시간 제한을 둔다.
/// 파일은 JSON 보다 크므로 받는 시간만 조금 더 준다.
Dio createFileDio() => Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ),
);

/// 인증이 필요한 API 용 dio. access token 을 붙이고 401 이면 갱신해 재시도한다.
///
/// 갱신은 [AuthRepository.restoreSession] 이 그대로 맡는다. 저장된 refresh token 으로
/// 새 토큰을 받아오고, 거절되면 로컬 토큰까지 지워 로그아웃 상태로 눕히는 동작이
/// 앱 시작 시 복원과 똑같기 때문이다. 로그인 화면으로 보내는 건
/// [AuthRepository.sessionExpired] 를 듣는 `AuthBloc` 이 한다.
Dio createAuthedDio(
  ApiService service,
  AuthRepository repository, {
  bool logResponseBody = true,
}) {
  final dio = createDio(service, logResponseBody: logResponseBody);
  dio.interceptors.add(
    AuthInterceptor(
      client: dio,
      accessToken: () => repository.accessToken,
      refresh: repository.restoreSession,
    ),
  );
  return dio;
}

/// 게이트웨이는 응답을 `{status, code, message, data}` 로 감싸고 서비스를 직접
/// 부르면 감싸지 않는다. 둘 다 받아준다. 본문 없는 204 는 빈 맵.
///
/// 저장소마다 이 분기를 다시 쓰지 않도록 네트워크 공통 모듈에 둔다.
Map<String, dynamic> unwrapPayload(String body) {
  if (body.isEmpty) return const {};
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) return const {};
  final data = decoded['data'];
  return data is Map<String, dynamic> ? data : decoded;
}

/// 목록 응답용 [unwrapPayload]. `data` 가 배열이면 그것을, 아니면 본문이 배열일
/// 때 그것을 준다. 배열이 아니면 빈 목록.
List<Map<String, dynamic>> unwrapListPayload(String body) =>
    unwrapRawListPayload(body).whereType<Map<String, dynamic>>().toList();

/// 원소를 가리지 않는 [unwrapListPayload]. id 배열처럼 객체가 아닌 목록에 쓴다.
List<Object?> unwrapRawListPayload(String body) {
  if (body.isEmpty) return const [];
  final decoded = jsonDecode(body);
  final data = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
  return data is List ? data : const [];
}
