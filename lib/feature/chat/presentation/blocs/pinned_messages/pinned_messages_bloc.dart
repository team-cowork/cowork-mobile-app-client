import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/domain/profile_entity.dart';
import '../../../../../shared/utils/chat_author.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/chat_message_mapping.dart';
import '../../../data/repositories/message_repository.dart';
import '../../../domain/chat_message.dart';

part 'pinned_messages_event.dart';
part 'pinned_messages_state.dart';

/// 채널의 고정된 메시지 화면 상태를 관리하는 Bloc.
///
/// 서버가 최신순으로 100개까지 준다. 작성자 이름을 못 읽어도 메시지는 보여 준다.
class PinnedMessagesBloc
    extends Bloc<PinnedMessagesEvent, PinnedMessagesState> {
  PinnedMessagesBloc({
    required this.channelId,
    required MessageRepository messageRepository,
    required ProfileRepository profileRepository,
    DateTime Function() now = DateTime.now,
  }) : _messageRepository = messageRepository,
       _profileRepository = profileRepository,
       _now = now,
       super(const PinnedMessagesState.initial()) {
    on<PinnedMessagesRequested>(_onLoad);
  }

  final int channelId;
  final MessageRepository _messageRepository;
  final ProfileRepository _profileRepository;
  final DateTime Function() _now;

  Future<void> _onLoad(
    PinnedMessagesRequested event,
    Emitter<PinnedMessagesState> emit,
  ) async {
    emit(const PinnedMessagesState.loading());
    try {
      final pins = await _messageRepository.fetchPinnedMessages(channelId);
      final authors = await _fetchAuthors({
        for (final message in pins)
          if (message.personId case final id?) id,
      });
      final now = _now();
      emit(
        PinnedMessagesState.success([
          for (final message in pins)
            chatMessageOf(message, messageAuthorOf(message, authors), now: now),
        ]),
      );
    } catch (e, s) {
      Logger.e('고정 메시지 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      emit(PinnedMessagesState.failure(failureMessageOf(e)));
    }
  }

  /// 작성자 id → 표시 이름. 못 읽으면 빈 맵이라 작성자가 `알 수 없음` 으로 보인다.
  Future<Map<int, ProfileEntity>> _fetchAuthors(Set<int> ids) async {
    if (ids.isEmpty) return const {};
    try {
      return {
        for (final user in await _profileRepository.fetchDisplayNames(ids))
          user.id: chatAuthorOf(user.id, user.displayName),
      };
    } catch (e, s) {
      Logger.e('고정 메시지 작성자 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return const {};
    }
  }
}
