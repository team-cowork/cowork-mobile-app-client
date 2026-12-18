import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../feature/notifications/data/model/push_message_data.dart';
import '../feature/notifications/data/repositories/push_message_repository.dart';

/// 앱이 앞에 떠 있을 때 받은 푸시를 앱 안 배너(SnackBar)로 보여 주고, 푸시를 누르면
/// 알림 화면으로 보낸다.
///
/// FCM data 에 채널 id 가 없어 아직은 채널로 바로 보내지 못한다. `MaterialApp.router`
/// 의 `builder` 에 두어 어느 화면에 있든 듣는다. 그 자리는 라우터 바깥이라 [router] 를
/// 직접 받는다.
class PushMessageListener extends StatefulWidget {
  const PushMessageListener({
    super.key,
    required this.router,
    required this.child,
  });

  final GoRouter router;
  final Widget child;

  static const notificationsPath = '/notifications';

  @override
  State<PushMessageListener> createState() => _PushMessageListenerState();
}

class _PushMessageListenerState extends State<PushMessageListener> {
  late final PushMessageRepository _repository;
  late final StreamSubscription<PushMessageData> _received;
  late final StreamSubscription<PushMessageData> _opened;
  late final StreamSubscription<void> _stopped;

  /// 지금 띄운 푸시 배너. 닫히면 null.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _banner;

  /// [_banner] 가 화면에 나왔다. 그때만 맨 앞 SnackBar 라 바로 닫을 수 있다.
  bool _bannerVisible = false;

  @override
  void initState() {
    super.initState();
    _repository = context.read<PushMessageRepository>();
    _received = _repository.received.listen(_show);
    _opened = _repository.opened.listen((_) => _openNotifications());
    _stopped = _repository.stopped.listen((_) => _closeBannerIfStopped());
  }

  @override
  void dispose() {
    _received.cancel();
    _opened.cancel();
    _stopped.cancel();
    super.dispose();
  }

  void _show(PushMessageData message) {
    final text = [?message.title, ?message.body].join('\n');
    // 앞 푸시 배너는 새 것으로 바꾸고, 다른 안내(전송 실패 등)는 지우지 않고 그 뒤에
    // 줄 세운다.
    if (_bannerVisible) _banner?.close();
    final banner = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text.isEmpty ? '새 알림이 있어요' : text),
        // action 이 있으면 기본으로 닫힐 때까지 남는다. 그러면 뒤에 줄 선 안내가
        // 나오지 못하니 시간이 지나면 닫는다.
        persist: false,
        action: SnackBarAction(label: '보기', onPressed: _openNotifications),
        onVisible: () {
          _bannerVisible = true;
          // 다른 SnackBar 뒤에 줄 서 있는 동안 로그아웃했으면 나오자마자 걷는다.
          _closeBannerIfStopped();
        },
      ),
    );
    _banner = banner;
    _bannerVisible = false;
    banner.closed.whenComplete(() {
      if (!identical(_banner, banner)) return;
      _banner = null;
      _bannerVisible = false;
    });
  }

  /// 로그아웃했으면 이전 계정의 푸시 배너를 걷는다. 로그아웃 안내 같은 다른
  /// SnackBar 는 건드리지 않는다.
  void _closeBannerIfStopped() {
    if (_repository.isRunning || !_bannerVisible) return;
    _banner?.close();
  }

  /// 로그인한 동안만 옮긴다. 이미 알림 화면이면 또 쌓지 않는다.
  void _openNotifications() {
    if (!_repository.isRunning) return;
    if (widget.router.state.uri.path == PushMessageListener.notificationsPath) {
      return;
    }
    widget.router.push(PushMessageListener.notificationsPath);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
