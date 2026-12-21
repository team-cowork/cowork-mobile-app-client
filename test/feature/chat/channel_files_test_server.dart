import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'channel_message_test_server.dart';

/// 파일 공유 채널(채널 10) 테스트용 가짜 게이트웨이. 파일 목록 조회·삭제를 받고, 나머지
/// 요청은 [FakeMessageGateway] 가 받는다.
class FakeFileShareGateway extends FakeMessageGateway {
  FakeFileShareGateway({super.messages, List<Map<String, dynamic>>? files})
    : files = files ?? [] {
    channel['viewType'] = 'FILE_SHARE';
  }

  /// 채널 10 에 올라온 파일. 서버처럼 최신순이다.
  List<Map<String, dynamic>> files;

  /// 한 페이지에 주는 파일 수.
  int pageSize = 20;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    final path = uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    const filesPath = '/chat/chat/channels/10/files';
    final isList = call == 'GET $filesPath';
    final isDelete =
        options.method == 'DELETE' && path.startsWith('$filesPath/');
    if (!isList && !isDelete) {
      return super.fetch(options, requestStream, cancelFuture);
    }

    calls.add(uri.hasQuery ? '$call?${uri.query}' : call);
    await callGates[call];
    if (call == failing || failingOnce.remove(call)) {
      return _json({'message': '서버 오류'}, 500);
    }
    if (rejections[call] case (final status, final message)) {
      return _json({'message': message}, status);
    }

    if (isList) {
      final before = uri.queryParameters['before'];
      if (before != null) await cursorGates['before'];
      return _ok(_page(before));
    }

    final fileId = Uri.decodeComponent(path.substring(filesPath.length + 1));
    final file = files.where((f) => f['fileId'] == fileId).firstOrNull;
    if (file == null) return _json({'message': '파일(메시지)을 찾을 수 없습니다'}, 404);
    // 서버처럼 파일이 붙은 메시지를 통째로 지운다.
    files = [
      for (final f in files)
        if (f['messageId'] != file['messageId']) f,
    ];
    return _ok({'channelId': 10, 'messageId': file['messageId']});
  }

  Map<String, dynamic> _page(String? before) {
    final start = before == null
        ? 0
        : files.indexWhere((f) => f['fileId'] == before) + 1;
    final page = files.skip(start).take(pageSize).toList();
    final hasMore = start + page.length < files.length;
    return {'files': page, 'nextCursor': hasMore ? page.last['fileId'] : null};
  }

  static ResponseBody _ok(Object data) =>
      _json({'status': 'OK', 'code': 200, 'message': 'OK', 'data': data});

  static ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
}

/// 파일 목록 응답의 파일 하나. id 는 `{messageId}:{attachmentIndex}` 로 만든다.
Map<String, dynamic> fileJson(
  String messageId,
  String fileName, {
  int attachmentIndex = 0,
  int uploaderId = 2,
  String uploaderName = '도윤',
  int fileSize = 2048,
  String mimeType = 'application/pdf',
  bool spoiler = false,
  String uploadedAt = '2026-10-23T05:00:00.000Z',
}) => {
  'fileId': '$messageId:$attachmentIndex',
  'messageId': messageId,
  'fileName': fileName,
  'fileSize': fileSize,
  'attachmentIndex': attachmentIndex,
  'objectKey': 'chat-files/$messageId-$attachmentIndex',
  'mimeType': mimeType,
  'spoiler': spoiler,
  'uploaderId': uploaderId,
  'uploaderName': uploaderName,
  'uploadedAt': uploadedAt,
};

/// 첨부가 붙은 소켓 `message` 이벤트 payload.
Map<String, dynamic> fileMessageJson(
  String id,
  int authorId,
  List<String> names, {
  int channelId = 10,
  String? clientMessageId,
}) => {
  ...messageJson(
    id,
    authorId,
    '',
    channelId: channelId,
    type: 'FILE',
    clientMessageId: clientMessageId,
  ),
  'attachments': [
    for (final name in names)
      {'name': name, 'size': 3, 'mimeType': 'application/pdf'},
  ],
};
