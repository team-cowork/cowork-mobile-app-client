part of 'pinned_messages_bloc.dart';

/// 고정된 메시지 화면 상태. 성공 시 최신순 메시지를 담는다.
typedef PinnedMessagesState = AsyncState<List<ChatMessage>>;
