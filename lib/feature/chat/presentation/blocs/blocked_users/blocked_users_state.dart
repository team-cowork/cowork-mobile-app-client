part of 'blocked_users_bloc.dart';

typedef BlockedUsersState = AsyncState<BlockedUsersData>;

/// 차단한 사용자 목록 화면이 그리는 데이터.
final class BlockedUsersData extends Equatable {
  const BlockedUsersData({
    required this.users,
    this.unblocking = const {},
    this.errorMessage,
  });

  /// 차단한 사용자. 이름순이고, 이름이 같으면 id 순이다.
  final List<ProfileEntity> users;

  /// 차단 해제 요청이 오가는 사용자 id.
  final Set<int> unblocking;

  /// 직전 차단 해제가 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  /// [errorMessage] 는 넘기지 않으면 지운다. 한 번 알린 사유가 남지 않게 한다.
  BlockedUsersData copyWith({
    List<ProfileEntity>? users,
    Set<int>? unblocking,
    String? errorMessage,
  }) => BlockedUsersData(
    users: users ?? this.users,
    unblocking: unblocking ?? this.unblocking,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [users, unblocking, errorMessage];
}
