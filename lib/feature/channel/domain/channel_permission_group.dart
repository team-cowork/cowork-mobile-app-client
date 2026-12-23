import 'package:equatable/equatable.dart';

/// 채널 권한 화면에서 함께 보이는 권한 묶음. (메시지·음성 등)
class ChannelPermissionGroup extends Equatable {
  const ChannelPermissionGroup({
    required this.title,
    required this.permissions,
  });

  final String title;
  final List<ChannelPermission> permissions;

  @override
  List<Object?> get props => [title, permissions];
}

/// 채널에서 역할마다 허용·거부할 수 있는 권한 하나.
class ChannelPermission extends Equatable {
  const ChannelPermission({
    required this.key,
    required this.title,
    required this.description,
  });

  /// [ChannelRolePolicy] 권한 맵의 키.
  final String key;
  final String title;
  final String description;

  @override
  List<Object?> get props => [key, title, description];
}
