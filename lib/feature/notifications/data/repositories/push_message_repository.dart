import 'dart:async';

import '../../../../core/utils/logger.dart';
import '../model/push_message_data.dart';
import '../push_messages.dart';

/// 기기가 받은 푸시 중 지금 계정 것만 골라, 보여 줄 것과 눌린 것으로 흘린다.
///
/// 서버(cowork-notification)가 클라이언트에 맡긴 두 가지를 여기서 한다.
/// - data 의 accountId 가 지금 로그인한 계정과 다르면 버린다. 기기 계정이 바뀐 직후
///   이전 계정의 푸시가 올 수 있다. 계정을 확인할 수 없으면(값이 없거나 내 id 를 못
///   읽었으면) 남의 알림일 수 있어 버린다.
/// - 전달이 최소 한 번이라 같은 eventId 가 다시 올 수 있다. 이미 보여 준 eventId 는
///   다시 보여 주지 않는다. eventId 가 없으면 중복인지 알 수 없어 그냥 보여 준다.
///
/// 로그인한 동안만 듣는다. `NotificationRepository` 처럼 로그인하면 [start], 로그아웃
/// 하면 [stop] 을 부른다.
class PushMessageRepository {
  PushMessageRepository(
    this._messages, {
    required Future<int> Function() myAccountId,
    this.maxSeenEvents = 200,
  }) : _myAccountId = myAccountId;

  final PushMessages _messages;
  final Future<int> Function() _myAccountId;

  /// 기억해 두는 eventId 수의 상한. 넘치면 오래된 것부터 잊는다.
  ///
  /// 재전송은 보통 원래 푸시 직후에 오므로 최근 것만 기억해도 충분하다.
  final int maxSeenEvents;

  // Set 리터럴은 넣은 순서를 지키는 LinkedHashSet 이라 [first] 가 가장 오래된 것이다.
  final _seenEventIds = <String>{};

  /// 이동시킨 eventId. 플랫폼에 따라 앱을 켠 푸시가 `initial` 과 `opened` 로 두 번
  /// 와서, 같은 푸시로 알림 화면을 두 번 열지 않게 따로 기억한다.
  final _openedEventIds = <String>{};
  final _received = StreamController<PushMessageData>.broadcast();
  final _opened = StreamController<PushMessageData>.broadcast();
  final _stopped = StreamController<void>.broadcast();
  StreamSubscription<Map<String, dynamic>>? _foreground;
  StreamSubscription<Map<String, dynamic>>? _openedSubscription;

  /// 앱을 켠 푸시를 처리했다. 프로세스당 한 번만 처리한다.
  ///
  /// 계정을 확인해 흘리거나 버리기로 정한 뒤에만 true 로 둔다. 확인하는 동안
  /// 로그아웃했거나 내 계정 id 를 못 읽었으면 다음 [start] 때 다시 처리한다.
  bool _initialTaken = false;

  /// [stop] 할 때마다 올린다. 계정을 확인하는 동안 로그아웃했으면 그 푸시는 버린다.
  int _generation = 0;

  /// 앱이 앞에 떠 있을 때 받은 내 푸시. 중복은 빠져 있다. 앱이 직접 보여 줘야 한다.
  Stream<PushMessageData> get received => _received.stream;

  /// 사용자가 누른 내 푸시. 앱을 켠 푸시도 로그인한 뒤 여기로 흘린다.
  Stream<PushMessageData> get opened => _opened.stream;

  /// [stop] 했다. 이전 계정의 푸시로 띄운 배너를 걷는 데 쓴다.
  Stream<void> get stopped => _stopped.stream;

  /// 로그인해 푸시를 듣고 있다. 아니면 푸시로 화면을 옮기지 않는다.
  bool get isRunning => _foreground != null;

  void start() {
    if (_foreground != null) return;
    _foreground = _messages.foreground.listen(_onForeground);
    _openedSubscription = _messages.opened.listen(_onOpened);
    if (!_initialTaken) unawaited(_takeInitial());
  }

  /// 푸시 듣기를 멈추고 기억한 eventId 를 비운다. 다음 계정에도 같은 이벤트가 갈 수
  /// 있어서다.
  void stop() {
    _generation++;
    _foreground?.cancel();
    _openedSubscription?.cancel();
    _foreground = null;
    _openedSubscription = null;
    _seenEventIds.clear();
    _openedEventIds.clear();
    _stopped.add(null);
  }

  void dispose() {
    stop();
    _received.close();
    _opened.close();
    _stopped.close();
  }

  Future<void> _onForeground(Map<String, dynamic> data) async {
    final (_, message) = await _mine(data);
    if (message == null) return;
    if (!_remember(_seenEventIds, message.eventId)) {
      Logger.d('이미 보여 준 푸시라 버린다: ${message.eventId}', tag: 'Push');
      return;
    }
    _received.add(message);
  }

  /// 누른 푸시는 OS 가 이미 보여 준 것이라 중복이어도 이동은 한다. 같은 이벤트가
  /// 뒤늦게 앞에서 다시 오면 보여 주지 않게 기억만 해 둔다. 이미 이동시킨 푸시면
  /// 다시 이동시키지 않는다.
  ///
  /// 흘리거나 버리기로 정했으면 true, 정하지 못했으면 false.
  Future<bool> _onOpened(Map<String, dynamic> data) async {
    final (decided, message) = await _mine(data);
    if (message == null) return decided;
    _remember(_seenEventIds, message.eventId);
    if (_remember(_openedEventIds, message.eventId)) _opened.add(message);
    return true;
  }

  Future<void> _takeInitial() async {
    final generation = _generation;
    final Map<String, dynamic>? data;
    try {
      data = await _messages.initial();
    } catch (e, s) {
      Logger.e('앱을 켠 푸시 조회 실패', tag: 'Push', error: e, stackTrace: s);
      return;
    }
    if (generation != _generation) return;
    if (data == null || await _onOpened(data)) _initialTaken = true;
  }

  /// 지금 계정의 푸시면 풀어서 돌려준다. 아니면 message 가 null 이다.
  ///
  /// decided 는 계정을 확인해 결론을 냈는지다. 내 계정 id 를 못 읽었거나 확인하는
  /// 동안 로그아웃했으면 false 다.
  Future<(bool decided, PushMessageData? message)> _mine(
    Map<String, dynamic> data,
  ) async {
    final generation = _generation;
    final message = PushMessageData.fromData(data);
    final accountId = message.accountId;
    if (accountId == null) {
      Logger.d('accountId 가 없는 푸시라 버린다', tag: 'Push');
      return (true, null);
    }
    final int me;
    try {
      me = await _myAccountId();
    } catch (e, s) {
      Logger.e('내 계정 id 조회 실패. 푸시를 버린다', tag: 'Push', error: e, stackTrace: s);
      return (false, null);
    }
    if (generation != _generation) return (false, null);
    if (accountId != me) {
      Logger.d('다른 계정의 푸시라 버린다', tag: 'Push');
      return (true, null);
    }
    return (true, message);
  }

  /// [eventId] 가 [seen] 에 처음 들어가면 true. 상한을 넘으면 가장 오래된 것을 잊는다.
  /// eventId 가 없으면 기억하지 않고 true.
  bool _remember(Set<String> seen, String? eventId) {
    if (eventId == null) return true;
    if (!seen.add(eventId)) return false;
    if (seen.length > maxSeenEvents) seen.remove(seen.first);
    return true;
  }
}
