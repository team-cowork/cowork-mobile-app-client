import 'package:freezed_annotation/freezed_annotation.dart';

part 'team_role_response.freezed.dart';
part 'team_role_response.g.dart';

/// 팀 역할 하나. `GET /teams/{teamId}/roles`, `GET /teams/{teamId}/members/{userId}/roles`
/// 응답 원소이고, 역할 작업이 성공하면 작업 응답의 `role` 로도 온다.
@freezed
abstract class TeamRoleResponse with _$TeamRoleResponse {
  const factory TeamRoleResponse({
    required int id,
    @Default('') String name,

    /// `#RRGGBB`.
    @Default('#99AAB5') String colorHex,

    /// 클수록 상위 역할.
    @Default(0) int priority,

    /// 활성 멤버 모두에게 자동으로 붙는 기본 역할(`@everyone`)인지.
    @Default(false) bool isDefault,

    /// 권한 키(`manage_team` 등)별 허용 여부. 서버는 모든 키를 채워 보낸다.
    @Default({}) Map<String, bool> permissions,
  }) = _TeamRoleResponse;

  factory TeamRoleResponse.fromJson(Map<String, dynamic> json) =>
      _$TeamRoleResponseFromJson(json);
}
