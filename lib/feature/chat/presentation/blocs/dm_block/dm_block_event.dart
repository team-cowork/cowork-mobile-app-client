part of 'dm_block_bloc.dart';

sealed class DmBlockEvent extends Equatable {
  const DmBlockEvent();

  /// 상대와 차단 여부를 읽는다. 다시 시도에도 쓴다.
  const factory DmBlockEvent.requested() = DmBlockRequested;

  /// 상대를 차단([blocked] 가 true)하거나 푼다.
  const factory DmBlockEvent.changed({required bool blocked}) = DmBlockChanged;

  @override
  List<Object?> get props => [];
}

final class DmBlockRequested extends DmBlockEvent {
  const DmBlockRequested();
}

final class DmBlockChanged extends DmBlockEvent {
  const DmBlockChanged({required this.blocked});

  final bool blocked;

  @override
  List<Object?> get props => [blocked];
}
