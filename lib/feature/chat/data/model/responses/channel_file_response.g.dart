// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_file_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChannelFileResponse _$ChannelFileResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_ChannelFileResponse', json, ($checkedConvert) {
      final val = _ChannelFileResponse(
        fileId: $checkedConvert('fileId', (v) => v as String),
        messageId: $checkedConvert('messageId', (v) => v as String),
        attachmentIndex: $checkedConvert(
          'attachmentIndex',
          (v) => (v as num).toInt(),
        ),
        fileName: $checkedConvert('fileName', (v) => v as String? ?? ''),
        fileSize: $checkedConvert('fileSize', (v) => (v as num?)?.toInt() ?? 0),
        mimeType: $checkedConvert('mimeType', (v) => v as String? ?? ''),
        spoiler: $checkedConvert('spoiler', (v) => v as bool? ?? false),
        uploaderId: $checkedConvert('uploaderId', (v) => (v as num).toInt()),
        uploaderName: $checkedConvert(
          'uploaderName',
          (v) => v as String? ?? '',
        ),
        uploadedAt: $checkedConvert(
          'uploadedAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ChannelFileResponseToJson(
  _ChannelFileResponse instance,
) => <String, dynamic>{
  'fileId': instance.fileId,
  'messageId': instance.messageId,
  'attachmentIndex': instance.attachmentIndex,
  'fileName': instance.fileName,
  'fileSize': instance.fileSize,
  'mimeType': instance.mimeType,
  'spoiler': instance.spoiler,
  'uploaderId': instance.uploaderId,
  'uploaderName': instance.uploaderName,
  'uploadedAt': instance.uploadedAt.toIso8601String(),
};
