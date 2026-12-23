import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/webhook.dart';

part 'webhook_response.freezed.dart';
part 'webhook_response.g.dart';

/// `/channels/{channelId}/webhooks` 계열 응답의 웹훅 하나. 화면에서 쓰는 필드만 옮긴다.
@freezed
abstract class WebhookResponse with _$WebhookResponse {
  const WebhookResponse._();

  const factory WebhookResponse({
    /// 관리 요청(수정·삭제)에 쓰는 id. 없으면 fromJson 이 던진다.
    required int id,
    @Default('') String name,
    String? avatarUrl,
    @Default(true) bool isActive,
    @Default(false) bool isSecure,

    /// 서명이 붙은 수신 경로(`/api/chat/...`). 게이트웨이 주소 뒤에 붙이면 실행 URL 이다.
    @Default('') String executionPath,

    /// 보안 모드 비밀키. 생성·보안 모드 켜기 응답에만 있고 조회·수정 응답은 null.
    String? token,
  }) = _WebhookResponse;

  factory WebhookResponse.fromJson(Map<String, dynamic> json) =>
      _$WebhookResponseFromJson(json);

  /// [gateway] 는 게이트웨이 주소. 실행 경로가 `/` 로 시작해 주소의 경로는 버리고
  /// 스킴·호스트만 이어 붙는다.
  Webhook toWebhook(Uri gateway) => Webhook(
    id: id,
    name: name,
    avatarUrl: avatarUrl,
    isActive: isActive,
    isSecure: isSecure,
    url: executionPath.isEmpty ? '' : gateway.resolve(executionPath).toString(),
  );
}
