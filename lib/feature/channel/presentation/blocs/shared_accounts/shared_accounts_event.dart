part of 'shared_accounts_bloc.dart';

sealed class SharedAccountsEvent extends Equatable {
  const SharedAccountsEvent();

  /// 목록을 처음 불러온다. 다시 시도에도 쓴다.
  const factory SharedAccountsEvent.requested() = SharedAccountsRequested;

  /// 목록만 다시 읽는다. 화면을 로딩으로 바꾸지 않는다. 끝나면 [done] 을 완료한다.
  const factory SharedAccountsEvent.refreshed({Completer<void>? done}) =
      SharedAccountsRefreshed;

  @override
  List<Object?> get props => [];
}

final class SharedAccountsRequested extends SharedAccountsEvent {
  const SharedAccountsRequested();
}

final class SharedAccountsRefreshed extends SharedAccountsEvent {
  const SharedAccountsRefreshed({this.done});

  final Completer<void>? done;

  @override
  List<Object?> get props => [done];
}
