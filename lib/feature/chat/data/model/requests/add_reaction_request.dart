import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_reaction_request.freezed.dart';
part 'add_reaction_request.g.dart';

/// `POST /chat/channels/{channelId}/messages/{messageId}/reactions` 요청 본문.
///
/// [emoji] 는 이모지 하나여야 한다. 서버가 RGI 이모지 하나인지 확인하고 아니면 400.
@Freezed(fromJson: false, toJson: true)
abstract class AddReactionRequest with _$AddReactionRequest {
  @JsonSerializable(createFactory: false)
  const factory AddReactionRequest({required String emoji}) =
      _AddReactionRequest;
}
