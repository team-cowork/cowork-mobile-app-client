import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../setting/data/preference_repository.dart';
import '../../../../setting/data/team_preference.dart';

part 'team_preference_event.dart';
part 'team_preference_state.dart';

/// 팀 세부 설정(태그 스팸 차단·닉네임 형식 안내) 화면 상태를 관리하는 Bloc.
///
/// 바꾸는 값은 먼저 화면에 반영하고, 바꾼 항목만 서버에 보낸다. 서버가 보낸 항목만
/// 바꾸므로 요청이 겹쳐도 서로의 값을 덮지 않는다. 실패하면 그 항목만 이전으로
/// 되돌리고 사유를 알린다. 그사이 같은 항목을 다시 바꿨으면 되돌리지 않는다.
class TeamPreferenceBloc
    extends Bloc<TeamPreferenceEvent, TeamPreferenceState> {
  TeamPreferenceBloc({
    required this.teamId,
    required PreferenceRepository preferenceRepository,
  }) : _repository = preferenceRepository,
       super(const TeamPreferenceState.initial()) {
    on<TeamPreferenceRequested>(_onLoad);
    on<TeamPreferenceTagSpamBlockToggled>(_onTagSpamBlockToggled);
    on<TeamPreferenceNicknameFormatToggled>(_onNicknameFormatToggled);
    on<TeamPreferenceNicknameExampleChanged>(_onNicknameExampleChanged);
  }

  final int teamId;
  final PreferenceRepository _repository;

  Future<void> _onLoad(
    TeamPreferenceRequested event,
    Emitter<TeamPreferenceState> emit,
  ) async {
    emit(const TeamPreferenceState.loading());
    try {
      final preference = await _repository.fetchTeam(teamId);
      emit(
        TeamPreferenceState.success(TeamPreferenceData(preference: preference)),
      );
    } catch (e, s) {
      Logger.e('팀 세부 설정 조회 실패', tag: 'TeamPreference', error: e, stackTrace: s);
      emit(TeamPreferenceState.failure(failureMessageOf(e)));
    }
  }

  Future<void> _onTagSpamBlockToggled(
    TeamPreferenceTagSpamBlockToggled event,
    Emitter<TeamPreferenceState> emit,
  ) => _change(
    emit,
    failure: '태그 스팸 차단을 바꾸지 못했어요.',
    apply: (p) => p.copyWith(tagSpamBlock: event.enabled),
    revert: (p, before) => p.tagSpamBlock != event.enabled
        ? p
        : p.copyWith(tagSpamBlock: before.tagSpamBlock),
    request: () => _repository.updateTeam(teamId, tagSpamBlock: event.enabled),
  );

  Future<void> _onNicknameFormatToggled(
    TeamPreferenceNicknameFormatToggled event,
    Emitter<TeamPreferenceState> emit,
  ) {
    final example = event.example?.trim();
    final newExample = example == null || example.isEmpty ? null : example;
    return _change(
      emit,
      failure: '닉네임 형식 안내를 바꾸지 못했어요.',
      apply: (p) => p.copyWith(
        nicknameFormatEnforced: event.enabled,
        nicknameFormatExample: newExample,
      ),
      // 그사이 같은 항목을 다시 바꿨으면 그 값을 둔다.
      revert: (p, before) {
        final reverted = p.nicknameFormatEnforced == event.enabled
            ? p.copyWith(nicknameFormatEnforced: before.nicknameFormatEnforced)
            : p;
        if (newExample == null || p.nicknameFormatExample != newExample) {
          return reverted;
        }
        return reverted.copyWith(
          nicknameFormatExample: before.nicknameFormatExample,
          clearExample: before.nicknameFormatExample == null,
        );
      },
      request: () => _repository.updateTeam(
        teamId,
        nicknameFormatEnforced: event.enabled,
        nicknameFormatExample: newExample,
      ),
    );
  }

  Future<void> _onNicknameExampleChanged(
    TeamPreferenceNicknameExampleChanged event,
    Emitter<TeamPreferenceState> emit,
  ) {
    final example = event.example.trim();
    // 서버는 공백만 있는 예시를 받지 않고, 예시를 지우는 방법도 없다.
    if (example.isEmpty) return Future.value();
    return _change(
      emit,
      failure: '닉네임 형식 예시를 바꾸지 못했어요.',
      apply: (p) => p.copyWith(nicknameFormatExample: example),
      revert: (p, before) => p.nicknameFormatExample != example
          ? p
          : p.copyWith(
              nicknameFormatExample: before.nicknameFormatExample,
              clearExample: before.nicknameFormatExample == null,
            ),
      request: () =>
          _repository.updateTeam(teamId, nicknameFormatExample: example),
    );
  }

  /// [apply] 한 설정을 먼저 보이고 [request] 를 보낸다. 실패하면 [revert] 로 그 항목만
  /// 되돌리고 [failure] 를 알린다.
  Future<void> _change(
    Emitter<TeamPreferenceState> emit, {
    required String failure,
    required TeamPreference Function(TeamPreference preference) apply,
    required TeamPreference Function(
      TeamPreference preference,
      TeamPreference before,
    )
    revert,
    required Future<Object?> Function() request,
  }) async {
    final before = _preference;
    if (before == null) return;
    _emit(emit, apply(before));
    try {
      await request();
    } catch (e, s) {
      Logger.e('팀 세부 설정 변경 실패', tag: 'TeamPreference', error: e, stackTrace: s);
      final current = _preference;
      if (isClosed || current == null) return;
      _emit(emit, revert(current, before), error: failureMessageOf(e, failure));
    }
  }

  TeamPreference? get _preference => switch (state) {
    AsyncSuccess<TeamPreferenceData>(:final data) => data.preference,
    _ => null,
  };

  /// [error] 가 있으면 같은 사유로 연달아 실패해도 화면이 매번 알리게 사유 없는 상태를
  /// 먼저 낸다(같은 상태는 무시되므로).
  void _emit(
    Emitter<TeamPreferenceState> emit,
    TeamPreference preference, {
    String? error,
  }) {
    final data = TeamPreferenceData(preference: preference);
    if (error != null) emit(TeamPreferenceState.success(data));
    emit(
      TeamPreferenceState.success(error == null ? data : data.withError(error)),
    );
  }
}
