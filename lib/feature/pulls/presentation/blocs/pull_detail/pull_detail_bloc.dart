import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../issues/domain/issue_target.dart';
import '../../../data/model/pull_request_mapping.dart';
import '../../../data/repositories/pull_request_repository.dart';
import '../../../domain/enums/pull_action.dart';
import '../../../domain/pull_request_detail.dart';
import '../../../domain/pull_request_file.dart';

part 'pull_detail_event.dart';
part 'pull_detail_state.dart';

/// PR 상세 화면 상태를 관리하는 Bloc. 상세와 바뀐 파일을 따로 읽어, 파일을 못 읽어도
/// 상세와 동작은 쓸 수 있다.
///
/// 승인·머지·닫기는 서버가 GitHub 에 반영한 뒤 답한다. 머지·닫기가 끝나면 [PullDetailState.done]
/// 으로 알려 화면이 목록으로 돌아가게 한다. 상세의 열림 상태는 웹훅으로 늦게 맞춰져 다시
/// 읽어도 아직 열려 있을 수 있어서다.
///
/// 승인·머지는 보내기 직전에 바뀐 파일을 다시 읽어, 보던 것과 다르면 보내지 않고 새 내용을
/// 보인다. 서버가 head 커밋을 주지도 받지도 않아 파일로 비교한다. 그래서 확인과 요청 사이의
/// 짧은 틈에 올라온 커밋이나 patch 가 없는 파일의 내용 변경은 막지 못한다.
class PullDetailBloc extends Bloc<PullDetailEvent, PullDetailState> {
  PullDetailBloc(this._repository, this.target, this.number)
    : super(const PullDetailState()) {
    on<PullDetailRequested>(_onLoad);
    on<PullFilesRequested>(_onLoadFiles);
    on<PullActionRequested>(_onAction);
  }

  final PullRequestRepository _repository;
  final IssueTarget target;
  final int number;

  Future<void> _onLoad(
    PullDetailRequested event,
    Emitter<PullDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        detail: const AsyncState.loading(),
        files: const AsyncState.loading(),
      ),
    );
    await Future.wait([_loadDetail(emit), _loadFiles(emit)]);
  }

  Future<void> _onLoadFiles(
    PullFilesRequested event,
    Emitter<PullDetailState> emit,
  ) async {
    emit(state.copyWith(files: const AsyncState.loading()));
    await _loadFiles(emit);
  }

  Future<void> _loadDetail(Emitter<PullDetailState> emit) async {
    try {
      final detail = await _fetchDetail();
      emit(state.copyWith(detail: AsyncState.success(detail)));
    } catch (e, s) {
      Logger.e('PR 상세 조회 실패', tag: 'Pulls', error: e, stackTrace: s);
      emit(state.copyWith(detail: AsyncState.failure(failureMessageOf(e))));
    }
  }

  Future<void> _loadFiles(Emitter<PullDetailState> emit) async {
    try {
      final files = await _fetchFiles();
      emit(state.copyWith(files: AsyncState.success(files)));
    } catch (e, s) {
      Logger.e('PR 파일 조회 실패', tag: 'Pulls', error: e, stackTrace: s);
      emit(state.copyWith(files: AsyncState.failure(failureMessageOf(e))));
    }
  }

  Future<void> _onAction(
    PullActionRequested event,
    Emitter<PullDetailState> emit,
  ) async {
    // 한 번에 한 동작만 보낸다. 머지·닫기가 끝난 PR 에는 더 보내지 않는다.
    if (state.pending != null || state.done != null) return;
    final action = event.action;
    emit(state.copyWith(pending: action));
    if (action != PullAction.close && !await _confirmReviewed(action, emit)) {
      return;
    }
    try {
      await switch (action) {
        PullAction.approve => _repository.approve(target, number),
        PullAction.merge => _repository.merge(target, number),
        PullAction.close => _repository.close(target, number),
      };
    } catch (e, s) {
      Logger.e('PR ${action.name} 실패', tag: 'Pulls', error: e, stackTrace: s);
      emit(
        state.copyWith(
          clearPending: true,
          notice: failureMessageOf(e, '${_labelOf(action)} 못했어요.'),
        ),
      );
      return;
    }
    if (action != PullAction.approve) {
      emit(state.copyWith(clearPending: true, done: action));
      return;
    }
    // 리뷰 결정은 서버가 GitHub 에서 그때그때 읽어 다시 읽는다. 저장소 설정에 따라 승인해도
    // 리뷰 결정이 비어 있을 수 있어, 배지가 아니라 알림으로 성공을 알린다.
    var detail = state.detail;
    try {
      detail = AsyncState.success(await _fetchDetail());
    } catch (e, s) {
      Logger.e('승인 뒤 PR 상세 조회 실패', tag: 'Pulls', error: e, stackTrace: s);
    }
    emit(
      state.copyWith(detail: detail, clearPending: true, notice: 'PR을 승인했어요.'),
    );
  }

  /// 사용자가 본 파일이 지금도 그대로인지 확인한다. 달라졌거나 확인하지 못하면 사유를
  /// 알리고 false. 파일을 읽지 못한 채였으면 비교할 것이 없어 그대로 보낸다.
  Future<bool> _confirmReviewed(
    PullAction action,
    Emitter<PullDetailState> emit,
  ) async {
    final reviewed = switch (state.files) {
      AsyncSuccess<List<PullRequestFile>>(:final data) => data,
      _ => null,
    };
    if (reviewed == null) return true;
    final List<PullRequestFile> latest;
    try {
      latest = await _fetchFiles();
    } catch (e, s) {
      Logger.e('PR 파일 재확인 실패', tag: 'Pulls', error: e, stackTrace: s);
      emit(
        state.copyWith(
          clearPending: true,
          notice: failureMessageOf(
            e,
            '바뀐 파일을 확인하지 못해 ${_labelOf(action)} 않았어요.',
          ),
        ),
      );
      return false;
    }
    if (listEquals(reviewed, latest)) return true;
    emit(
      state.copyWith(
        files: AsyncState.success(latest),
        clearPending: true,
        notice: '그사이 바뀐 파일이 달라졌어요. 새 내용을 확인한 뒤 다시 시도해 주세요.',
      ),
    );
    return false;
  }

  Future<List<PullRequestFile>> _fetchFiles() async => [
    for (final file in await _repository.fetchFiles(target, number))
      pullRequestFileOf(file),
  ];

  Future<PullRequestDetail> _fetchDetail() async =>
      pullRequestDetailOf(await _repository.fetchPull(target, number));

  static String _labelOf(PullAction action) => switch (action) {
    PullAction.approve => '승인하지',
    PullAction.merge => '머지하지',
    PullAction.close => '닫지',
  };
}
