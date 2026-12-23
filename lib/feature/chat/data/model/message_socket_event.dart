import 'package:json_annotation/json_annotation.dart';

import '../../../../core/network/chat_socket.dart';
import '../../../channel/data/model/responses/thread_response.dart';
import 'responses/embed_response.dart';
import 'responses/message_response.dart';

/// 채널 대화 화면이 반영할 소켓 이벤트.
sealed class MessageSocketEvent {
  const MessageSocketEvent();

  /// 대화와 관계없는 이벤트이거나 형식이 맞지 않으면 null.
  static MessageSocketEvent? from(SocketEvent event) {
    final data = event.data;
    return switch (event.name) {
      'message' => _received(data),
      'message:edited'
          when data['messageId'] is String && data['content'] is String =>
        MessageEdited(
          messageId: data['messageId'] as String,
          content: data['content'] as String,
        ),
      'message:deleted' when data['messageId'] is String => MessageDeleted(
        data['messageId'] as String,
      ),
      'message:embeds:updated' => _embeds(data),
      'message:reaction:added' => _reaction(data, added: true),
      'message:reaction:removed' => _reaction(data, added: false),
      'message:pinned' => _pin(data, pinned: true),
      'message:unpinned' => _pin(data, pinned: false),
      'thread:created' || 'thread:updated' => _thread(data),
      'thread:rejected' => _threadRejected(data),
      'channel:deleted' when data['channelId'] is int => ChannelAccessLost(
        channelId: data['channelId'] as int,
        reason: ChannelAccessLostReason.deleted,
      ),
      'channel:access:revoked' when data['channelId'] is int =>
        ChannelAccessLost(
          channelId: data['channelId'] as int,
          reason: ChannelAccessLostReason.revoked,
        ),
      'team:access:revoked' when data['teamId'] is int => ChannelAccessLost(
        teamId: data['teamId'] as int,
        reason: ChannelAccessLostReason.leftTeam,
      ),
      _ => null,
    };
  }

  static MessageReceived? _received(Map<String, dynamic> data) {
    try {
      return MessageReceived(MessageResponse.fromJson(data));
    } on CheckedFromJsonException {
      return null;
    }
  }

  static MessageEmbedsUpdated? _embeds(Map<String, dynamic> data) {
    if (data case {
      'messageId': final String messageId,
      'embeds': final List<dynamic> embeds,
    }) {
      return MessageEmbedsUpdated(
        messageId: messageId,
        embeds: embedsFromJson(embeds),
      );
    }
    return null;
  }

  static ReactionChanged? _reaction(
    Map<String, dynamic> data, {
    required bool added,
  }) => switch (data) {
    {
      'messageId': final String messageId,
      'channelId': final int channelId,
      'emoji': final String emoji,
      'userId': final int userId,
      'count': final int count,
    } =>
      ReactionChanged(
        messageId: messageId,
        channelId: channelId,
        emoji: emoji,
        userId: userId,
        count: count,
        added: added,
      ),
    _ => null,
  };

  static PinChanged? _pin(
    Map<String, dynamic> data, {
    required bool pinned,
  }) => switch (data) {
    {'messageId': final String messageId, 'channelId': final int channelId} =>
      PinChanged(messageId: messageId, channelId: channelId, pinned: pinned),
    _ => null,
  };

  static ThreadChanged? _thread(Map<String, dynamic> data) => switch (data) {
    {
      'id': final int id,
      'channelId': final int channelId,
      'name': final String name,
      'parentMessageId': final String parentMessageId,
      'isArchived': final bool isArchived,
    } =>
      ThreadChanged(
        ThreadResponse(
          id: id,
          channelId: channelId,
          name: name,
          parentMessageId: parentMessageId,
          isArchived: isArchived,
        ),
      ),
    _ => null,
  };

  static ThreadRejected? _threadRejected(Map<String, dynamic> data) =>
      switch (data) {
        {
          'id': final int id,
          'channelId': final int channelId,
          'parentMessageId': final String parentMessageId,
        } =>
          ThreadRejected(
            id: id,
            channelId: channelId,
            parentMessageId: parentMessageId,
          ),
        _ => null,
      };
}

/// 새 메시지가 저장됐다. (`message`)
final class MessageReceived extends MessageSocketEvent {
  const MessageReceived(this.message);

  final MessageResponse message;
}

/// 메시지 내용이 바뀌었다. (`message:edited`)
///
/// payload 에 채널 id 가 없다. 채널 방에 들어가 있을 때만 오므로 id 로만 찾는다.
final class MessageEdited extends MessageSocketEvent {
  const MessageEdited({required this.messageId, required this.content});

  final String messageId;
  final String content;
}

/// 메시지 링크 미리보기가 바뀌었다. (`message:embeds:updated`)
///
/// 서버가 메시지를 저장한 뒤(또는 링크가 바뀌게 고친 뒤) 링크를 읽어 보낸다. [embeds]
/// 는 그 메시지의 미리보기 전체이고, 비어 있으면 미리보기를 지운다. payload 에 채널
/// id 가 없어 id 로만 찾는다.
final class MessageEmbedsUpdated extends MessageSocketEvent {
  const MessageEmbedsUpdated({required this.messageId, required this.embeds});

  final String messageId;
  final List<EmbedResponse> embeds;
}

/// 메시지가 지워졌다. (`message:deleted`)
final class MessageDeleted extends MessageSocketEvent {
  const MessageDeleted(this.messageId);

  final String messageId;
}

/// 누군가 메시지에 반응을 달거나 뗐다. (`message:reaction:added` /
/// `message:reaction:removed`)
///
/// 채널 방(`chat:{channelId}`)으로 온다. 여러 채널 방에 들어가 있을 수 있어
/// [channelId] 로 거른다. [count] 는 바뀐 뒤 그 이모지의 전체 반응 수다.
final class ReactionChanged extends MessageSocketEvent {
  const ReactionChanged({
    required this.messageId,
    required this.channelId,
    required this.emoji,
    required this.userId,
    required this.count,
    required this.added,
  });

  final String messageId;
  final int channelId;
  final String emoji;

  /// 반응을 달거나 뗀 사람.
  final int userId;
  final int count;

  /// 달았으면 true, 뗐으면 false.
  final bool added;
}

/// 메시지를 고정하거나 풀었다. (`message:pinned` / `message:unpinned`)
///
/// 채널 방으로 오고, [channelId] 로 거른다.
final class PinChanged extends MessageSocketEvent {
  const PinChanged({
    required this.messageId,
    required this.channelId,
    required this.pinned,
  });

  final String messageId;
  final int channelId;
  final bool pinned;
}

/// 스레드가 확정됐거나 이름·보관 여부가 바뀌었다. (`thread:created` /
/// `thread:updated`)
///
/// 채널을 읽을 수 있는 사람에게 온다. 서버는 만든 스레드를 바로 확정하지 않고, 부모
/// 메시지를 확인한 뒤 확정되면 `thread:created` 를 보낸다. 받는 쪽은 둘을 똑같이
/// 반영한다.
final class ThreadChanged extends MessageSocketEvent {
  const ThreadChanged(this.thread);

  final ThreadResponse thread;
}

/// 만든 스레드가 거부돼 지워졌다. (`thread:rejected`)
///
/// 부모 메시지가 그 채널에 없거나 답글이면 거부된다. 스레드를 만든 사람에게만 온다.
final class ThreadRejected extends MessageSocketEvent {
  const ThreadRejected({
    required this.id,
    required this.channelId,
    required this.parentMessageId,
  });

  final int id;
  final int channelId;
  final String parentMessageId;
}

enum ChannelAccessLostReason { deleted, revoked, leftTeam }

/// 채널을 더 볼 수 없게 됐다. (`channel:deleted` / `channel:access:revoked` /
/// `team:access:revoked`)
///
/// 채널 이벤트는 [channelId], 팀 이벤트는 [teamId] 만 있다. 받는 쪽이 보고 있는
/// 채널·팀과 맞는지 본다.
final class ChannelAccessLost extends MessageSocketEvent {
  const ChannelAccessLost({this.channelId, this.teamId, required this.reason});

  final int? channelId;
  final int? teamId;
  final ChannelAccessLostReason reason;
}
