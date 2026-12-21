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
