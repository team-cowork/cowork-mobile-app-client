import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../issues/domain/issue_target.dart';
import '../model/responses/pull_request_board_response.dart';
import '../model/responses/pull_request_file_response.dart';
import '../model/responses/pull_request_response.dart';

/// 프로젝트에 연결된 GitHub 저장소의 PR 저장소. project 서비스를 쓴다.
///
/// 승인·머지·닫기는 서버가 GitHub 에 반영한 뒤 답한다. 하지만 목록과 상세의 상태는
/// 웹훅으로 맞추는 서버 사본이라, 요청 직후에 읽으면 아직 열린 PR 로 보일 수 있다.
class PullRequestRepository {
  PullRequestRepository(AuthRepository auth)
    : this.withDio(createAuthedDio(ApiService.project, auth));

  PullRequestRepository.withDio(this._dio);

  final Dio _dio;

  /// 열린 PR. 서버가 최근 100개까지 초안과 리뷰 중으로 나눠 준다.
  Future<PullRequestBoardResponse> fetchBoard(IssueTarget target) async =>
      PullRequestBoardResponse.fromJson(
        unwrapPayload((await _dio.get<String>(_pulls(target))).data ?? ''),
      );

  Future<PullRequestResponse> fetchPull(IssueTarget target, int number) async =>
      PullRequestResponse.fromJson(
        unwrapPayload(
          (await _dio.get<String>('${_pulls(target)}/$number')).data ?? '',
        ),
      );

  Future<List<PullRequestFileResponse>> fetchFiles(
    IssueTarget target,
    int number,
  ) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>('${_pulls(target)}/$number/files')).data ?? '',
    ))
      PullRequestFileResponse.fromJson(json),
  ];

  /// 승인 리뷰를 남긴다. GitHub 에는 GitHub App 봇이 승인한 것으로 남는다.
  Future<void> approve(IssueTarget target, int number) =>
      _dio.post<String>('${_pulls(target)}/$number/approve');

  /// 서버가 squash 로 머지한다. 방식을 고를 수 없다.
  Future<void> merge(IssueTarget target, int number) =>
      _dio.post<String>('${_pulls(target)}/$number/merge');

  /// 머지하지 않고 닫는다.
  Future<void> close(IssueTarget target, int number) =>
      _dio.post<String>('${_pulls(target)}/$number/close');

  static String _pulls(IssueTarget target) =>
      '/projects/${target.projectId}/github-repos/${target.repoId}/pulls';
}
