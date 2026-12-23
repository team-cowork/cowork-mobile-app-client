import 'package:equatable/equatable.dart';

/// 역할 상세에서 보이는 팀 멤버 하나와 그 멤버가 가진 역할.
class TeamMember extends Equatable {
  const TeamMember({
    required this.userId,
    required this.name,
    required this.roleIds,
  });

  final int userId;

  /// 이름을 못 읽었으면 빈 문자열.
  final String name;

  final Set<int> roleIds;

  TeamMember copyWith({Set<int>? roleIds}) =>
      TeamMember(userId: userId, name: name, roleIds: roleIds ?? this.roleIds);

  @override
  List<Object?> get props => [userId, name, roleIds];
}
