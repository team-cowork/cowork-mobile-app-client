part of 'user_profile_bloc.dart';

sealed class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  /// 프로필을 (다시) 읽는다.
  const factory UserProfileEvent.requested() = UserProfileRequested;

  @override
  List<Object?> get props => [];
}

final class UserProfileRequested extends UserProfileEvent {
  const UserProfileRequested();
}
