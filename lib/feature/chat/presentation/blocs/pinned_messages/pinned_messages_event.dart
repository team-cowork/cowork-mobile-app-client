part of 'pinned_messages_bloc.dart';

sealed class PinnedMessagesEvent extends Equatable {
  const PinnedMessagesEvent();

  /// 고정된 메시지를 불러온다.
  const factory PinnedMessagesEvent.requested() = PinnedMessagesRequested;

  @override
  List<Object?> get props => [];
}

final class PinnedMessagesRequested extends PinnedMessagesEvent {
  const PinnedMessagesRequested();
}
