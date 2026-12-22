import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_team_role_request.freezed.dart';
part 'create_team_role_request.g.dart';

/// `POST /teams/{teamId}/roles` 요청 본문.
///
/// 색상·우선순위·권한은 보내지 않으면 서버 기본값(회색, 0, 모두 꺼짐)으로 만든다.
@Freezed(fromJson: false, toJson: true)
abstract class CreateTeamRoleRequest with _$CreateTeamRoleRequest {
  @JsonSerializable(includeIfNull: false, createFactory: false)
  const factory CreateTeamRoleRequest({required String name}) =
      _CreateTeamRoleRequest;
}
