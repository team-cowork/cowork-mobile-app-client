import '../../../../core/network/chat_socket.dart';

/// 채널에서 누군가 입력을 시작했거나 멈췄다. (`typing`)
///
/// 서버는 보낸 연결만 빼고 같은 채널의 모든 연결에 보낸다. 내 다른 기기에서 입력해도
/// 오므로, 받는 쪽이 [userId] 가 나인지 본다.
final class TypingSocketEvent {
  const TypingSocketEvent({
    required this.channelId,
    required this.userId,
    required this.isTyping,
  });

  final int channelId;
  final int userId;
  final bool isTyping;

  /// `typing` 이벤트가 아니거나 형식이 맞지 않으면 null.
  static TypingSocketEvent? from(SocketEvent event) {
    final data = event.data;
    return switch ((
      event.name,
      data['channelId'],
      data['userId'],
      data['isTyping'],
    )) {
      ('typing', final int channelId, final int userId, final bool isTyping) =>
        TypingSocketEvent(
          channelId: channelId,
          userId: userId,
          isTyping: isTyping,
        ),
      _ => null,
    };
  }
}
