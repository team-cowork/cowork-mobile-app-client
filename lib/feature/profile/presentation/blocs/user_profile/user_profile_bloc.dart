import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../domain/profile.dart';

part 'user_profile_event.dart';
part 'user_profile_state.dart';

/// 다른 사용자 프로필 시트의 상태를 관리하는 Bloc. [userId] 의 프로필을 읽는다.
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc(this._repository, {required this.userId})
    : super(const UserProfileState.initial()) {
    on<UserProfileRequested>(_onLoad);
  }

  final ProfileRepository _repository;
  final int userId;

  Future<void> _onLoad(
    UserProfileRequested event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(const UserProfileState.loading());
    try {
      final user = await _repository.fetchUser(userId);
      emit(UserProfileState.success(UserProfile.fromUser(user, id: userId)));
    } catch (e, s) {
      Logger.e('사용자 프로필 조회 실패', tag: 'Profile', error: e, stackTrace: s);
      emit(UserProfileState.failure(failureMessageOf(e)));
    }
  }
}
