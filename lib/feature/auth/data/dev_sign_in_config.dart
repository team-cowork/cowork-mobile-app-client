import 'package:flutter/foundation.dart';

/// 개발 계정 로그인(`/auth/dev-signin`) 설정값.
///
/// 게이트웨이는 `X-Dev-Credential` 헤더가 `DEV_ORIGIN_CREDENTIAL` 과 같을 때만 개발 계정
/// 로그인을 받아 준다. 값은 팀 내부에서 따로 받아 `.env` 의 `COWORK_DEV_CREDENTIAL` 에
/// 넣고 `--dart-define-from-file=.env` 로 주입한다. 커밋하지 않는다.
abstract final class DevSignInConfig {
  /// debug 빌드에서만 주입값을 읽는다.
  ///
  /// [kDebugMode] 는 컴파일 타임 상수라 profile·release 빌드에서는 이 식이 `''` 로
  /// 접혀서, `.env` 를 그대로 넘겨 빌드해도 자격증명 문자열이 바이너리에 남지 않는다.
  /// 화면에서만 숨기면 값은 그대로 들어가 디컴파일로 꺼낼 수 있다.
  /// (웹도 production 에서 값을 버린다: `cowork-web-client/src/shared/api/dev-credential.ts`)
  static const String credential = kDebugMode
      ? String.fromEnvironment('COWORK_DEV_CREDENTIAL')
      : '';

  /// 개발 계정 로그인 폼을 보여 줄지. 자격증명이 없으면 게이트웨이가 403 을 줄 게
  /// 정해져 있어 폼을 띄우지 않는다.
  static const bool enabled = credential != '';
}
