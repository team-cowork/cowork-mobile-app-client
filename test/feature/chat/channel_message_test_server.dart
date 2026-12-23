import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/chat/data/repositories/chat_file_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/shared/domain/upload_file.dart';
import 'package:dio/dio.dart';

/// 채널 대화 테스트용 가짜 게이트웨이. 서비스 prefix(`/chat`, `/channel`, `/user`)로
/// 요청을 가르고, 받은 요청을 `METHOD 경로` 로 적어 둔다.
class FakeMessageGateway implements HttpClientAdapter {
  FakeMessageGateway({
    List<Map<String, dynamic>>? messages,
    List<Map<String, dynamic>>? replies,
  }) : messages =
           messages ??
           [messageJson('m2', 2, '두 번째'), messageJson('m1', 3, '첫 번째')],
       replies = replies ?? [];

  /// 채널 10 의 메시지. 서버처럼 최신순이다.
  final List<Map<String, dynamic>> messages;

  /// `GET /channels/10/pins` 로 읽는 고정된 메시지. 서버처럼 최신순이다.
  List<Map<String, dynamic>> pins = [];

  /// `parentMessageId` 로 읽는 스레드 답글. 서버처럼 최신순이다.
  final List<Map<String, dynamic>> replies;

  final users = <int, String>{1: '나', 2: '도윤', 3: '서연', 4: '민재'};

  /// `GET /channels/10/members` 로 읽는 채널 10 의 멤버 id.
  final memberIds = <int>[1, 2, 3];

  /// 채널 10. `PATCH /channels/10` 이 보낸 필드만 덮어쓴다.
  final channel = <String, dynamic>{
    'id': 10,
    'name': '백엔드',
    'description': 'API 논의',
    'viewType': 'TEXT',
    'teamId': 1,
    'isPrivate': false,
  };

  /// 계정 1 의 채널 10 알림 설정. `PUT` 이 통째로 교체한다.
  Map<String, dynamic> notification = {
    'notification': true,
    'notification_level': 'DEFAULT',
    'muted_until': null,
  };

  /// 채널 10 의 확정된 스레드. `PATCH /channels/10/threads` 가 바꾼다.
  ///
  /// 서버처럼 `POST` 로 만든 스레드는 확정 전(`PENDING`)이라 여기에 넣지 않는다.
  /// 확정된 것처럼 보려면 테스트가 직접 넣는다.
  List<Map<String, dynamic>> threads = [];

  /// `GET /teams/1/members` 로 읽는 팀 멤버와 역할.
  List<Map<String, dynamic>> teamMembers = [
    {
      'userId': 1,
      'role': 'OWNER',
      'roles': [
        {'name': 'Backend', 'isDefault': false},
        {'name': 'everyone', 'isDefault': true},
      ],
    },
    {
      'userId': 2,
      'role': 'ADMIN',
      'roles': [
        {'name': 'everyone', 'isDefault': true},
      ],
    },
    {'userId': 3, 'role': 'MEMBER', 'roles': <Map<String, dynamic>>[]},
  ];

  /// 계정 1 이 차단한 사용자 id. 차단·해제 요청이 바꾼다.
  final blockedIds = <int>{};

  /// 사용자 id 별 닉네임. 이름(`users`)이 비어 있을 때 쓴다.
  final nicknames = <int, String>{};

  final calls = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  /// 이 요청에는 500 을 돌려준다.
  String? failing;

  /// 이 요청은 한 번만 500 을 돌려준다.
  final failingOnce = <String>{};

  /// 요청별로 걸어 두면 그 상태 코드와 서버 사유(`message`)로 거절한다.
  final rejections = <String, (int, String)>{};

  /// 걸어 두면 알림 설정 `PUT` 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? notificationGate;

  /// 걸어 두면 메시지 목록 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? listGate;

  /// 걸어 두면 스토리지 PUT 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? uploadGate;

  /// 스토리지에 올린 파일. 업로드 주소 경로(`/upload/tmp-1`)별 바이트.
  final uploads = <String, List<int>>{};

  /// 업로드 주소를 받은 파일. 임시 키별 `filename`·`contentType`·`size`.
  final _presigned = <String, Map<String, dynamic>>{};

  /// 이 커서 파라미터는 모르는 척 무시한다. 아직 배포되지 않은 서버를 흉내 낸다.
  Set<String> ignoredCursors = {};

  /// 요청(`POST /chat/...`)별로 걸어 두면 그 응답을 Future 가 끝날 때까지 붙잡는다.
  final callGates = <String, Future<void>>{};

  /// 커서 이름(`before`, `after`)별로 걸어 두면 그 커서로 온 목록 응답만 붙잡는다.
  final cursorGates = <String, Future<void>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    final path = uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(uri.hasQuery ? '$call?${uri.query}' : call);
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((c) => c).toList();
      if (path.startsWith('/upload/')) {
        // 스토리지에 올린 파일 내용이라 JSON 이 아니다.
        uploads[path] = bytes;
        await uploadGate;
      } else if (bytes.isNotEmpty) {
        bodies[call] = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      }
    }
    if (call.startsWith('PUT ') && call.endsWith('/notification')) {
      await notificationGate;
    }
    await callGates[call];
    if (call == failing || failingOnce.remove(call)) {
      return _json({'message': '서버 오류'}, 500);
    }
    if (rejections[call] case (final status, final message)) {
      return _json({'message': message}, status);
    }

    if (path.startsWith('/chat/chat/block/')) {
      final id = int.parse(path.split('/').last);
      if (options.method == 'POST') blockedIds.add(id);
      if (options.method == 'DELETE') blockedIds.remove(id);
      return ResponseBody.fromString('', 204);
    }

    return switch (call) {
      'GET /chat/chat/block' => _ok(blockedIds.toList()),
      'GET /channel/channels/10' => _ok(channel),
      'PATCH /channel/channels/10' => _ok(channel..addAll(bodies[call]!)),
      'GET /preference/preferences/account/1/channels/10/notification' => _ok(
        notification,
      ),
      'PUT /preference/preferences/account/1/channels/10/notification' => _ok(
        notification = {...bodies[call]!, 'notification': true},
      ),
      'GET /channel/channels/10/threads' => _ok({
        'content': _threadPage(uri.queryParameters),
      }),
      'POST /channel/channels/10/threads' => _ok({
        ...bodies[call]!,
        'id': 5,
        'channelId': 10,
        'isArchived': false,
        'status': 'PENDING',
      }),
      'PATCH /channel/channels/10/threads/5' => _ok(
        threads.single..addAll(bodies[call]!),
      ),
      'GET /team/teams/1/members' => _ok(teamMembers),
      'GET /channel/channels/10/members' => _ok([
        for (final id in memberIds) {'channelId': 10, 'userId': id},
      ]),
      'GET /chat/chat/channels/10/messages' => await _list(uri.queryParameters),
      'POST /chat/chat/channels/10/messages' => _ok({'queued': true}),
      'POST /chat/chat/channels/10/slash-commands' => _ok({'queued': true}),
      'GET /chat/chat/channels/10/pins' => _ok(pins),
      'POST /chat/chat/channels/10/files/presigned-url' => _ok(
        _presign(bodies[call]!),
      ),
      'POST /chat/chat/channels/10/files/confirm' => _ok(
        _confirm(bodies[call]!['objectKey'] as String),
      ),
      'GET /chat/chat/channels/10/messages/m1/attachments/0/download-url' =>
        _ok({'downloadUrl': 'https://files.test/a.pdf'}),
      'GET /chat/chat/channels/10/messages/img1/attachments/0/download-url' =>
        _ok({'downloadUrl': 'https://files.test/img1.png'}),
      'GET /chat/chat/channels/10/messages/img2/attachments/0/download-url' =>
        _ok({'downloadUrl': 'https://files.test/img2.png'}),
      'GET /chat/chat/channels/10/messages/img3/attachments/0/download-url' =>
        _ok({'downloadUrl': 'https://files.test/img3.png'}),
      'GET /chat/chat/channels/10/messages/r1/attachments/0/download-url' =>
        _ok({'downloadUrl': 'https://files.test/reply.pdf'}),
      'GET /user/users/me' => _ok({'id': 1, 'name': '나'}),
      'GET /user/users/batch' => _ok({
        'users': [
          for (final id in uri.queryParameters['ids']!.split(','))
            {
              'id': int.parse(id),
              'name': users[int.parse(id)] ?? '',
              if (nicknames[int.parse(id)] case final nickname?)
                'nickname': nickname,
            },
        ],
      }),
      // 다른 사람 프로필(`GET /users/{id}`). 이름만 싣는다.
      _ when path.startsWith('/user/users/') => _ok({
        'id': int.parse(path.split('/').last),
        'name': users[int.parse(path.split('/').last)] ?? '',
      }),
      _ => ResponseBody.fromString('', 204),
    };
  }

  /// 업로드 주소. 임시 키 `tmp-N` 을 주고, PUT 은 `/upload/tmp-N` 으로 받는다.
  Map<String, dynamic> _presign(Map<String, dynamic> body) {
    final key = 'tmp-${_presigned.length + 1}';
    _presigned[key] = body;
    return {
      'objectKey': key,
      'uploadUrl': 'https://storage.test/upload/$key',
      'expiresInSeconds': 300,
      'headers': {'Content-Type': body['contentType']},
    };
  }

  /// 업로드 확인. 임시 키 `tmp-N` 을 확정 키 `chat-files/N` 으로 바꿔 준다.
  Map<String, dynamic> _confirm(String key) {
    final file = _presigned[key]!;
    return {
      'objectKey': key.replaceFirst('tmp-', 'chat-files/'),
      'name': file['filename'],
      'size': file['size'],
      'mimeType': file['contentType'],
    };
  }

  /// 서버처럼 `page`(0 부터)와 `size` 로 스레드를 나눠 준다. 없으면 전부 준다.
  List<Map<String, dynamic>> _threadPage(Map<String, String> query) {
    final size = int.tryParse(query['size'] ?? '') ?? threads.length;
    final page = int.tryParse(query['page'] ?? '') ?? 0;
    return threads.skip(page * size).take(size).toList();
  }

  /// 서버처럼 `before`, `after`, `around` 커서 중 하나로 최신순 한 페이지를 준다.
  /// `around` 메시지가 없으면 404.
  Future<ResponseBody> _list(Map<String, String> received) async {
    final query = {...received}
      ..removeWhere((key, _) => ignoredCursors.contains(key));
    final around = query['around'];
    if (around != null && _indexOf(around) == -1) {
      return _json({'message': '메시지를 찾을 수 없습니다'}, 404);
    }
    final page = query.containsKey('parentMessageId')
        ? _repliesPage(query['before'])
        : _page(query);
    await listGate;
    for (final cursor in query.keys) {
      await cursorGates[cursor];
    }
    return _ok(page);
  }

  int _indexOf(String id) => messages.indexWhere((m) => m['_id'] == id);

  /// 스레드 답글 한 페이지. `before` 커서만 안다.
  List<Map<String, dynamic>> _repliesPage(String? before) {
    final start = before == null
        ? 0
        : replies.indexWhere((m) => m['_id'] == before) + 1;
    return replies.skip(start).take(MessageRepository.pageSize).toList();
  }

  List<Map<String, dynamic>> _page(Map<String, String> query) {
    const size = MessageRepository.pageSize;
    const half = MessageRepository.aroundHalf;
    if (query['around'] case final around?) {
      // 이후 쪽 half 개, 기준 포함 이전 쪽 half 개.
      final index = _indexOf(around);
      return [
        ...messages.sublist((index - half).clamp(0, index), index),
        ...messages.skip(index).take(half),
      ];
    }
    if (query['after'] case final after?) {
      final index = _indexOf(after);
      return messages.sublist((index - size).clamp(0, index), index);
    }
    final before = query['before'];
    final start = before == null ? 0 : _indexOf(before) + 1;
    return messages.skip(start).take(size).toList();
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

  @override
  void close({bool force = false}) {}
}

/// 서버 메시지 응답 하나. 기본은 채널 10 의 일반 글이다.
Map<String, dynamic> messageJson(
  String id,
  int authorId,
  String content, {
  int channelId = 10,
  String? clientMessageId,
  String? parentMessageId,
  String type = 'TEXT',
  String createdAt = '2026-10-23T05:00:00.000Z',
  bool isPinned = false,
  List<Map<String, dynamic>> reactions = const [],
}) => {
  '_id': id,
  'teamId': 1,
  'channelId': channelId,
  'authorId': authorId,
  'content': content,
  'type': type,
  'parentMessageId': parentMessageId,
  'clientMessageId': clientMessageId,
  'createdAt': createdAt,
  'isPinned': isPinned,
  'reactions': reactions,
};

/// 목록 조회 응답 꼴의 반응 하나.
Map<String, dynamic> reactionJson(
  String emoji,
  int count, {
  bool mine = false,
}) => {'emoji': emoji, 'count': count, 'myReaction': mine};

/// [gateway] 로 [service] 요청을 보내는 dio. 실제와 같은 서비스별 baseUrl 을 쓴다.
Dio messageDio(FakeMessageGateway gateway, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = gateway;

/// [gateway] 로 업로드 주소·확인 요청과 스토리지 PUT 을 보내는 파일 저장소.
ChatFileRepository chatFileRepositoryOf(FakeMessageGateway gateway) =>
    ChatFileRepository.withDio(
      chat: messageDio(gateway, 'chat'),
      uploader: messageDio(gateway, 'chat'),
    );

/// 바이트 [bytes] 를 담은 보낼 파일.
UploadFile uploadFileOf(String name, [List<int> bytes = const [1, 2, 3]]) =>
    (name: name, size: bytes.length, read: () => Stream.value(bytes));

/// 1x1 PNG.
final tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// 임시 주소(`https://files.test/...`)의 파일을 주는 가짜 서버. 받은 요청 주소를 적어 둔다.
class FakeFilesServer implements HttpClientAdapter {
  final requests = <String>[];

  /// true 면 500 으로 응답한다.
  bool failing = false;

  /// 걸어 두면 응답을 이 Future 가 끝날 때까지 붙잡는다.
  Future<void>? gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri.toString());
    await gate;
    if (failing) return ResponseBody.fromString('', 500);
    return ResponseBody.fromBytes(tinyPng, 200);
  }

  @override
  void close({bool force = false}) {}
}

Dio filesDio(FakeFilesServer server) => Dio()..httpClientAdapter = server;
