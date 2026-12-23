import 'package:flutter/material.dart';

import '../../domain/chat_attachment.dart';

/// 첨부파일 형식([mimeType])에 맞는 아이콘.
IconData attachmentIconOf(String mimeType) =>
    switch (mimeType.split('/').first) {
      'image' => Icons.image_outlined,
      'video' => Icons.videocam_outlined,
      'audio' => Icons.audiotrack_outlined,
      _ => Icons.insert_drive_file_outlined,
    };

/// `512 B` / `3.4 KB` / `12.0 MB`.
String fileSizeLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// 한 메시지에 붙은 파일들을 한 줄로. `회의자료.pdf` / `회의자료.pdf 외 2개`.
String attachmentsLabel(List<ChatAttachment> attachments) =>
    switch (attachments) {
      [] => '',
      [final only] => only.name,
      [final first, ...] => '${first.name} 외 ${attachments.length - 1}개',
    };
