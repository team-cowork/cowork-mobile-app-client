import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_detail_response.freezed.dart';
part 'project_detail_response.g.dart';

/// `GET /projects/{projectId}` 응답. 프로젝트 설정 화면에서 쓰는 필드만 옮긴다.
@freezed
abstract class ProjectDetailResponse with _$ProjectDetailResponse {
  const factory ProjectDetailResponse({
    required int id,

    /// 팀에서 빠졌다는 소켓 이벤트를 이 프로젝트의 팀과 맞춰 볼 때 쓴다.
    required int teamId,
    @Default('') String name,
    String? description,
  }) = _ProjectDetailResponse;

  factory ProjectDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$ProjectDetailResponseFromJson(json);
}
