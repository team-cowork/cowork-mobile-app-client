import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/chat_socket.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/typing_socket_event.dart';

part 'channel_typing_event.dart';
part 'channel_typing_state.dart';

/// 채널 대화의 입력 중 표시를 관리하는 Bloc.
///
/// 내가 입력하면 다른 사람에게 알리고, 다른 사람이 입력 중이면 그 이름을 상태로 낸다.
///
/// 서버는 사용자별 호출 수를 제한하고 넘치면 에러 없이 버리므로, 입력하는 동안
/// [repeatInterval] 마다 한 번만 시작을 알린다. [idleTimeout] 동안 입력이 없거나 입력창이
/// 비거나(보낸 경우 포함) 화면을 떠나면 멈춤을 알린다. 받는 쪽은 앱이 꺼지는 등으로
/// 멈춤이 오지 않아도 [expireAfter] 뒤 표시를 지운다. [expireAfter] 는 보내는 쪽이 다시
/// 알리는 간격([repeatInterval])보다 길어야 입력하는 동안 표시가 깜빡이지 않는다.
///
/// 채널 방 구독은 같은 화면의 `ChannelMessageBloc` 이 맡는다. 방에 들어가 있어야 서버가
/// 입력 중 알림을 주고받는다.
class ChannelTypingBloc extends Bloc<ChannelTypingEvent, ChannelTypingState> {
  ChannelTypingBloc({
    required this.channelId,
    required ChatSocket socket,
    required ProfileRepository profileRepository,
    this.repeatInterval = const Duration(seconds: 3),
    this.idleTimeout = const Duration(seconds: 4),
    this.expireAfter = const Duration(seconds: 6),
    DateTime Function() now = DateTime.now,
  }) : _socket = socket,
       _profileRepository = profileRepository,
       _now = now,
       super(const ChannelTypingState()) {
    on<ChannelTypingTextChanged>(_onTextChanged);
    on<_ChannelTypingReceived>(_onReceived);
    on<_ChannelTypingExpired>(_onExpired);
    on<_ChannelTypingIdle>((event, emit) => _stop());
    on<_ChannelTypingNamesResolved>(_onNamesResolved);

    _myId = _loadMyId();
    _events = _socket.events
        .map(TypingSocketEvent.from)
        .where((event) => event?.channelId == channelId)
        .listen((event) => add(_ChannelTypingReceived(event!)));
  }

  final int channelId;

  /// 입력하는 동안 시작을 다시 알리는 간격.
  final Duration repeatInterval;

  /// 이만큼 입력이 없으면 멈춘 것으로 보고 멈춤을 알린다.
  final Duration idleTimeout;

  /// 이름을 모르는 사람. 웹과 같이 "누군가 님이 입력 중" 으로 보인다.
  static const unknownTypistName = '누군가';

  /// 다른 사람의 입력 중 알림이 이만큼 다시 오지 않으면 표시를 지운다.
  final Duration expireAfter;

  final ChatSocket _socket;
  final ProfileRepository _profileRepository;
  final DateTime Function() _now;
  late final StreamSubscription<TypingSocketEvent?> _events;

  /// 내 id. 내 다른 기기에서 온 알림을 거른다. 읽지 못하면 null 이다.
  late final Future<int?> _myId;

  /// 마지막으로 시작을 알린 때. 입력 중이 아니면 null.
  DateTime? _startedAt;

  /// 내가 입력을 멈췄다고 볼 타이머.
  Timer? _idleTimer;

  /// 입력 중인 다른 사람과 그 표시를 지울 타이머. 먼저 시작한 사람부터.
  final _typists = <int, Timer>{};

  /// 사용자 id 별 표시 이름.
  final _names = <int, String>{};

  /// 이름을 받아 오는 중인 사람. 같은 사람을 여러 번 묻지 않는다.
  final _resolving = <int>{};

  void _onTextChanged(
    ChannelTypingTextChanged event,
    Emitter<ChannelTypingState> emit,
  ) {
    if (event.text.trim().isEmpty) {
      _stop();
      return;
    }

    final now = _now();
    final startedAt = _startedAt;
    if (startedAt == null || now.difference(startedAt) >= repeatInterval) {
      _startedAt = now;
      _socket.startTyping(channelId);
    }
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      if (!isClosed) add(const _ChannelTypingIdle());
    });
  }

  /// 입력 중이었으면 멈췄다고 알린다.
  void _stop() {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_startedAt == null) return;
    _startedAt = null;
    _socket.stopTyping(channelId);
  }

  Future<void> _onReceived(
    _ChannelTypingReceived event,
    Emitter<ChannelTypingState> emit,
  ) async {
    final userId = event.event.userId;
    final myId = await _myId;
    // 내 id 를 기다리는 사이 화면을 떠났으면 타이머를 새로 걸지 않는다.
    if (isClosed || userId == myId) return;

    if (!event.event.isTyping) {
      final timer = _typists.remove(userId);
      if (timer == null) return;
      timer.cancel();
      _emit(emit);
      return;
    }

    _typists[userId]?.cancel();
    _typists[userId] = Timer(expireAfter, () {
      if (!isClosed) add(_ChannelTypingExpired(userId));
    });
    if (_names.containsKey(userId)) {
      _emit(emit);
    } else {
      unawaited(_resolveName(userId));
    }
  }

  void _onExpired(
    _ChannelTypingExpired event,
    Emitter<ChannelTypingState> emit,
  ) {
    if (_typists.remove(event.userId) == null) return;
    _emit(emit);
  }

  void _onNamesResolved(
    _ChannelTypingNamesResolved event,
    Emitter<ChannelTypingState> emit,
  ) {
    _names.addAll(event.names);
    _resolving.removeAll(event.names.keys);
    _emit(emit);
  }

  void _emit(Emitter<ChannelTypingState> emit) => emit(
    ChannelTypingState([
      for (final userId in _typists.keys)
        if (_names[userId] case final name?) name,
    ]),
  );

  /// [userId] 의 이름을 받아 온다. 받아 오기 전까지는 표시하지 않고, 실패하거나 이름이
  /// 비어 있으면 [unknownTypistName] 으로 보인다.
  Future<void> _resolveName(int userId) async {
    if (!_resolving.add(userId)) return;
    final names = {userId: unknownTypistName};
    try {
      for (final user in await _profileRepository.fetchDisplayNames([userId])) {
        if (user.displayName.isNotEmpty) names[user.id] = user.displayName;
      }
    } catch (e, s) {
      Logger.e('입력 중인 사람 이름 조회 실패', tag: 'Chat', error: e, stackTrace: s);
    }
    if (!isClosed) add(_ChannelTypingNamesResolved(names));
  }

  Future<int?> _loadMyId() async {
    try {
      return await _profileRepository.fetchMyId();
    } catch (e, s) {
      Logger.e('내 정보 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return null;
    }
  }

  @override
  Future<void> close() async {
    // 화면을 떠나면 입력 중이던 것을 멈췄다고 알린다.
    _stop();
    for (final timer in _typists.values) {
      timer.cancel();
    }
    _typists.clear();
    await _events.cancel();
    return super.close();
  }
}
