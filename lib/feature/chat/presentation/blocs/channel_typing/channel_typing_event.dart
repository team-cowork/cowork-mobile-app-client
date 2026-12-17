part of 'channel_typing_bloc.dart';

sealed class ChannelTypingEvent extends Equatable {
  const ChannelTypingEvent();

  /// 입력창 글이 바뀌었다. 비었으면(보내서 비운 것 포함) 입력을 멈춘 것으로 본다.
  const factory ChannelTypingEvent.textChanged(String text) =
      ChannelTypingTextChanged;

  @override
  List<Object?> get props => [];
}

final class ChannelTypingTextChanged extends ChannelTypingEvent {
  const ChannelTypingTextChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// 소켓으로 누군가의 입력 상태가 왔다. Bloc 이 스스로 넣는다.
final class _ChannelTypingReceived extends ChannelTypingEvent {
  const _ChannelTypingReceived(this.event);

  final TypingSocketEvent event;

  @override
  List<Object?> get props => [event];
}

/// [userId] 의 입력 중 알림이 [ChannelTypingBloc.expireAfter] 동안 다시 오지 않았다.
/// Bloc 이 스스로 넣는다.
final class _ChannelTypingExpired extends ChannelTypingEvent {
  const _ChannelTypingExpired(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}

/// 내가 [ChannelTypingBloc.idleTimeout] 동안 입력하지 않았다. Bloc 이 스스로 넣는다.
final class _ChannelTypingIdle extends ChannelTypingEvent {
  const _ChannelTypingIdle();
}

/// 입력 중인 사람의 이름을 받아 왔다. Bloc 이 스스로 넣는다.
final class _ChannelTypingNamesResolved extends ChannelTypingEvent {
  const _ChannelTypingNamesResolved(this.names);

  /// 사용자 id 별 표시 이름.
  final Map<int, String> names;

  @override
  List<Object?> get props => [names];
}
