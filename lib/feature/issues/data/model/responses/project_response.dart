import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_response.freezed.dart';
part 'project_response.g.dart';

/// `GET /project/projects/me` 응답의 프로젝트 하나.
@freezed
abstract class ProjectResponse with _$ProjectResponse {
  const factory ProjectResponse({
    required int id,
    @Default('') String name,

    /// 프로젝트가 속한 팀. 저장소 연결 화면이 팀 GitHub App 설치와 채널 목록에 쓴다.
    /// 서버는 늘 주지만, 이슈 탭이 같은 모델을 쓰고 이 값이 없어도 동작하게 nullable 로 둔다.
    int? teamId,
  }) = _ProjectResponse;

  factory ProjectResponse.fromJson(Map<String, dynamic> json) =>
      _$ProjectResponseFromJson(json);
}
