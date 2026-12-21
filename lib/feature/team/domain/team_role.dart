import 'package:equatable/equatable.dart';

/// 팀 역할 하나. 역할 목록·상세 화면이 그린다.
class TeamRole extends Equatable {
  const TeamRole({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.priority,
    required this.isDefault,
    required this.isOwner,
    required this.permissions,
  });

  final int id;
  final String name;

  /// `#RRGGBB`.
  final String colorHex;

  /// 클수록 상위 역할. 목록을 이 순서로 늘어놓는다.
  final int priority;

  /// 모든 멤버에게 자동으로 붙는 기본 역할(`@everyone`)인지. 이름을 바꾸거나 지우거나
  /// 멤버에게 직접 주고 뺄 수 없다.
  final bool isDefault;

  /// 소유자에게 붙는 역할인지. 소유권을 넘길 때만 바뀌어 직접 고칠 수 없다.
  final bool isOwner;

  /// 권한 키(`manage_team` 등)별 허용 여부.
  final Map<String, bool> permissions;

  bool allows(String permissionKey) => permissions[permissionKey] == true;

  TeamRole copyWith({
    String? name,
    String? colorHex,
    Map<String, bool>? permissions,
  }) => TeamRole(
    id: id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    priority: priority,
    isDefault: isDefault,
    isOwner: isOwner,
    permissions: permissions ?? this.permissions,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    colorHex,
    priority,
    isDefault,
    isOwner,
    permissions,
  ];
}
