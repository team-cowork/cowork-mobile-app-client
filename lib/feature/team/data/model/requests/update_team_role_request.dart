import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_team_role_request.freezed.dart';
part 'update_team_role_request.g.dart';

/// `PATCH /teams/{teamId}/roles/{roleId}` 요청 본문.
///
/// 서버는 보낸 필드만 바꾼다. [permissions] 도 보낸 키만 바꾸고 나머지 권한은 그대로 둔다.
@Freezed(fromJson: false, toJson: true)
abstract class UpdateTeamRoleRequest with _$UpdateTeamRoleRequest {
  @JsonSerializable(includeIfNull: false, createFactory: false)
  const factory UpdateTeamRoleRequest({
    String? name,

    /// `#RRGGBB`.
    String? colorHex,
    Map<String, bool>? permissions,
  }) = _UpdateTeamRoleRequest;
}
