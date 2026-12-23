import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel_file_response.freezed.dart';
part 'channel_file_response.g.dart';

/// 파일 공유 채널에 올라온 파일 하나. `GET /chat/channels/{channelId}/files` 의
/// `files` 항목이다. 화면에서 쓰는 필드만 옮긴다.
@freezed
abstract class ChannelFileResponse with _$ChannelFileResponse {
  @JsonSerializable(checked: true)
  const factory ChannelFileResponse({
    /// 지울 때(`DELETE /files/{fileId}`) 쓰는 id.
    required String fileId,

    /// 파일이 붙은 메시지. 받을 주소는 이 메시지와 [attachmentIndex] 로 받는다.
    required String messageId,

    /// 메시지 안에서 몇 번째 첨부인지.
    required int attachmentIndex,
    @Default('') String fileName,

    /// 바이트 단위.
    @Default(0) int fileSize,
    @Default('') String mimeType,

    /// 스포일러로 가린 파일인지.
    @Default(false) bool spoiler,
    required int uploaderId,

    /// 서버가 찾지 못하면 올린 사람 id 를 글자로 준다.
    @Default('') String uploaderName,
    required DateTime uploadedAt,
  }) = _ChannelFileResponse;

  factory ChannelFileResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelFileResponseFromJson(json);
}
