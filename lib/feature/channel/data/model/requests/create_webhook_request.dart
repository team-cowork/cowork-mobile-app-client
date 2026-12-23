import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_webhook_request.freezed.dart';
part 'create_webhook_request.g.dart';

/// `POST /channels/{channelId}/webhooks` 요청 본문.
///
/// 아바타는 앱에서 고르지 않아 보내지 않는다. 활성 여부는 서버 기본값(켜짐)을 쓴다.
@Freezed(fromJson: false, toJson: true)
abstract class CreateWebhookRequest with _$CreateWebhookRequest {
  const factory CreateWebhookRequest({
    required String name,

    /// 켜면 실행 요청에 `X-Webhook-Secret` 헤더로 비밀키를 실어야 한다.
    required bool isSecure,
  }) = _CreateWebhookRequest;
}
