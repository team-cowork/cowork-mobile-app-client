import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/domain/profile_entity.dart';
import '../../../../../shared/utils/chat_author.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/repositories/dm_repository.dart';

part 'blocked_users_event.dart';
part 'blocked_users_state.dart';

/// 차단한 사용자 목록 화면 상태를 관리하는 Bloc.
///
/// 서버는 차단한 사람의 id 만 주어 이름은 따로 읽는다. 이름을 못 읽어도 목록은
/// 보여 주어 차단을 풀 수 있게 한다.
class BlockedUsersBloc extends Bloc<BlockedUsersEvent, BlockedUsersState> {
  BlockedUsersBloc({
    required DmRepository dmRepository,
    required ProfileRepository profileRepository,
  }) : _dmRepository = dmRepository,
       _profileRepository = profileRepository,
       super(const BlockedUsersState.initial()) {
    on<BlockedUsersRequested>(_onLoad);
    on<BlockedUserUnblocked>(_onUnblock);
  }

  final DmRepository _dmRepository;
  final ProfileRepository _profileRepository;

  Future<void> _onLoad(
    BlockedUsersRequested event,
    Emitter<BlockedUsersState> emit,
  ) async {
    emit(const BlockedUsersState.loading());
    final Set<int> ids;
    try {
      ids = await _dmRepository.fetchBlockedUserIds();
    } catch (e, s) {
      Logger.e('차단 목록 조회 실패', tag: 'BlockedUsers', error: e, stackTrace: s);
      emit(BlockedUsersState.failure(failureMessageOf(e)));
      return;
    }
    final names = await _fetchNames(ids);
    // 이름이 같거나 못 읽은 사람끼리는 id 순으로 두어, 다시 열어도 같은 자리에 있게 한다.
    final users = [for (final id in ids) chatAuthorOf(id, names[id] ?? '')]
      ..sort((a, b) {
        final byName = a.name.compareTo(b.name);
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });
    emit(BlockedUsersState.success(BlockedUsersData(users: users)));
  }

  /// 차단을 풀고, 서버가 받아들이면 목록에서 뺀다.
  Future<void> _onUnblock(
    BlockedUserUnblocked event,
    Emitter<BlockedUsersState> emit,
  ) async {
    final current = state;
    if (current is! AsyncSuccess<BlockedUsersData> ||
        current.data.unblocking.contains(event.userId)) {
      return;
    }
    final data = current.data;
    emit(
      BlockedUsersState.success(
        data.copyWith(unblocking: {...data.unblocking, event.userId}),
      ),
    );

    Object? failure;
    try {
      await _dmRepository.unblockUser(event.userId);
    } catch (e, s) {
      Logger.e('차단 해제 실패', tag: 'BlockedUsers', error: e, stackTrace: s);
      failure = e;
    }
    // 기다리는 사이 다른 사람의 해제가 끝났을 수 있어 지금 상태에서 고친다.
    if (state case AsyncSuccess(data: final latest)) {
      final unblocking = {...latest.unblocking}..remove(event.userId);
      emit(
        BlockedUsersState.success(
          failure == null
              ? latest.copyWith(
                  users: [
                    for (final user in latest.users)
                      if (user.id != event.userId) user,
                  ],
                  unblocking: unblocking,
                )
              : latest.copyWith(
                  unblocking: unblocking,
                  errorMessage: failureMessageOf(failure, '차단을 풀지 못했어요.'),
                ),
        ),
      );
    }
  }

  /// 사용자 id → 표시 이름. 못 읽으면 빈 맵이라 `알 수 없음` 으로 보인다.
  Future<Map<int, String>> _fetchNames(Set<int> ids) async {
    if (ids.isEmpty) return const {};
    try {
      return {
        for (final user in await _profileRepository.fetchDisplayNames(ids))
          user.id: user.displayName,
      };
    } catch (e, s) {
      Logger.e('차단 목록 이름 조회 실패', tag: 'BlockedUsers', error: e, stackTrace: s);
      return const {};
    }
  }
}
