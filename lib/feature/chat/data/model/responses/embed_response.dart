import 'package:freezed_annotation/freezed_annotation.dart';

part 'embed_response.freezed.dart';
part 'embed_response.g.dart';

/// 메시지 속 링크의 미리보기 하나. 서버가 메시지를 저장한 뒤 링크를 읽어 붙인다.
///
/// [url] 말고는 모두 없을 수 있다. 하나도 못 읽은 링크는 서버가 아예 넣지 않는다.
@freezed
abstract class EmbedResponse with _$EmbedResponse {
  @JsonSerializable(checked: true)
  const factory EmbedResponse({
    required String url,
    String? siteName,
    String? title,
    String? description,

    /// 사이트가 정한 대표 이미지(`og:image`) 원본 주소.
    String? imageUrl,

    /// 사이트가 정한 대표 색. `#RRGGBB` 꼴이다.
    String? color,
  }) = _EmbedResponse;

  factory EmbedResponse.fromJson(Map<String, dynamic> json) =>
      _$EmbedResponseFromJson(json);
}

/// 미리보기 목록. 미리보기는 꾸밈이라 형식이 틀린 항목만 빼고, 목록이 아니면 빈 목록이다.
/// 하나가 틀려도 메시지나 목록 전체를 버리지 않는다.
List<EmbedResponse> embedsFromJson(Object? json) => [
  if (json is List)
    for (final item in json)
      if (_embedOf(item) case final embed?) embed,
];

EmbedResponse? _embedOf(Object? json) {
  if (json is! Map<String, dynamic>) return null;
  try {
    return EmbedResponse.fromJson(json);
  } on CheckedFromJsonException {
    return null;
  }
}
