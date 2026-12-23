import 'package:equatable/equatable.dart';

/// 역할 상세에서 함께 보이는 권한 묶음. (팀 관리·멤버 관리 등)
class RolePermissionGroup extends Equatable {
  const RolePermissionGroup({required this.title, required this.permissions});

  final String title;
  final List<RolePermission> permissions;

  @override
  List<Object?> get props => [title, permissions];
}

/// 역할에 켜고 끌 수 있는 권한 하나.
class RolePermission extends Equatable {
  const RolePermission({
    required this.key,
    required this.title,
    required this.description,
  });

  /// `TeamRole.permissions` 의 키.
  final String key;
  final String title;
  final String description;

  @override
  List<Object?> get props => [key, title, description];
}
