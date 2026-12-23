import 'dart:async';

/// 초대 링크로 받은 코드를 홈이 참여 시트를 띄울 때까지 들고 있는다.
///
/// 링크는 로그인 전에도, 홈이 아직 팀을 읽는 중에도 들어온다. 그래서 받은 자리(라우터)와
/// 쓰는 자리(홈)를 나누고, 홈이 준비되면 [take] 로 한 번만 꺼내 쓴다. 로그인 전에
/// 받은 코드는 로그인해 홈이 열릴 때까지 남는다.
///
/// 기기에 저장하지 않는다. 앱을 끄면 링크를 다시 누르면 된다.
class PendingInvite {
  final _received = StreamController<void>.broadcast();

  String? _code;

  /// 아직 쓰지 않은 초대 코드. 없으면 null.
  String? get code => _code;

  /// 새 코드를 받을 때마다 알린다. 이미 떠 있는 홈이 듣는다.
  Stream<void> get received => _received.stream;

  /// 링크로 받은 [code] 를 둔다. 앞에 받아 두고 쓰지 않은 코드는 새 것으로 바뀐다.
  void receive(String code) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;
    _code = trimmed;
    _received.add(null);
  }

  /// 받아 둔 코드를 꺼내고 비운다. 없으면 null.
  String? take() {
    final code = _code;
    _code = null;
    return code;
  }

  void dispose() => _received.close();
}
