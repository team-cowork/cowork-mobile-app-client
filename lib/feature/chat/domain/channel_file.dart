import 'package:equatable/equatable.dart';

/// 파일 공유 채널에 올라온 파일 하나.
class ChannelFile extends Equatable {
  const ChannelFile({
    required this.id,
    required this.messageId,
    required this.attachmentIndex,
    required this.name,
    required this.size,
    required this.mimeType,
    required this.uploaderName,
    required this.uploadedAt,
    this.spoiler = false,
    this.deletable = false,
  });

  /// 지울 때 쓰는 id.
  final String id;

  /// 파일이 붙은 메시지. 같은 메시지로 올린 파일은 지울 때 함께 지워진다.
  final String messageId;

  /// 메시지 안에서 몇 번째 첨부인지. 받을 주소를 얻을 때 쓴다.
  final int attachmentIndex;
  final String name;

  /// 바이트 단위.
  final int size;
  final String mimeType;
  final String uploaderName;

  /// 올린 때. `오늘 14:05` 처럼 화면에 그대로 보일 글자다.
  final String uploadedAt;

  /// 스포일러로 가린 파일인지.
  final bool spoiler;

  /// 내가 올린 파일이라 지울 수 있는지.
  final bool deletable;

  @override
  List<Object?> get props => [
    id,
    messageId,
    attachmentIndex,
    name,
    size,
    mimeType,
    uploaderName,
    uploadedAt,
    spoiler,
    deletable,
  ];
}
