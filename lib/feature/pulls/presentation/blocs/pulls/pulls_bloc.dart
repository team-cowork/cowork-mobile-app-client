import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../issues/domain/issue_target.dart';
import '../../../data/model/pull_request_mapping.dart';
import '../../../data/repositories/pull_request_repository.dart';
import '../../../domain/pull_request.dart';

part 'pulls_event.dart';
part 'pulls_state.dart';

/// PR 목록 화면 상태를 관리하는 Bloc. [target] 저장소의 열린 PR 을 읽는다.
class PullsBloc extends Bloc<PullsEvent, PullsState> {
  PullsBloc(this._repository, this.target) : super(const PullsState.initial()) {
    on<PullsRequested>(_onLoad);
    on<PullsRefreshed>(_onRefresh);
    on<PullRemoved>(_onRemove);
  }

  final PullRequestRepository _repository;
  final IssueTarget target;

  /// 이 화면에서 머지하거나 닫은 PR 번호. 서버 목록이 웹훅으로 늦게 맞춰져, 다시 읽어도
  /// 한동안 열린 PR 로 올 수 있어 걸러 낸다. 서버 목록에서 한 번 빠지면 지운다. 그 뒤에
  /// 다시 오면 GitHub 에서 다시 연 PR 이라 보여야 한다.
  final _removed = <int>{};

  PullsData? get _data => switch (state) {
    AsyncSuccess<PullsData>(:final data) => data,
    _ => null,
  };

  Future<void> _onLoad(PullsRequested event, Emitter<PullsState> emit) async {
    emit(const PullsState.loading());
    try {
      emit(PullsState.success(await _fetch()));
    } catch (e, s) {
      Logger.e('PR 조회 실패', tag: 'Pulls', error: e, stackTrace: s);
      emit(PullsState.failure(failureMessageOf(e)));
    }
  }

  /// 목록만 조용히 다시 읽는다. 실패하면 보던 목록을 둔다.
  Future<void> _onRefresh(
    PullsRefreshed event,
    Emitter<PullsState> emit,
  ) async {
    try {
      final data = await _fetch();
      if (!isClosed) emit(PullsState.success(data));
    } catch (e, s) {
      Logger.e('PR 새로고침 실패', tag: 'Pulls', error: e, stackTrace: s);
    } finally {
      event.done?.complete();
    }
  }

  /// 머지하거나 닫은 PR 을 목록에서 빼고, 다시 읽어도 보이지 않게 한다.
  void _onRemove(PullRemoved event, Emitter<PullsState> emit) {
    _removed.add(event.number);
    final data = _data;
    if (data == null) return;
    emit(
      PullsState.success(
        PullsData(
          inReview: data.inReview.where(_keep).toList(),
          draft: data.draft.where(_keep).toList(),
        ),
      ),
    );
  }

  bool _keep(PullRequest pull) => !_removed.contains(pull.number);

  Future<PullsData> _fetch() async {
    // 기다리는 사이 닫은 PR 은 이 응답으로 판단하지 않는다.
    final removedBefore = {..._removed};
    final board = await _repository.fetchBoard(target);
    final open = {
      for (final pull in [...board.inReview, ...board.draft]) pull.number,
    };
    _removed.removeAll(removedBefore.difference(open));
    return PullsData(
      inReview: [
        for (final pull in board.inReview) pullRequestOf(pull),
      ].where(_keep).toList(),
      draft: [
        for (final pull in board.draft) pullRequestOf(pull),
      ].where(_keep).toList(),
    );
  }
}
