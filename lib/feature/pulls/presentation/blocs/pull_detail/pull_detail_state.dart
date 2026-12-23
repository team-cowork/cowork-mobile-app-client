part of 'pull_detail_bloc.dart';

class PullDetailState extends Equatable {
  const PullDetailState({
    this.detail = const AsyncState.initial(),
    this.files = const AsyncState.initial(),
    this.pending,
    this.done,
    this.notice,
  });

  final AsyncState<PullRequestDetail> detail;
  final AsyncState<List<PullRequestFile>> files;

  /// 서버 답을 기다리는 동작. 그동안 다른 동작 버튼을 막는다.
  final PullAction? pending;

  /// 끝난 머지 또는 닫기. 화면이 목록으로 돌아간다.
  final PullAction? done;

  /// 스낵바로 알릴 문구. 다음 상태에서는 지운다.
  final String? notice;

  /// [notice] 는 넘기지 않으면 지운다.
  PullDetailState copyWith({
    AsyncState<PullRequestDetail>? detail,
    AsyncState<List<PullRequestFile>>? files,
    PullAction? pending,
    bool clearPending = false,
    PullAction? done,
    String? notice,
  }) => PullDetailState(
    detail: detail ?? this.detail,
    files: files ?? this.files,
    pending: clearPending ? null : (pending ?? this.pending),
    done: done ?? this.done,
    notice: notice,
  );

  @override
  List<Object?> get props => [detail, files, pending, done, notice];
}
