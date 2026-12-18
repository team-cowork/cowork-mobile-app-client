import 'package:freezed_annotation/freezed_annotation.dart';

part 'reaction_response.freezed.dart';
part 'reaction_response.g.dart';

/// 메시지에 달린 이모지 반응 하나.
///
/// 목록 조회 응답은 `{emoji, count, myReaction}` 이지만, 소켓 `message` payload 는 저장된
/// 꼴 그대로 `{emoji, userIds}` 라 수와 내 반응 여부가 없다. 그때는 [count] 를
/// `userIds` 수로 채우고 [userIds] 를 남겨 둔다. 내 반응 여부는 내 id 를 아는 쪽이
/// `withMyReactions`(`chat_message_mapping.dart`)로 채운다.
@freezed
abstract class ReactionResponse with _$ReactionResponse {
  @JsonSerializable(checked: true)
  const factory ReactionResponse({
    required String emoji,
    @JsonKey(readValue: _readCount) @Default(0) int count,

    /// 내가 이 이모지로 반응했는지.
    @Default(false) bool myReaction,

    /// 반응한 사람 id. 소켓 `message` payload 에만 있고 목록 조회 응답에는 없다.
    List<int>? userIds,
  }) = _ReactionResponse;

  factory ReactionResponse.fromJson(Map<String, dynamic> json) =>
      _$ReactionResponseFromJson(json);
}

Object? _readCount(Map<dynamic, dynamic> json, String key) =>
    json[key] ??
    (json['userIds'] is List ? (json['userIds'] as List).length : null);
