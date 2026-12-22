part of 'blocked_users_bloc.dart';

sealed class BlockedUsersEvent extends Equatable {
  const BlockedUsersEvent();

  /// 차단한 사용자 목록을 읽는다. 다시 시도에도 쓴다.
  const factory BlockedUsersEvent.requested() = BlockedUsersRequested;

  /// [userId] 의 차단을 푼다.
  const factory BlockedUsersEvent.unblocked(int userId) = BlockedUserUnblocked;

  @override
  List<Object?> get props => [];
}

final class BlockedUsersRequested extends BlockedUsersEvent {
  const BlockedUsersRequested();
}

final class BlockedUserUnblocked extends BlockedUsersEvent {
  const BlockedUserUnblocked(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}
