import 'package:equatable/equatable.dart';

/// 메시지 속 링크의 미리보기 카드 하나.
class ChatEmbed extends Equatable {
  const ChatEmbed({
    required this.url,
    this.siteName,
    this.title,
    this.description,
    this.imageUrl,
    this.color,
  });

  /// 누르면 여는 주소. `http`·`https` 주소만 들어 있다.
  final String url;
  final String? siteName;
  final String? title;
  final String? description;

  /// 대표 이미지 주소. `http`·`https` 주소만 들어 있다.
  final String? imageUrl;

  /// 카드 왼쪽 띠 색(`0xRRGGBB`). 사이트가 정하지 않았으면 null.
  final int? color;

  @override
  List<Object?> get props => [
    url,
    siteName,
    title,
    description,
    imageUrl,
    color,
  ];
}
