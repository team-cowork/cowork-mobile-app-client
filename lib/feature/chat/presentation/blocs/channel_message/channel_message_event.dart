part of 'channel_message_bloc.dart';

sealed class ChannelMessageEvent extends Equatable {
  const ChannelMessageEvent();

  /// 채널 머리와 최근 메시지를 불러온다.
  const factory ChannelMessageEvent.requested() = ChannelMessageRequested;

  /// 지금 보이는 것보다 이전 메시지를 불러온다.
  const factory ChannelMessageEvent.olderRequested() =
      ChannelMessageOlderRequested;

  /// 지금 보이는 것보다 최근 메시지를 불러온다. 과거 위치에서 열었을 때만 쓴다.
  const factory ChannelMessageEvent.newerRequested() =
      ChannelMessageNewerRequested;

  /// 입력한 메시지를 보낸다. [files] 가 있으면 글과 함께 한 메시지로 보내고, 이때는
  /// 글이 비어도 된다.
  const factory ChannelMessageEvent.sent(
    String text, {
    List<UploadFile> files,
    Completer<bool>? accepted,
  }) = ChannelMessageSent;

  /// 보내지 못한 파일 메시지를 다시 보낸다.
  const factory ChannelMessageEvent.retried(String messageId) =
      ChannelMessageRetried;

  /// 보내지 못한 파일 메시지를 지운다.
  const factory ChannelMessageEvent.discarded(String messageId) =
      ChannelMessageDiscarded;

  /// 내 메시지 내용을 고친다.
  const factory ChannelMessageEvent.edited(String messageId, String text) =
      ChannelMessageEdited;

  /// 내 메시지를 지운다.
  const factory ChannelMessageEvent.deleted(String messageId) =
      ChannelMessageDeleted;

  /// 메시지의 [emoji] 반응을 켜고 끈다. 내가 이미 단 이모지면 떼고, 아니면 단다.
  const factory ChannelMessageEvent.reactionToggled(
    String messageId,
    String emoji,
  ) = ChannelMessageReactionToggled;

  /// 메시지를 고정하거나, 고정된 메시지면 푼다.
  const factory ChannelMessageEvent.pinToggled(String messageId) =
      ChannelMessagePinToggled;

  @override
  List<Object?> get props => [];
}

final class ChannelMessageRequested extends ChannelMessageEvent {
  const ChannelMessageRequested();
}

final class ChannelMessageOlderRequested extends ChannelMessageEvent {
  const ChannelMessageOlderRequested();
}

final class ChannelMessageNewerRequested extends ChannelMessageEvent {
  const ChannelMessageNewerRequested();
}

final class ChannelMessageSent extends ChannelMessageEvent {
  const ChannelMessageSent(this.text, {this.files = const [], this.accepted});

  final String text;
  final List<UploadFile> files;

  /// 보낼 메시지를 대화에 올렸으면 true, 그 전에 멈췄으면(최근 대화로 못 옮김, 내 정보를
  /// 못 읽음 등) false 로 완료된다. 입력창은 보내자마자 비우므로, false 면 글과 파일을
  /// 되돌려 다시 보낼 수 있게 한다. 파일은 다시 고르기 번거롭기 때문이다.
  final Completer<bool>? accepted;

  @override
  List<Object?> get props => [text, files];
}

final class ChannelMessageRetried extends ChannelMessageEvent {
  const ChannelMessageRetried(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

final class ChannelMessageDiscarded extends ChannelMessageEvent {
  const ChannelMessageDiscarded(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

final class ChannelMessageEdited extends ChannelMessageEvent {
  const ChannelMessageEdited(this.messageId, this.text);

  final String messageId;
  final String text;

  @override
  List<Object?> get props => [messageId, text];
}

final class ChannelMessageDeleted extends ChannelMessageEvent {
  const ChannelMessageDeleted(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

final class ChannelMessageReactionToggled extends ChannelMessageEvent {
  const ChannelMessageReactionToggled(this.messageId, this.emoji);

  final String messageId;
  final String emoji;

  @override
  List<Object?> get props => [messageId, emoji];
}

final class ChannelMessagePinToggled extends ChannelMessageEvent {
  const ChannelMessagePinToggled(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

/// 소켓으로 대화에 반영할 이벤트가 왔다. 화면이 아니라 Bloc 이 스스로 넣는다.
final class _ChannelMessageSocketEventReceived extends ChannelMessageEvent {
  const _ChannelMessageSocketEventReceived(this.event);

  final MessageSocketEvent event;

  @override
  List<Object?> get props => [event];
}

/// 이름을 몰랐던 작성자의 이름을 받아 왔다. Bloc 이 스스로 넣는다.
final class _ChannelMessageAuthorsResolved extends ChannelMessageEvent {
  const _ChannelMessageAuthorsResolved(this.authors);

  final List<ProfileEntity> authors;

  @override
  List<Object?> get props => [authors];
}

/// 보낸 메시지가 기다린 시간 안에 소켓으로 오지 않았다. Bloc 이 스스로 넣는다.
final class _ChannelMessageConfirmTimedOut extends ChannelMessageEvent {
  const _ChannelMessageConfirmTimedOut(this.clientMessageId);

  final String clientMessageId;

  @override
  List<Object?> get props => [clientMessageId];
}

/// 소켓이 끊김 복구 없이 다시 붙었다. Bloc 이 스스로 넣는다.
final class _ChannelMessageResynced extends ChannelMessageEvent {
  const _ChannelMessageResynced();
}

/// 앱이 포그라운드로 오거나 떠났다. Bloc 이 스스로 넣는다.
final class _ChannelMessageForegroundChanged extends ChannelMessageEvent {
  const _ChannelMessageForegroundChanged(this.foreground);

  final bool foreground;

  @override
  List<Object?> get props => [foreground];
}

/// 자정이 지났다. `오늘`·`어제` 표기를 다시 만든다. Bloc 이 스스로 넣는다.
final class _ChannelMessageDayChanged extends ChannelMessageEvent {
  const _ChannelMessageDayChanged();
}
