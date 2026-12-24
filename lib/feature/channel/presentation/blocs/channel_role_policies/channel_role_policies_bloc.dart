import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../data/repositories/channel_repository.dart';
import '../../../data/repositories/channel_role_policy_repository.dart';
import '../../../domain/channel_permission_group.dart';
import '../../../domain/channel_role_policy.dart';
import '../../../domain/enums/permission_override.dart';

part 'channel_role_policies_event.dart';
part 'channel_role_policies_state.dart';

/// 채널 권한 화면 상태를 관리하는 Bloc. 역할마다 이 채널에서 권한을 허용·거부하거나
/// 역할 기본값을 따르게 둔다.
///
/// 바꾼 값은 먼저 화면에 보이고 서버에 보낸다. 서버는 역할 정책을 통째로 바꾸므로, 보내기
/// 직전에 최신 정책을 읽어 바꾼 권한 하나만 고친다. 그러지 않으면 화면을 연 뒤 다른
/// 관리자가 저장한 값을 지운다. 서버에 버전 검사가 없어 읽기와 저장 사이의 짧은 틈은 남는다.
/// 한 역할의 저장이 끝날 때까지 그 역할의 다른 변경은 받지 않는다. 거절되면 서버 정책을 다시
/// 읽어 맞추고, 못 읽으면 이전 값으로 되돌린다. 결과를 모르면(시간 초과) 그대로 둔다.
class ChannelRolePoliciesBloc
    extends Bloc<ChannelRolePoliciesEvent, ChannelRolePoliciesState> {
  ChannelRolePoliciesBloc({
    required this.channelId,
    required ChannelRepository channelRepository,
    required ChannelRolePolicyRepository policyRepository,
  }) : _channelRepository = channelRepository,
       _policyRepository = policyRepository,
       super(const ChannelRolePoliciesState.initial()) {
    on<ChannelRolePoliciesRequested>(_onLoad);
    on<ChannelRolePolicyOverrideChanged>(_onOverrideChanged);
  }

  final int channelId;
  final ChannelRepository _channelRepository;
  final ChannelRolePolicyRepository _policyRepository;

  Future<void> _onLoad(
    ChannelRolePoliciesRequested event,
    Emitter<ChannelRolePoliciesState> emit,
  ) async {
    emit(const ChannelRolePoliciesState.loading());
    try {
      final channel = await _channelRepository.fetchChannel(channelId);
      final teamId = channel.teamId;
      if (teamId == null) {
        emit(const ChannelRolePoliciesState.failure('팀 채널에서만 권한을 정할 수 있어요.'));
        return;
      }
      final rolesRequest = _policyRepository.fetchRolePolicies(
        teamId,
        channelId,
      );
      final groupsRequest = _policyRepository.fetchPermissionGroups(
        channel.type,
      );
      await Future.wait([rolesRequest, groupsRequest], eagerError: true);
      emit(
        ChannelRolePoliciesState.success(
          ChannelRolePoliciesData(
            roles: await rolesRequest,
            groups: await groupsRequest,
          ),
        ),
      );
    } catch (e, s) {
      Logger.e(
        '채널 권한 조회 실패',
        tag: 'ChannelRolePolicies',
        error: e,
        stackTrace: s,
      );
      emit(ChannelRolePoliciesState.failure(failureMessageOf(e)));
    }
  }

  Future<void> _onOverrideChanged(
    ChannelRolePolicyOverrideChanged event,
    Emitter<ChannelRolePoliciesState> emit,
  ) async {
    final data = _data;
    final role = data?.roleOf(event.roleId);
    if (data == null || role == null) return;
    if (data.savingRoleIds.contains(role.roleId)) return;
    if (role.overrideOf(event.key) == event.value) return;

    _replace(
      emit,
      role.roleId,
      role.overridesWith(event.key, event.value),
      saving: true,
    );
    final ChannelRolePolicy latest;
    try {
      final server = await _policyRepository.fetchOverrides(channelId);
      latest = role.withOverrides(server[role.roleId] ?? const {});
    } catch (e, s) {
      Logger.e(
        '채널 권한 최신 값 조회 실패',
        tag: 'ChannelRolePolicies',
        error: e,
        stackTrace: s,
      );
      if (isClosed) return;
      _replace(
        emit,
        role.roleId,
        role.overrides,
        saving: false,
        error: _failureMessageOf(e),
      );
      return;
    }
    if (isClosed) return;
    // 다른 관리자가 이미 같은 값으로 바꿨으면 보낼 것이 없다.
    if (latest.overrideOf(event.key) == event.value) {
      _replace(emit, role.roleId, latest.overrides, saving: false);
      return;
    }

    final before = latest.overrides;
    final sending = latest.overridesWith(event.key, event.value);
    _replace(emit, role.roleId, sending, saving: true);
    try {
      final saved = await _policyRepository.savePolicy(
        channelId,
        role.roleId,
        sending,
      );
      if (isClosed) return;
      _replace(emit, role.roleId, saved, saving: false);
    } catch (e, s) {
      Logger.e(
        '채널 권한 변경 실패',
        tag: 'ChannelRolePolicies',
        error: e,
        stackTrace: s,
      );
      // 결과를 모르면 늦게 반영될 수 있어 보낸 값을 그대로 둔다.
      if (e is ChannelRolePolicyFailure &&
          e.kind == ChannelRolePolicyFailureKind.timedOut) {
        if (isClosed) return;
        _replace(
          emit,
          role.roleId,
          sending,
          saving: false,
          error: _failureMessageOf(e),
        );
        return;
      }
      // 거절됐으면 서버 값을 다시 읽어 맞춘다. 못 읽으면 보내기 전 값으로 돌린다.
      final server = await _serverOverrides();
      if (isClosed) return;
      _replace(
        emit,
        role.roleId,
        server == null ? before : server[role.roleId] ?? const {},
        saving: false,
        error: _failureMessageOf(e),
      );
    }
  }

  /// [roleId] 역할의 정책을 [overrides] 로 바꿔 보인다. [saving] 이면 저장 중으로 둔다.
  ///
  /// [error] 가 있으면 같은 사유로 연달아 실패해도 화면이 매번 알리게 사유 없는 상태를
  /// 먼저 낸다(같은 상태는 무시되므로).
  void _replace(
    Emitter<ChannelRolePoliciesState> emit,
    int roleId,
    Map<String, bool> overrides, {
    required bool saving,
    String? error,
  }) {
    final current = _data;
    if (current == null) return;
    final data = current.copyWith(
      roles: [
        for (final role in current.roles)
          role.roleId == roleId ? role.withOverrides(overrides) : role,
      ],
      savingRoleIds: saving
          ? {...current.savingRoleIds, roleId}
          : ({...current.savingRoleIds}..remove(roleId)),
    );
    if (error != null) emit(ChannelRolePoliciesState.success(data));
    emit(
      ChannelRolePoliciesState.success(
        error == null ? data : data.withError(error),
      ),
    );
  }

  /// 서버에 있는 이 채널의 역할 정책. 못 읽으면 null.
  Future<Map<int, Map<String, bool>>?> _serverOverrides() async {
    try {
      return await _policyRepository.fetchOverrides(channelId);
    } catch (e, s) {
      Logger.e(
        '채널 권한 다시 조회 실패',
        tag: 'ChannelRolePolicies',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  static String _failureMessageOf(Object error) => switch (error) {
    ChannelRolePolicyFailure(kind: ChannelRolePolicyFailureKind.timedOut) =>
      '권한 변경이 아직 끝나지 않았어요. 잠시 후 다시 확인해 주세요.',
    ChannelRolePolicyFailure(:final detail) => detail ?? '권한을 바꾸지 못했어요.',
    _ => failureMessageOf(error, '권한을 바꾸지 못했어요.')!,
  };

  ChannelRolePoliciesData? get _data => switch (state) {
    AsyncSuccess<ChannelRolePoliciesData>(:final data) => data,
    _ => null,
  };
}
