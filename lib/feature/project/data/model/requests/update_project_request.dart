import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_project_request.freezed.dart';
part 'update_project_request.g.dart';

/// `PATCH /projects/{projectId}` 요청 본문. 바꿀 필드만 보낸다.
///
/// 서버는 빠지거나 null 인 필드를 그대로 둔다. 그래서 설명을 지우려면 null 이 아니라
/// 빈 문자열을 보낸다.
@Freezed(fromJson: false, toJson: true)
abstract class UpdateProjectRequest with _$UpdateProjectRequest {
  @JsonSerializable(includeIfNull: false, createFactory: false)
  const factory UpdateProjectRequest({String? name, String? description}) =
      _UpdateProjectRequest;
}
