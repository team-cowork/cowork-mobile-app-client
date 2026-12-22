import 'package:dio/dio.dart';

import '../../../../core/network/http_error_message.dart';
import '../../data/repositories/team_role_repository.dart';

/// 역할 작업 실패를 사용자 문구로 바꾼다.
///
/// 역할 작업은 요청 단계에서 거절되거나([DioException]), 받아진 뒤 처리 중에 실패한다
/// ([TeamRoleOperationFailure]). 서버가 사유를 줬으면 그것을, 아니면 [fallback] 을 쓴다.
String roleFailureMessageOf(Object error, String fallback) => switch (error) {
  DioException() => dioErrorMessage(error),
  TeamRoleOperationFailure(kind: TeamRoleOperationFailureKind.timedOut) =>
    '아직 처리 중이에요. 잠시 후 다시 확인해 주세요.',
  TeamRoleOperationFailure(:final detail) => detail ?? fallback,
  _ => fallback,
};
