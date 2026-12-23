import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/issues/data/repositories/github_repo_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_github_repository.dart';
import 'package:dio/dio.dart';

/// 저장소 연결 테스트용 가짜 게이트웨이. 서비스 prefix(`/project`, `/channel`, `/team`)로
/// 요청을 가른다. 프로젝트 1(팀 1)에 저장소 7 이 연결돼 있고, 팀 GitHub 조직에 저장소
/// 셋이 있다. 받은 요청을 `METHOD 경로` 로 적어 둔다. 모르는 경로는 404 로 답한다.
class FakeGithubRepoServer implements HttpClientAdapter {
  List<Map<String, dynamic>> projects = [
    {'id': 1, 'teamId': 1, 'name': '개발'},
  ];

  /// 프로젝트 1 에 연결된 저장소.
  List<Map<String, dynamic>> linked = [
    {
      'id': 7,
      'githubRepoUrl': 'https://github.com/org/backend',
      'githubWebhookChannelId': 11,
    },
  ];

  /// 팀 GitHub 조직의 저장소. null 이면 팀에 App 이 없어 400 을 준다.
  List<Map<String, dynamic>>? installed = [
    installedJson('org/backend'),
    installedJson('org/frontend'),
    installedJson('org/infra', isPrivate: true),
  ];

  /// 팀 1 의 채널. 프로젝트 1 채널 둘과 프로젝트 없는 채널 하나.
  List<Map<String, dynamic>> channels = [
    {'id': 10, 'name': '일반', 'viewType': 'TEXT', 'projectId': 1},
    {'id': 11, 'name': 'github', 'viewType': 'WEBHOOK', 'projectId': 1},
    {'id': 12, 'name': '잡담', 'viewType': 'TEXT'},
  ];

  final calls = <String>[];
  final bodies = <String, Map<String, dynamic>>{};

  /// 이 요청들에는 [statusCode] 실패를 돌려준다.
  final failing = <String>{};
  int statusCode = 500;
  String failMessage = '서버 오류';

  static const installUrl =
      'https://github.com/apps/cowork/installations/new?state=signed';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst('/api', '');
    final call = '${options.method} $path';
    calls.add(call);
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((c) => c).toList();
      if (bytes.isNotEmpty) {
        bodies[call] = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      }
    }
    if (failing.contains(call)) {
      return _json({'message': failMessage}, statusCode);
    }

    const repos = '/project/projects/1/github-repos';
    switch (call) {
      case 'GET /project/projects/me':
        return _ok({'content': projects});
      case 'GET $repos':
        return _ok(linked);
      case 'GET /project/projects/1/github/repos':
        final installed = this.installed;
        return installed == null
            ? _json({'message': '팀이 GitHub 조직에 연결되어 있지 않습니다.'}, 400)
            : _ok(installed);
      case 'POST $repos':
        final link = {
          'id': 8,
          'githubRepoUrl': bodies[call]!['githubRepoUrl'],
          'githubWebhookChannelId': null,
        };
        linked = [...linked, link];
        return _json({'code': 201, 'data': link}, 201);
      case 'DELETE $repos/7':
        linked = [];
        return ResponseBody.fromString('', 204);
      case 'PUT $repos/7/webhook-channel':
        return _ok({
          ...linked.first,
          'githubWebhookChannelId': bodies[call]!['channelId'],
        });
      case 'DELETE $repos/7/webhook-channel':
        return _ok({...linked.first, 'githubWebhookChannelId': null});
      case 'GET /channel/teams/1/channels':
        return _ok(channels);
      case 'GET /team/teams/1/github/install-url':
        return _ok({'installUrl': installUrl});
      case 'DELETE /team/teams/1/github-installation':
        return ResponseBody.fromString('', 204);
    }
    return _json({'message': '없는 경로: $path'}, 404);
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

/// 팀 GitHub 조직 저장소 하나.
Map<String, dynamic> installedJson(String fullName, {bool isPrivate = false}) =>
    {
      'name': fullName.split('/').last,
      'fullName': fullName,
      'private': isPrivate,
      'htmlUrl': 'https://github.com/$fullName',
    };

Dio _dioOf(FakeGithubRepoServer server, String service) => Dio(
  BaseOptions(
    baseUrl: 'https://example.test/api/$service',
    contentType: Headers.jsonContentType,
    responseType: ResponseType.plain,
  ),
)..httpClientAdapter = server;

GithubRepoRepository githubRepoRepositoryOf(FakeGithubRepoServer server) =>
    GithubRepoRepository.withDio(_dioOf(server, 'project'));

ChannelRepository channelRepositoryOfGithubServer(
  FakeGithubRepoServer server,
) => ChannelRepository.withDio(_dioOf(server, 'channel'));

TeamGithubRepository teamGithubRepositoryOf(FakeGithubRepoServer server) =>
    TeamGithubRepository.withDio(_dioOf(server, 'team'));
