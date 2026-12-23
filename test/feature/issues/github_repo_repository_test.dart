import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'github_repo_test_server.dart';

void main() {
  group('프로젝트 저장소', () {
    test('내 프로젝트를 팀 id 와 함께 읽는다', () async {
      final server = FakeGithubRepoServer();

      final projects = await githubRepoRepositoryOf(server).fetchMyProjects();

      expect(projects.single.id, 1);
      expect(projects.single.teamId, 1);
      expect(projects.single.name, '개발');
    });

    test('연결된 저장소를 알림 채널과 함께 읽는다', () async {
      final server = FakeGithubRepoServer();

      final repos = await githubRepoRepositoryOf(server).fetchLinkedRepos(1);

      expect(repos.single.id, 7);
      expect(repos.single.githubWebhookChannelId, 11);
    });

    test('팀 조직 저장소를 읽는다', () async {
      final server = FakeGithubRepoServer();

      final repos = await githubRepoRepositoryOf(server).fetchInstalledRepos(1);

      expect(repos!.map((r) => r.fullName), [
        'org/backend',
        'org/frontend',
        'org/infra',
      ]);
      expect(repos.last.isPrivate, isTrue);
      expect(repos.first.htmlUrl, 'https://github.com/org/backend');
    });

    test('팀에 GitHub App 이 없으면(400) null 이다', () async {
      final server = FakeGithubRepoServer()..installed = null;

      expect(
        await githubRepoRepositoryOf(server).fetchInstalledRepos(1),
        isNull,
      );
    });

    test('조직 저장소 조회의 다른 실패는 그대로 던진다', () async {
      final server = FakeGithubRepoServer()
        ..failing.add('GET /project/projects/1/github/repos')
        ..statusCode = 502;

      await expectLater(
        githubRepoRepositoryOf(server).fetchInstalledRepos(1),
        throwsA(isA<DioException>()),
      );
    });

    test('저장소 주소를 보내 연결한다', () async {
      final server = FakeGithubRepoServer();

      final linked = await githubRepoRepositoryOf(
        server,
      ).connect(1, 'https://github.com/org/frontend');

      expect(server.bodies['POST /project/projects/1/github-repos'], {
        'githubRepoUrl': 'https://github.com/org/frontend',
      });
      expect(linked.id, 8);
      expect(linked.githubWebhookChannelId, isNull);
    });

    test('연결 해제와 알림 채널 변경은 연결 id 경로로 보낸다', () async {
      final server = FakeGithubRepoServer();
      final repository = githubRepoRepositoryOf(server);

      final set = await repository.setWebhookChannel(1, 7, 10);
      final cleared = await repository.clearWebhookChannel(1, 7);
      await repository.disconnect(1, 7);

      expect(set.githubWebhookChannelId, 10);
      expect(cleared.githubWebhookChannelId, isNull);
      expect(
        server.bodies['PUT /project/projects/1/github-repos/7/webhook-channel'],
        {'channelId': 10},
      );
      expect(server.calls, [
        'PUT /project/projects/1/github-repos/7/webhook-channel',
        'DELETE /project/projects/1/github-repos/7/webhook-channel',
        'DELETE /project/projects/1/github-repos/7',
      ]);
    });
  });

  group('팀 GitHub App', () {
    test('설치 페이지 주소를 받는다', () async {
      final server = FakeGithubRepoServer();

      final url = await teamGithubRepositoryOf(server).fetchInstallUrl(1);

      expect(url, Uri.parse(FakeGithubRepoServer.installUrl));
    });

    test('연동을 끊는다', () async {
      final server = FakeGithubRepoServer();

      await teamGithubRepositoryOf(server).disconnect(1);

      expect(server.calls, ['DELETE /team/teams/1/github-installation']);
    });
  });
}
