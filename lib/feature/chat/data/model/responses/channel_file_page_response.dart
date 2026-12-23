import 'package:freezed_annotation/freezed_annotation.dart';

import 'channel_file_response.dart';

part 'channel_file_page_response.freezed.dart';
part 'channel_file_page_response.g.dart';

/// `GET /chat/channels/{channelId}/files` 응답. 파일은 최신순이다.
@freezed
abstract class ChannelFilePageResponse with _$ChannelFilePageResponse {
  @JsonSerializable(checked: true)
  const factory ChannelFilePageResponse({
    @Default([]) List<ChannelFileResponse> files,

    /// 다음 페이지를 읽을 때 `before` 로 보낼 값. 마지막 페이지면 null.
    String? nextCursor,
  }) = _ChannelFilePageResponse;

  factory ChannelFilePageResponse.fromJson(Map<String, dynamic> json) =>
      _$ChannelFilePageResponseFromJson(json);
}
