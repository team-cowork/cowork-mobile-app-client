import 'package:freezed_annotation/freezed_annotation.dart';

part 'webhook_security_mode_request.freezed.dart';
part 'webhook_security_mode_request.g.dart';

/// `PUT /channels/{channelId}/webhooks/{webhookId}/security-mode` 요청 본문.
@Freezed(fromJson: false, toJson: true)
abstract class WebhookSecurityModeRequest with _$WebhookSecurityModeRequest {
  const factory WebhookSecurityModeRequest({required bool isSecure}) =
      _WebhookSecurityModeRequest;
}
