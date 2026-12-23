import 'package:equatable/equatable.dart';

import '../../../shared/domain/profile_entity.dart';

/// 프로젝트 설정 화면이 그리는 프로젝트 정보.
class ProjectSettings extends Equatable {
  const ProjectSettings({
    required this.teamId,
    required this.name,
    required this.description,
    required this.members,
  });

  final int teamId;
  final String name;
  final String description;

  /// 프로젝트를 볼 수 있는 사용자. 서버가 준 순서 그대로다.
  final List<ProfileEntity> members;

  ProjectSettings copyWith({String? name, String? description}) =>
      ProjectSettings(
        teamId: teamId,
        name: name ?? this.name,
        description: description ?? this.description,
        members: members,
      );

  @override
  List<Object?> get props => [teamId, name, description, members];
}
