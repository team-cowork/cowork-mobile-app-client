import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_webhook_request.freezed.dart';
part 'update_webhook_request.g.dart';

/// `PATCH /channels/{channelId}/webhooks/{webhookId}` 요청 본문.
///
/// 서버는 보낸 필드만 바꾼다. 안 보낸(null) 필드는 본문에서 뺀다. `avatarUrl` 은
/// null 로 보내면 아바타를 지우는 뜻이라 아예 두지 않는다. 보안 모드는 전용 API 로 바꾼다.
@Freezed(fromJson: false, toJson: true)
abstract class UpdateWebhookRequest with _$UpdateWebhookRequest {
  @JsonSerializable(includeIfNull: false)
  const factory UpdateWebhookRequest({String? name, bool? isActive}) =
      _UpdateWebhookRequest;
}
