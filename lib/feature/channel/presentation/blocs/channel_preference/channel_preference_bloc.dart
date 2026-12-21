import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../setting/data/channel_preference.dart';
import '../../../../setting/data/preference_repository.dart';
import '../../../data/model/channel_view_type.dart';
import '../../../data/repositories/channel_repository.dart';
import '../../../domain/enums/channel_type.dart';

part 'channel_preference_event.dart';
part 'channel_preference_state.dart';

/// 채널 세부 설정(텍스트 채널의 슬로우 모드, 음성 채널의 비트레이트·최대 인원) 화면
/// 상태를 관리하는 Bloc.
///
/// 채널 종류를 서버에서 읽어 어느 설정을 다룰지 정한다. 바꾸는 값은 먼저 화면에
/// 반영하고 바꾼 항목만 서버에 보낸다. 실패하면 그 항목만 이전으로 되돌리고 사유를
/// 알린다.
class ChannelPreferenceBloc
    extends Bloc<ChannelPreferenceEvent, ChannelPreferenceState> {
  ChannelPreferenceBloc({
    required this.channelId,
    required ChannelRepository channelRepository,
    required PreferenceRepository preferenceRepository,
  }) : _channelRepository = channelRepository,
       _preferenceRepository = preferenceRepository,
       super(const ChannelPreferenceState.initial()) {
    on<ChannelPreferenceRequested>(_onLoad);
    on<ChannelPreferenceSlowmodeChanged>(_onSlowmodeChanged);
    on<ChannelPreferenceBitrateChanged>(_onBitrateChanged);
    on<ChannelPreferenceMaxParticipantsChanged>(_onMaxParticipantsChanged);
  }

  final int channelId;
  final ChannelRepository _channelRepository;
  final PreferenceRepository _preferenceRepository;

  Future<void> _onLoad(
    ChannelPreferenceRequested event,
    Emitter<ChannelPreferenceState> emit,
  ) async {
    emit(const ChannelPreferenceState.loading());
    try {
      final channel = await _channelRepository.fetchChannel(channelId);
      final data = channelTypeOf(channel.viewType) == ChannelType.voice
          ? ChannelPreferenceData.voice(
              await _preferenceRepository.fetchVoiceChannel(channelId),
            )
          : ChannelPreferenceData.text(
              await _preferenceRepository.fetchTextChannel(channelId),
            );
      emit(ChannelPreferenceState.success(data));
    } catch (e, s) {
      Logger.e(
        '채널 세부 설정 조회 실패',
        tag: 'ChannelPreference',
        error: e,
        stackTrace: s,
      );
      emit(ChannelPreferenceState.failure(failureMessageOf(e)));
    }
  }

  Future<void> _onSlowmodeChanged(
    ChannelPreferenceSlowmodeChanged event,
    Emitter<ChannelPreferenceState> emit,
  ) async {
    final before = _data?.text;
    if (before == null || before.slowmodeSeconds == event.seconds) return;
    emit(
      ChannelPreferenceState.success(
        ChannelPreferenceData.text(
          TextChannelPreference(slowmodeSeconds: event.seconds),
        ),
      ),
    );
    try {
      await _preferenceRepository.updateSlowmode(channelId, event.seconds);
    } catch (e, s) {
      Logger.e(
        '슬로우 모드 변경 실패',
        tag: 'ChannelPreference',
        error: e,
        stackTrace: s,
      );
      final current = _data?.text;
      if (isClosed || current == null) return;
      // 그사이 다른 값으로 다시 바꿨으면 그 값을 두고 사유만 알린다.
      _fail(
        emit,
        ChannelPreferenceData.text(
          current.slowmodeSeconds == event.seconds ? before : current,
        ),
        _reasonOf(e, '슬로우 모드를 바꾸지 못했어요.'),
      );
    }
  }

  Future<void> _onBitrateChanged(
    ChannelPreferenceBitrateChanged event,
    Emitter<ChannelPreferenceState> emit,
  ) => _changeVoice(
    emit,
    failure: '비트레이트를 바꾸지 못했어요.',
    apply: (voice) => voice.bitrate == event.bitrate
        ? null
        : voice.copyWith(bitrate: event.bitrate),
    // 그사이 다른 값으로 다시 바꿨으면 그 값을 둔다. 정한 적 없던 값(null)으로는
    // copyWith 로 되돌릴 수 없어 새 객체로 만든다.
    revert: (voice, before) => voice.bitrate != event.bitrate
        ? voice
        : VoiceChannelPreference(
            bitrate: before.bitrate,
            maxParticipants: voice.maxParticipants,
          ),
    request: () => _preferenceRepository.updateVoiceChannel(
      channelId,
      bitrate: event.bitrate,
    ),
  );

  Future<void> _onMaxParticipantsChanged(
    ChannelPreferenceMaxParticipantsChanged event,
    Emitter<ChannelPreferenceState> emit,
  ) => _changeVoice(
    emit,
    failure: '최대 인원을 바꾸지 못했어요.',
    apply: (voice) => voice.maxParticipants == event.count
        ? null
        : voice.copyWith(maxParticipants: event.count),
    revert: (voice, before) => voice.maxParticipants != event.count
        ? voice
        : voice.copyWith(maxParticipants: before.maxParticipants),
    request: () => _preferenceRepository.updateVoiceChannel(
      channelId,
      maxParticipants: event.count,
    ),
  );

  /// [apply] 한 음성 설정을 먼저 보이고 [request] 를 보낸다. [apply] 가 null 이면 바뀐
  /// 게 없어 보내지 않는다. 실패하면 [revert] 로 그 항목만 되돌리고 [failure] 를
  /// 알린다. 그사이 같은 항목을 다시 바꿨으면 [revert] 가 그 값을 둔다.
  Future<void> _changeVoice(
    Emitter<ChannelPreferenceState> emit, {
    required String failure,
    required VoiceChannelPreference? Function(VoiceChannelPreference voice)
    apply,
    required VoiceChannelPreference Function(
      VoiceChannelPreference voice,
      VoiceChannelPreference before,
    )
    revert,
    required Future<Object?> Function() request,
  }) async {
    final before = _data?.voice;
    if (before == null) return;
    final applied = apply(before);
    if (applied == null) return;
    emit(ChannelPreferenceState.success(ChannelPreferenceData.voice(applied)));
    try {
      await request();
    } catch (e, s) {
      Logger.e(
        '음성 채널 설정 변경 실패',
        tag: 'ChannelPreference',
        error: e,
        stackTrace: s,
      );
      final current = _data?.voice;
      if (isClosed || current == null) return;
      _fail(
        emit,
        ChannelPreferenceData.voice(revert(current, before)),
        _reasonOf(e, failure),
      );
    }
  }

  /// 보관된 채널은 서버가 409 로 거절한다. 서버 사유는 `error` 키에 있어 공통 도우미가
  /// 읽지 못하므로 여기서 문구를 정한다.
  static String _reasonOf(Object error, String fallback) =>
      error is DioException && error.response?.statusCode == 409
      ? '보관된 채널은 설정을 바꿀 수 없어요.'
      : failureMessageOf(error, fallback)!;

  ChannelPreferenceData? get _data => switch (state) {
    AsyncSuccess<ChannelPreferenceData>(:final data) => data,
    _ => null,
  };

  /// 같은 사유로 연달아 실패해도 화면이 매번 알리게 사유 없는 상태를 먼저 낸다(같은
  /// 상태는 무시되므로).
  void _fail(
    Emitter<ChannelPreferenceState> emit,
    ChannelPreferenceData data,
    String error,
  ) {
    emit(ChannelPreferenceState.success(data));
    emit(ChannelPreferenceState.success(data.withError(error)));
  }
}
