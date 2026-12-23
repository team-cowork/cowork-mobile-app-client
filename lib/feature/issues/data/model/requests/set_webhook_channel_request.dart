import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_webhook_channel_request.freezed.dart';
part 'set_webhook_channel_request.g.dart';

/// `PUT /projects/{projectId}/github-repos/{repoId}/webhook-channel` 요청 본문.
/// 서버는 이 프로젝트에 속한 채널만 받는다.
@Freezed(fromJson: false, toJson: true)
abstract class SetWebhookChannelRequest with _$SetWebhookChannelRequest {
  const factory SetWebhookChannelRequest({required int channelId}) =
      _SetWebhookChannelRequest;
}
