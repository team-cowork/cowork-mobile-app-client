import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_member_response.freezed.dart';
part 'project_member_response.g.dart';

/// `GET /projects/{projectId}/members` 응답 원소. 프로젝트를 볼 수 있는 사용자 하나.
///
/// 서버가 사용자 id 만 줘서 이름은 따로 채운다.
@freezed
abstract class ProjectMemberResponse with _$ProjectMemberResponse {
  const factory ProjectMemberResponse({required int userId}) =
      _ProjectMemberResponse;

  factory ProjectMemberResponse.fromJson(Map<String, dynamic> json) =>
      _$ProjectMemberResponseFromJson(json);
}
