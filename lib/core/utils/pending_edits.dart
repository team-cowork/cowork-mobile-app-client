/// 서버 응답을 기다리지 않고 먼저 보여 주는 변경들을 관리한다.
///
/// 서버에 저장된 값과 아직 처리 중인 변경을 따로 들고, 화면 값([shown])은 저장된 값에
/// 남은 변경을 차례로 얹어 구한다. 변경이 실패하면 목록에서 빠지기만 하므로, 연달아
/// 실패해도 서버에 저장된 적 없는 값으로 돌아가지 않는다.
class PendingEdits<T> {
  PendingEdits(this._saved);

  T _saved;
  final _pending = <T Function(T value)>[];
  Future<void> _last = Future.value();

  T get shown => _pending.fold(_saved, (value, edit) => edit(value));

  /// [edit] 을 바로 [shown] 에 얹고, 앞선 요청이 끝난 뒤 [request] 를 보낸다. 한 번에
  /// 하나씩 보내야 서버에 마지막으로 남는 값이 마지막에 고른 값과 같다.
  ///
  /// [request] 가 실패하면 [edit] 을 빼고 그 오류를 던진다.
  Future<void> submit(
    T Function(T value) edit,
    Future<void> Function() request,
  ) {
    _pending.add(edit);
    final result = _send(_last, edit, request);
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _send(
    Future<void> previous,
    T Function(T value) edit,
    Future<void> Function() request,
  ) async {
    await previous;
    try {
      await request();
      _saved = edit(_saved);
    } finally {
      // 차례로 보내므로 끝난 변경은 늘 맨 앞에 있다.
      _pending.removeAt(0);
    }
  }
}
