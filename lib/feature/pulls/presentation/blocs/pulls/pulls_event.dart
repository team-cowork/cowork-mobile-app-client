part of 'pulls_bloc.dart';

sealed class PullsEvent extends Equatable {
  const PullsEvent();

  /// 목록을 처음부터 읽는다.
  const factory PullsEvent.requested() = PullsRequested;

  /// 목록을 다시 읽는다. 화면을 로딩으로 바꾸지 않는다. 끝나면 [done] 을 완료한다.
  const factory PullsEvent.refreshed({Completer<void>? done}) = PullsRefreshed;

  /// 상세 화면에서 머지하거나 닫은 PR 을 뺀다.
  const factory PullsEvent.removed(int number) = PullRemoved;

  @override
  List<Object?> get props => [];
}

final class PullsRequested extends PullsEvent {
  const PullsRequested();
}

final class PullsRefreshed extends PullsEvent {
  const PullsRefreshed({this.done});

  final Completer<void>? done;

  @override
  List<Object?> get props => [done];
}

final class PullRemoved extends PullsEvent {
  const PullRemoved(this.number);

  final int number;

  @override
  List<Object?> get props => [number];
}
