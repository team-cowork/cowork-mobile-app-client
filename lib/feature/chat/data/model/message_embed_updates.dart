import 'message_socket_event.dart';
import 'responses/embed_response.dart';
import 'responses/message_response.dart';

/// 메시지 목록을 읽는 동안 온 `message:embeds:updated` 를 받은 목록에 덧씌운다.
///
/// 서버는 미리보기를 저장한 뒤 이벤트를 보낸다. 그 전에 읽기 시작한 응답에는 미리보기가
/// 없어, 이벤트를 화면 목록에 먼저 반영해도 응답으로 목록을 바꾸면 사라진다. 읽는 동안 온
/// 이벤트만 기억해 두었다가 그 응답에 붙인다.
class MessageEmbedUpdates {
  /// 진행 중인 읽기마다 그동안 온 미리보기(메시지 id 별).
  final _loads = <Map<String, List<EmbedResponse>>>[];

  /// 소켓으로 온 갱신을 진행 중인 읽기 모두에 적어 둔다.
  void record(MessageEmbedsUpdated update) {
    for (final updates in _loads) {
      updates[update.messageId] = update.embeds;
    }
  }

  /// [fetch] 로 메시지를 읽고, 읽는 동안 온 미리보기를 붙여 돌려준다.
  Future<List<MessageResponse>> load(
    Future<List<MessageResponse>> Function() fetch,
  ) async {
    final updates = <String, List<EmbedResponse>>{};
    _loads.add(updates);
    try {
      final messages = await fetch();
      if (updates.isEmpty) return messages;
      return [
        for (final message in messages)
          if (updates[message.id] case final embeds?)
            message.copyWith(embeds: embeds)
          else
            message,
      ];
    } finally {
      _loads.remove(updates);
    }
  }
}
