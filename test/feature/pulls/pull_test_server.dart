import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/pulls/data/repositories/pull_request_repository.dart';
import 'package:dio/dio.dart';

/// PR 테스트용 가짜 project 서비스. 프로젝트 1의 저장소 7에 리뷰 중 PR 둘과 초안 하나를
/// 두고, 받은 요청을 `METHOD 경로` 로 적어 둔다. 모르는 경로는 404 로 답한다.
class FakePullServer implements HttpClientAdapter {
  List<Map<String, dynamic>> inReview = [
    pullJson(12, '로그인 화면', labels: ['기능']),
    pullJson(10, '재연결 수정'),
  ];

  List<Map<String, dynamic>> draft = [pullJson(15, '작업 중', draft: true)];

  Map<String, dynamic> detail = detailJson(12);

  List<Map<String, dynamic>> files = [
    {
      'filename': 'lib/feature/auth/login_view.dart',
      'status': 'modified',
      'additions': 10,
      'deletions': 2,
      'patch': '@@ -1,2 +1,3 @@\n-old\n+new\n context',
    },
    {
      'filename': 'assets/logo.png',
      'status': 'added',
      'additions': 0,
      'deletions': 0,
      'patch': null,
    },
  ];

  final calls = <String>[];

  /// 요청 → 실패 상태 코드와 서버 사유.
  final failing = <String, (int, String)>{};

  /// 승인이 들어오면 GitHub 의 리뷰 결정이 바뀌는 것을 흉내 낸다.
  void Function()? onApprove;

  /// 있으면 승인·머지·닫기 답을 이것이 끝날 때까지 미룬다.
  Completer<void>? hold;

  static const repo = '/project/projects/1/github-repos/7/pulls';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    final failure = failing[call];
    if (failure != null) return _json({'message': failure.$2}, failure.$1);

    if (options.method == 'POST') await hold?.future;
    if (call == 'POST $repo/12/approve') onApprove?.call();
    return switch (call) {
      'GET $repo' => _ok({'draft': draft, 'inReview': inReview}),
      'GET $repo/12' => _ok(detail),
      'GET $repo/12/files' => _ok(files),
      'GET $repo/15' => _ok(detailJson(15)),
      'GET $repo/15/files' => _ok(files),
      'POST $repo/12/approve' ||
      'POST $repo/12/merge' ||
      'POST $repo/12/close' => _ok({
        'prNumber': 12,
        'prUrl': 'https://github.com/org/backend/pull/12',
      }),
      _ => _json({'message': '없는 경로: $path'}, 404),
    };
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

/// 서버 PR 요약 하나.
Map<String, dynamic> pullJson(
  int number,
  String title, {
  bool draft = false,
  List<String> labels = const [],
}) => {
  'number': number,
  'title': title,
  'author': 'octocat',
  'state': 'open',
  'draft': draft,
  'merged': false,
  'htmlUrl': 'https://github.com/org/backend/pull/$number',
  'labels': labels,
  'createdAt': '2026-10-23T05:00:00Z',
  'updatedAt': '2026-10-23T05:00:00Z',
};

/// 서버 PR 상세 하나.
Map<String, dynamic> detailJson(
  int number, {
  String state = 'open',
  bool? mergeable = true,
  String? reviewDecision,
  String? body = '로그인 화면을 만든다.',
}) => {
  'number': number,
  'title': '로그인 화면',
  'body': body,
  'author': 'octocat',
  'state': state,
  'mergeable': mergeable,
  'mergeableState': mergeable == false ? 'dirty' : 'clean',
  'reviewDecision': reviewDecision,
  'headRef': 'feat/login',
  'baseRef': 'develop',
  'htmlUrl': 'https://github.com/org/backend/pull/$number',
};

PullRequestRepository pullRepositoryOf(FakePullServer server) =>
    PullRequestRepository.withDio(
      Dio(
        BaseOptions(
          baseUrl: 'https://example.test/api/project',
          contentType: Headers.jsonContentType,
          responseType: ResponseType.plain,
        ),
      )..httpClientAdapter = server,
    );
