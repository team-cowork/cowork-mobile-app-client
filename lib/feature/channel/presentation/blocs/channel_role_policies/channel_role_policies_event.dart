part of 'channel_role_policies_bloc.dart';

sealed class ChannelRolePoliciesEvent extends Equatable {
  const ChannelRolePoliciesEvent();

  /// 역할과 정책을 처음 불러온다. 다시 시도에도 쓴다.
  const factory ChannelRolePoliciesEvent.requested() =
      ChannelRolePoliciesRequested;

  /// [roleId] 역할의 [key] 권한을 이 채널에서 [value] 로 둔다.
  const factory ChannelRolePoliciesEvent.overrideChanged({
    required int roleId,
    required String key,
    required PermissionOverride value,
  }) = ChannelRolePolicyOverrideChanged;

  @override
  List<Object?> get props => [];
}

final class ChannelRolePoliciesRequested extends ChannelRolePoliciesEvent {
  const ChannelRolePoliciesRequested();
}

final class ChannelRolePolicyOverrideChanged extends ChannelRolePoliciesEvent {
  const ChannelRolePolicyOverrideChanged({
    required this.roleId,
    required this.key,
    required this.value,
  });

  final int roleId;
  final String key;
  final PermissionOverride value;

  @override
  List<Object?> get props => [roleId, key, value];
}
