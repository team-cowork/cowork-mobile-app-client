part of 'channel_webhooks_bloc.dart';

sealed class ChannelWebhooksEvent extends Equatable {
  const ChannelWebhooksEvent();

  /// 웹훅 목록을 (다시) 읽는다.
  const factory ChannelWebhooksEvent.requested() = ChannelWebhooksRequested;

  /// 화면이 웹훅을 새로 만들었다.
  const factory ChannelWebhooksEvent.added(Webhook webhook) =
      ChannelWebhookAdded;

  /// [webhookId] 웹훅 이름을 [name] 으로 바꾼다.
  const factory ChannelWebhooksEvent.renamed(int webhookId, String name) =
      ChannelWebhookRenamed;

  /// [webhookId] 웹훅을 켜거나 끈다.
  const factory ChannelWebhooksEvent.activeToggled(int webhookId, bool value) =
      ChannelWebhookActiveToggled;

  /// [webhookId] 웹훅 보안 모드를 켜거나 끈다.
  const factory ChannelWebhooksEvent.securityModeToggled(
    int webhookId,
    bool value,
  ) = ChannelWebhookSecurityModeToggled;

  /// [webhookId] 웹훅 실행 URL 을 새로 발급한다.
  const factory ChannelWebhooksEvent.urlRotated(int webhookId) =
      ChannelWebhookUrlRotated;

  /// [webhookId] 웹훅을 지운다.
  const factory ChannelWebhooksEvent.deleted(int webhookId) =
      ChannelWebhookDeleted;

  @override
  List<Object?> get props => [];
}

final class ChannelWebhooksRequested extends ChannelWebhooksEvent {
  const ChannelWebhooksRequested();
}

final class ChannelWebhookAdded extends ChannelWebhooksEvent {
  const ChannelWebhookAdded(this.webhook);

  final Webhook webhook;

  @override
  List<Object?> get props => [webhook];
}

final class ChannelWebhookRenamed extends ChannelWebhooksEvent {
  const ChannelWebhookRenamed(this.webhookId, this.name);

  final int webhookId;
  final String name;

  @override
  List<Object?> get props => [webhookId, name];
}

final class ChannelWebhookActiveToggled extends ChannelWebhooksEvent {
  const ChannelWebhookActiveToggled(this.webhookId, this.value);

  final int webhookId;
  final bool value;

  @override
  List<Object?> get props => [webhookId, value];
}

final class ChannelWebhookSecurityModeToggled extends ChannelWebhooksEvent {
  const ChannelWebhookSecurityModeToggled(this.webhookId, this.value);

  final int webhookId;
  final bool value;

  @override
  List<Object?> get props => [webhookId, value];
}

final class ChannelWebhookUrlRotated extends ChannelWebhooksEvent {
  const ChannelWebhookUrlRotated(this.webhookId);

  final int webhookId;

  @override
  List<Object?> get props => [webhookId];
}

final class ChannelWebhookDeleted extends ChannelWebhooksEvent {
  const ChannelWebhookDeleted(this.webhookId);

  final int webhookId;

  @override
  List<Object?> get props => [webhookId];
}
