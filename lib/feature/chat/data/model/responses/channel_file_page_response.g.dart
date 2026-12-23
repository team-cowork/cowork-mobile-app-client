// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_file_page_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelFilePageResponse _$ChannelFilePageResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_ChannelFilePageResponse', json, ($checkedConvert) {
  final val = _ChannelFilePageResponse(
    files: $checkedConvert(
      'files',
      (v) =>
          (v as List<dynamic>?)
              ?.map(
                (e) => ChannelFileResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ChannelFilePageResponseToJson(
  _ChannelFilePageResponse instance,
) => <String, dynamic>{
  'files': instance.files,
  'nextCursor': instance.nextCursor,
};
