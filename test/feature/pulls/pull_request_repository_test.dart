import 'package:cowork_app/feature/issues/domain/issue_target.dart';
import 'package:cowork_app/feature/pulls/data/model/pull_request_mapping.dart';
import 'package:cowork_app/feature/pulls/domain/enums/pull_file_status.dart';
import 'package:cowork_app/feature/pulls/domain/enums/pull_review_decision.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pull_test_server.dart';

const _target = IssueTarget(projectId: 1, repoId: 7, label: '개발 · backend');
const _repo = FakePullServer.repo;

void main() {
  test('열린 PR 을 리뷰 중과 초안으로 나눠 읽는다', () async {
    final server = FakePullServer();

    final board = await pullRepositoryOf(server).fetchBoard(_target);

    expect(board.inReview.map((p) => p.number), [12, 10]);
    expect(board.draft.single.draft, isTrue);
    expect(board.inReview.first.labels, ['기능']);
    expect(server.calls, ['GET $_repo']);
  });

  test('상세와 바뀐 파일을 PR 경로로 읽는다', () async {
    final server = FakePullServer();
    final repository = pullRepositoryOf(server);

    final detail = await repository.fetchPull(_target, 12);
    final files = await repository.fetchFiles(_target, 12);

    expect(detail.headRef, 'feat/login');
    expect(detail.mergeable, isTrue);
    expect(files.map((f) => f.filename), [
      'lib/feature/auth/login_view.dart',
      'assets/logo.png',
    ]);
    expect(files.last.patch, isNull);
    expect(server.calls, ['GET $_repo/12', 'GET $_repo/12/files']);
  });

  test('승인·머지·닫기는 본문 없이 PR 동작 경로로 보낸다', () async {
    final server = FakePullServer();
    final repository = pullRepositoryOf(server);

    await repository.approve(_target, 12);
    await repository.merge(_target, 12);
    await repository.close(_target, 12);

    expect(server.calls, [
      'POST $_repo/12/approve',
      'POST $_repo/12/merge',
      'POST $_repo/12/close',
    ]);
  });

  group('변환', () {
    test('상세의 상태와 리뷰 결정을 화면 값으로 바꾼다', () async {
      final server = FakePullServer()
        ..detail = detailJson(
          12,
          state: 'closed',
          mergeable: null,
          reviewDecision: 'CHANGES_REQUESTED',
          body: null,
        );

      final detail = pullRequestDetailOf(
        await pullRepositoryOf(server).fetchPull(_target, 12),
      );

      expect(detail.isOpen, isFalse);
      expect(detail.mergeable, isNull);
      expect(detail.reviewDecision, PullReviewDecision.changesRequested);
      expect(detail.body, '');
    });

    test('모르는 리뷰 결정은 없는 것으로 본다', () async {
      final server = FakePullServer()
        ..detail = detailJson(12, reviewDecision: 'REVIEW_REQUIRED');

      final detail = pullRequestDetailOf(
        await pullRepositoryOf(server).fetchPull(_target, 12),
      );

      expect(detail.reviewDecision, isNull);
    });

    test('파일 상태를 고르고, 모르는 상태와 빈 patch 를 다룬다', () async {
      final server = FakePullServer()
        ..files = [
          for (final status in ['added', 'removed', 'renamed', 'copied'])
            {
              'filename': '$status.txt',
              'status': status,
              'additions': 1,
              'deletions': 0,
              'patch': '',
            },
        ];

      final files = [
        for (final file in await pullRepositoryOf(
          server,
        ).fetchFiles(_target, 12))
          pullRequestFileOf(file),
      ];

      expect(files.map((f) => f.status), [
        PullFileStatus.added,
        PullFileStatus.removed,
        PullFileStatus.renamed,
        PullFileStatus.other,
      ]);
      expect(files.every((f) => f.patch == null), isTrue);
    });
  });
}
