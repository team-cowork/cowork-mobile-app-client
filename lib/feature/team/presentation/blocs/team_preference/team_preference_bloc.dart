import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../core/utils/pending_edits.dart';
import '../../../../setting/data/preference_repository.dart';
import '../../../../setting/data/team_preference.dart';

part 'team_preference_event.dart';
part 'team_preference_state.dart';

/// 팀 세부 설정(태그 스팸 차단·닉네임 형식 안내) 화면 상태를 관리하는 Bloc.
///
/// 바꾸는 값은 먼저 화면에 반영하고, 바꾼 항목만 서버에 차례로 보낸다. 실패하면 그
/// 변경만 빼고 사유를 알린다.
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

  /// 불러온 설정과 처리 중인 변경. 불러오기 전에는 null 이다.
  PendingEdits<TeamPreference>? _edits;

  Future<void> _onLoad(
    TeamPreferenceRequested event,
    Emitter<TeamPreferenceState> emit,
  ) async {
    emit(const TeamPreferenceState.loading());
    try {
      final preference = await _repository.fetchTeam(teamId);
      _edits = PendingEdits(preference);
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
      request: () =>
          _repository.updateTeam(teamId, nicknameFormatExample: example),
    );
  }

  /// [apply] 한 설정을 먼저 보이고 [request] 를 보낸다. 실패하면 그 변경만 빼고
  /// [failure] 를 알린다.
  Future<void> _change(
    Emitter<TeamPreferenceState> emit, {
    required String failure,
    required TeamPreference Function(TeamPreference preference) apply,
    required Future<void> Function() request,
  }) async {
    final edits = _edits;
    if (edits == null) return;
    final result = edits.submit(apply, request);
    _emit(emit, edits.shown);
    try {
      await result;
    } catch (e, s) {
      Logger.e('팀 세부 설정 변경 실패', tag: 'TeamPreference', error: e, stackTrace: s);
      if (isClosed) return;
      _emit(emit, edits.shown, error: failureMessageOf(e, failure));
    }
  }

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
