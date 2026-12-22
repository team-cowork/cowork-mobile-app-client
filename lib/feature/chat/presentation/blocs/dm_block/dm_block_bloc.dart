import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../channel/data/repositories/channel_repository.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/repositories/dm_repository.dart';

part 'dm_block_event.dart';
part 'dm_block_state.dart';

/// DM 대화 상대의 차단 상태를 관리하는 Bloc.
///
/// 대화 화면은 채널 id 만 알고 들어올 때가 있어(알림·검색), 상대는 DM 채널 멤버에서
/// 나를 뺀 사람으로 찾는다. 차단 여부는 내 차단 목록에 상대가 있는지로 본다.
class DmBlockBloc extends Bloc<DmBlockEvent, DmBlockState> {
  DmBlockBloc({
    required this.channelId,
    required DmRepository dmRepository,
    required ChannelRepository channelRepository,
    required ProfileRepository profileRepository,
  }) : _dmRepository = dmRepository,
       _channelRepository = channelRepository,
       _profileRepository = profileRepository,
       super(const DmBlockState.initial()) {
    on<DmBlockRequested>(_onLoad);
    on<DmBlockChanged>(_onChange);
  }

  final int channelId;
  final DmRepository _dmRepository;
  final ChannelRepository _channelRepository;
  final ProfileRepository _profileRepository;

  Future<void> _onLoad(
    DmBlockRequested event,
    Emitter<DmBlockState> emit,
  ) async {
    emit(const DmBlockState.loading());
    try {
      final myId = await _profileRepository.fetchMyId();
      final members = await _channelRepository.fetchMembers(channelId);
      final blocked = await _dmRepository.fetchBlockedUserIds();
      final others = {
        for (final member in members)
          if (member.userId != myId) member.userId,
      };
      // 상대가 탈퇴했거나 나와의 대화면 차단할 사람이 없다.
      final peerId = others.length == 1 ? others.single : null;
      emit(
        DmBlockState.success(
          DmBlockData(
            peerId: peerId,
            isBlocked: peerId != null && blocked.contains(peerId),
          ),
        ),
      );
    } catch (e, s) {
      Logger.e('DM 차단 상태 조회 실패', tag: 'DmBlock', error: e, stackTrace: s);
      emit(DmBlockState.failure(failureMessageOf(e)));
    }
  }

  /// 상대를 차단하거나 푼다. 서버가 받아들인 뒤에 바꿔 보인다.
  Future<void> _onChange(
    DmBlockChanged event,
    Emitter<DmBlockState> emit,
  ) async {
    final current = state;
    if (current is! AsyncSuccess<DmBlockData>) return;
    final data = current.data;
    final peerId = data.peerId;
    if (peerId == null || data.saving || data.isBlocked == event.blocked) {
      return;
    }

    emit(DmBlockState.success(data.copyWith(saving: true)));
    try {
      if (event.blocked) {
        await _dmRepository.blockUser(peerId);
      } else {
        await _dmRepository.unblockUser(peerId);
      }
    } catch (e, s) {
      Logger.e('DM 차단 변경 실패', tag: 'DmBlock', error: e, stackTrace: s);
      final error = failureMessageOf(
        e,
        event.blocked ? '차단하지 못했어요.' : '차단을 풀지 못했어요.',
      )!;
      emit(DmBlockState.success(data.withError(error)));
      return;
    }
    emit(DmBlockState.success(data.copyWith(isBlocked: event.blocked)));
  }
}
