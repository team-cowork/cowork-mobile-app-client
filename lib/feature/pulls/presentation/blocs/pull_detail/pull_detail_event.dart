part of 'pull_detail_bloc.dart';

sealed class PullDetailEvent extends Equatable {
  const PullDetailEvent();

  /// 상세와 바뀐 파일을 처음부터 읽는다.
  const factory PullDetailEvent.requested() = PullDetailRequested;

  /// 바뀐 파일만 다시 읽는다.
  const factory PullDetailEvent.filesRequested() = PullFilesRequested;

  /// PR 에 [action] 을 한다.
  const factory PullDetailEvent.actionRequested(PullAction action) =
      PullActionRequested;

  @override
  List<Object?> get props => [];
}

final class PullDetailRequested extends PullDetailEvent {
  const PullDetailRequested();
}

final class PullFilesRequested extends PullDetailEvent {
  const PullFilesRequested();
}

final class PullActionRequested extends PullDetailEvent {
  const PullActionRequested(this.action);

  final PullAction action;

  @override
  List<Object?> get props => [action];
}
