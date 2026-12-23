import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/utils/chat_author.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/repositories/voice_repository.dart';
import '../../../data/voice_room.dart';
import '../../../domain/voice_participant.dart';

part 'voice_channel_event.dart';
part 'voice_channel_state.dart';

/// 음성 채널 화면의 입장·퇴장·마이크를 관리하는 Bloc.
///
/// 입장은 두 단계다. voice 서비스에 입장을 알려 LiveKit 토큰을 받고, 그 토큰으로
/// LiveKit 방에 들어간다. 방에 들어간 뒤의 참여자·말하는 사람·마이크 상태는 서버가 아니라
/// 방 이벤트로 받는다. 나갈 때는 방을 나오고 서버에도 퇴장을 알린다.
///
/// 통화는 이 화면에 묶여 있다. 화면을 닫으면 Bloc 이 닫히며 음성 채널에서도 나간다.
class VoiceChannelBloc extends Bloc<VoiceChannelEvent, VoiceChannelState> {
  VoiceChannelBloc({
    required this.channelId,
    required VoiceRepository voiceRepository,
    required ProfileRepository profileRepository,
    required VoiceRoom Function() createRoom,
    Duration connectWaitLimit = const Duration(seconds: 10),
  }) : _voiceRepository = voiceRepository,
       _profileRepository = profileRepository,
       _createRoom = createRoom,
       _connectWaitLimit = connectWaitLimit,
       super(const VoiceChannelState()) {
    on<VoiceChannelStarted>((event, emit) => _loadParticipants(emit));
    on<VoiceChannelJoinRequested>(_onJoinRequested);
    on<VoiceChannelLeaveRequested>(
      (event, emit) => _leave(emit, message: null),
    );
    on<VoiceChannelMicToggled>(_onMicToggled);
    on<_VoiceRoomChanged>(_onRoomChanged);
    on<_VoiceRoomDisconnected>(
      (event, emit) => _leave(emit, message: _disconnectedMessage),
    );
  }

  static const _tag = 'VoiceChannel';
  static const _joinFailedMessage = '음성 채널에 연결하지 못했어요';
  static const _micFailedMessage = '마이크를 켜지 못했어요. 마이크 권한을 확인해 주세요';
  static const _muteFailedMessage = '마이크를 끄지 못했어요';
  static const _disconnectedMessage = '음성 채널 연결이 끊겼어요';
  static const _participantsFailedMessage = '참여자를 불러오지 못했어요';

  final int channelId;
  final VoiceRepository _voiceRepository;
  final ProfileRepository _profileRepository;
  final VoiceRoom Function() _createRoom;

  /// 들어가는 중에 나갈 때 연결이 끝나길 기다리는 최대 시간. 연결이 멈춰도 정리는 한다.
  final Duration _connectWaitLimit;

  /// 들어가 있는 방. 입장 중에도 채워 두어, 그 사이 화면을 닫아도 방을 정리한다.
  VoiceRoom? _room;
  StreamSubscription<VoiceRoomSnapshot>? _roomChanges;

  /// 방에 들어가는 중인 연결. LiveKit 은 연결이 끝나기 전에 나가면 서버에 퇴장 신호를
  /// 보내지 않는다. 그러면 서버는 뒤늦게 연결을 맺고, 시간이 지나야 참여자에서 뺀다.
  /// 그래서 나갈 때 이 연결이 끝나길 기다린 뒤 방을 나온다.
  Future<void>? _connecting;

  /// 서버에 입장을 알렸는지. 참이면 나갈 때 퇴장도 알린다.
  bool _joined = false;

  /// [close] 가 불렸는지. 입장 도중 닫히면 입장을 이어 가지 않고 정리한다.
  bool _closing = false;

  bool _togglingMic = false;

  /// 나가는 중인지. 나가기와 연결 끊김이 함께 와도 한 번만 나간다.
  bool _leaving = false;

  /// 지금 보이는 참여자. 이름은 [_names] 에서 채운다.
  List<VoiceRoomMember> _members = const [];

  /// 사용자 id → 표시 이름. 한 번 물은 사람은 못 읽었어도 빈 이름으로 둬 다시 묻지 않는다.
  final _names = <int, String>{};

  Future<void> _loadParticipants(Emitter<VoiceChannelState> emit) async {
    try {
      final userIds = await _voiceRepository.fetchParticipants(channelId);
      // 읽는 사이 들어갔으면 방에서 받은 모습이 더 정확하다.
      if (state.connection != VoiceConnection.idle) return;
      _members = [for (final id in userIds) VoiceRoomMember(userId: id)];
      emit(state.copyWith(participants: _participants()));
      await _fillNames(emit);
    } catch (e, s) {
      Logger.e('음성 참여자 조회 실패', tag: _tag, error: e, stackTrace: s);
      if (state.connection != VoiceConnection.idle) return;
      emit(
        state.copyWith(
          errorMessage: failureMessageOf(e, _participantsFailedMessage),
        ),
      );
    }
  }

  Future<void> _onJoinRequested(
    VoiceChannelJoinRequested event,
    Emitter<VoiceChannelState> emit,
  ) async {
    if (state.connection != VoiceConnection.idle) return;
    emit(state.copyWith(connection: VoiceConnection.connecting));
    try {
      final session = await _voiceRepository.join(channelId);
      _joined = true;
      if (_closing) return await _teardown();

      final room = _room = _createRoom();
      final connecting = _connecting = room.connect(
        session.livekitUrl,
        session.token,
        bitrate: session.bitrate,
      );
      try {
        await connecting;
      } finally {
        if (_connecting == connecting) _connecting = null;
      }
      if (_closing) return await _teardown();

      // 웹과 같이 마이크를 켠 채로 들어간다. 못 켜도 듣기는 되니 입장은 이어 간다.
      var micFailed = false;
      if (room.snapshot.canSpeak) {
        try {
          await room.setMicrophoneEnabled(true);
        } catch (e, s) {
          Logger.e('마이크 켜기 실패', tag: _tag, error: e, stackTrace: s);
          micFailed = true;
        }
      }
      if (_closing) return await _teardown();

      _roomChanges = room.changes.listen(
        (snapshot) {
          if (!_closing) add(_VoiceRoomChanged(snapshot));
        },
        onDone: () {
          if (!_closing) add(const _VoiceRoomDisconnected());
        },
      );
      _applySnapshot(
        emit,
        room.snapshot,
        connection: VoiceConnection.connected,
        errorMessage: micFailed ? _micFailedMessage : null,
      );
      await _fillNames(emit);
    } catch (e, s) {
      // 닫는 중에 늦게 끝난 연결이 던진 것은 실패가 아니다.
      if (!_closing) {
        Logger.e('음성 채널 입장 실패', tag: _tag, error: e, stackTrace: s);
      }
      await _teardown();
      emit(
        state.copyWith(
          connection: VoiceConnection.idle,
          errorMessage: failureMessageOf(e, _joinFailedMessage),
        ),
      );
    }
  }

  Future<void> _onMicToggled(
    VoiceChannelMicToggled event,
    Emitter<VoiceChannelState> emit,
  ) async {
    final room = _room;
    if (state.connection != VoiceConnection.connected ||
        room == null ||
        !state.canSpeak ||
        _togglingMic) {
      return;
    }
    // 같은 실패가 이어져도 다시 알리도록 지난 사유를 먼저 지운다.
    if (state.errorMessage != null) emit(state.copyWith());

    final enable = !state.micEnabled;
    String? errorMessage;
    _togglingMic = true;
    try {
      await room.setMicrophoneEnabled(enable);
    } catch (e, s) {
      Logger.e('마이크 전환 실패', tag: _tag, error: e, stackTrace: s);
      errorMessage = enable ? _micFailedMessage : _muteFailedMessage;
    } finally {
      _togglingMic = false;
    }
    // 그 사이 나갔으면 놓은 방이라 읽지 않는다.
    if (_room != room) return;
    _applySnapshot(emit, room.snapshot, errorMessage: errorMessage);
  }

  Future<void> _onRoomChanged(
    _VoiceRoomChanged event,
    Emitter<VoiceChannelState> emit,
  ) async {
    if (state.connection != VoiceConnection.connected) return;
    _applySnapshot(emit, event.snapshot);
    await _fillNames(emit);
  }

  /// 방에서 나오고 서버에 퇴장을 알린 뒤, 남은 참여자를 다시 읽는다. [message] 가
  /// 있으면 그 사유를 알린다.
  Future<void> _leave(
    Emitter<VoiceChannelState> emit, {
    required String? message,
  }) async {
    if (state.connection != VoiceConnection.connected || _leaving) return;
    _leaving = true;
    await _teardown();
    _leaving = false;
    _members = const [];
    emit(
      state.copyWith(
        connection: VoiceConnection.idle,
        participants: const [],
        canSpeak: false,
        micEnabled: false,
        errorMessage: message,
      ),
    );
    await _loadParticipants(emit);
  }

  void _applySnapshot(
    Emitter<VoiceChannelState> emit,
    VoiceRoomSnapshot snapshot, {
    VoiceConnection? connection,
    String? errorMessage,
  }) {
    _members = snapshot.members;
    final me = snapshot.members.where((member) => member.isLocal).firstOrNull;
    emit(
      state.copyWith(
        connection: connection,
        participants: _participants(),
        canSpeak: snapshot.canSpeak,
        micEnabled: me != null && !me.muted,
        errorMessage: errorMessage,
      ),
    );
  }

  /// 이름을 모르는 참여자가 있으면 읽어 와 다시 보인다. 못 읽으면 `알 수 없음` 으로 두고,
  /// 다음에 방 모습이 바뀔 때 다시 묻는다.
  Future<void> _fillNames(Emitter<VoiceChannelState> emit) async {
    final missing = {
      for (final member in _members)
        if (!_names.containsKey(member.userId)) member.userId,
    };
    if (missing.isEmpty) return;
    // 읽는 사이 같은 사람을 또 묻지 않게 빈 이름으로 먼저 채운다.
    for (final id in missing) {
      _names[id] = '';
    }
    try {
      for (final user in await _profileRepository.fetchDisplayNames(missing)) {
        _names[user.id] = user.displayName;
      }
    } catch (e, s) {
      Logger.e('음성 참여자 이름 조회 실패', tag: _tag, error: e, stackTrace: s);
      _names.removeWhere((id, _) => missing.contains(id));
      return;
    }
    emit(state.copyWith(participants: _participants()));
  }

  List<VoiceParticipant> _participants() => [
    for (final member in _members)
      VoiceParticipant(
        profile: chatAuthorOf(member.userId, _names[member.userId] ?? ''),
        avatarColor: chatAvatarColorOf(member.userId),
        speaking: member.speaking,
        muted: member.muted,
        isMe: member.isLocal,
      ),
  ];

  /// 방을 놓고, 서버에 입장을 알렸으면 퇴장도 알린다. 실패해도 던지지 않는다. 방은
  /// 이미 나왔고, 서버도 LiveKit 이 알려 주는 퇴장으로 정리하기 때문이다.
  ///
  /// 들어가는 중이면 연결이 끝나길 [_connectWaitLimit] 까지 기다린 뒤 나온다. 퇴장
  /// 알림은 방을 나온 뒤에 보낸다. 서버는 퇴장 알림을 받으면 LiveKit 방에서 나를 뺀다.
  ///
  /// 시간이 지나 연결 중에 나오면 서버가 뒤늦게 나를 방에 넣을 수 있다. 그래서 그 연결이
  /// 끝나면 퇴장을 한 번 더 알린다.
  Future<void> _teardown() async {
    final room = _room;
    final joined = _joined;
    final connecting = _connecting;
    _room = null;
    _joined = false;
    _connecting = null;
    await _roomChanges?.cancel();
    _roomChanges = null;
    if (connecting != null) {
      try {
        await connecting.timeout(_connectWaitLimit);
      } on TimeoutException {
        if (joined) {
          unawaited(
            connecting
                .then<void>((_) {}, onError: (_) {})
                .then((_) => _notifyLeave()),
          );
        }
      } catch (_) {
        // 연결 실패는 입장 쪽에서 남긴다. 나가기는 그대로 이어 간다.
      }
    }
    if (room != null) {
      try {
        await room.disconnect();
      } catch (e, s) {
        Logger.e('음성 방 나가기 실패', tag: _tag, error: e, stackTrace: s);
      }
    }
    if (joined) await _notifyLeave();
  }

  /// 서버에 퇴장을 알린다. 실패해도 던지지 않는다.
  Future<void> _notifyLeave() async {
    try {
      await _voiceRepository.leave(channelId);
    } catch (e, s) {
      Logger.e('음성 채널 퇴장 알림 실패', tag: _tag, error: e, stackTrace: s);
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    await _teardown();
    return super.close();
  }
}
