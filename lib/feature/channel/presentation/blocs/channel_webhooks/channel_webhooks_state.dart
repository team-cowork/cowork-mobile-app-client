part of 'channel_webhooks_bloc.dart';

typedef ChannelWebhooksState = AsyncState<ChannelWebhooksData>;

/// 웹훅 화면이 그리는 데이터.
final class ChannelWebhooksData extends Equatable {
  const ChannelWebhooksData({required this.webhooks, this.busy = const {}});

  /// 서버 순서 그대로의 웹훅.
  final List<Webhook> webhooks;

  /// 요청을 보내고 답을 기다리는 웹훅 id. 그동안 그 웹훅의 조작을 잠근다.
  final Set<int> busy;

  Webhook? webhookOf(int id) =>
      webhooks.where((webhook) => webhook.id == id).firstOrNull;

  @override
  List<Object?> get props => [webhooks, busy];
}

/// 새로 발급된 비밀키. 화면이 한 번만 보여 준다.
typedef WebhookSecret = ({String webhookName, String secret});
