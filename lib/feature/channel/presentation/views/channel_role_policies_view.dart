import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/base_scaffold.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../data/repositories/channel_repository.dart';
import '../../data/repositories/channel_role_policy_repository.dart';
import '../../domain/channel_permission_group.dart';
import '../../domain/channel_role_policy.dart';
import '../../domain/enums/permission_override.dart';
import '../blocs/channel_role_policies/channel_role_policies_bloc.dart';

/// 채널 권한 화면. 채널 설정의 `권한` 에서 들어온다.
///
/// 팀 역할 목록을 보이고, 역할을 누르면 그 역할의 권한마다 이 채널에서 허용·거부하거나
/// 역할 기본값을 따르게 고른다.
class ChannelRolePoliciesView extends StatelessWidget {
  const ChannelRolePoliciesView({required this.channelId, super.key});

  final int channelId;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<ChannelRolePoliciesBloc, ChannelRolePoliciesData>(
      create: (context) => ChannelRolePoliciesBloc(
        channelId: channelId,
        channelRepository: context.read<ChannelRepository>(),
        policyRepository: context.read<ChannelRolePolicyRepository>(),
      )..add(const ChannelRolePoliciesEvent.requested()),
      errorTitle: '채널 권한을 불러오지 못했어요',
      onRetry: (context) => context.read<ChannelRolePoliciesBloc>().add(
        const ChannelRolePoliciesEvent.requested(),
      ),
      builder: (context, data) {
        // 역할 화면이 위에 있어도 이 화면은 남아 있어, 실패는 여기서 한 번만 알린다.
        return BlocListener<ChannelRolePoliciesBloc, ChannelRolePoliciesState>(
          listenWhen: (previous, current) =>
              current is AsyncSuccess<ChannelRolePoliciesData> &&
              current.data.errorMessage != null,
          listener: (context, state) {
            final message = (state as AsyncSuccess<ChannelRolePoliciesData>)
                .data
                .errorMessage!;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          },
          child: SafeArea(
            child: Column(
              children: [
                SettingsHeader(title: '권한', onBack: () => context.pop()),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s16,
                      AppSpacing.s8,
                      AppSpacing.s16,
                      AppSpacing.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20,
                      children: [
                        Text(
                          '역할마다 이 채널에서 할 수 있는 일을 정해요. '
                          '정하지 않은 권한은 팀 역할 설정을 따라요.',
                          style: AppFont.subtextM.copyWith(
                            color: AppColors.neutral300,
                          ),
                        ),
                        if (data.roles.isEmpty)
                          const CoworkEmptyState(
                            icon: Icons.shield_outlined,
                            title: '팀 역할이 없어요',
                            description: '팀 설정에서 역할을 만든 뒤 채널 권한을 정해 주세요.',
                          )
                        else
                          SettingsSection(
                            title: '역할',
                            children: [
                              for (final role in data.roles)
                                SettingsTile(
                                  label: role.roleName,
                                  trailing: SettingsTrailingValue(
                                    value: role.isAdministrator
                                        ? '모두 허용'
                                        : role.overrides.isEmpty
                                        ? '기본'
                                        : '${role.overrides.length}개 변경',
                                  ),
                                  onTap: () => _openRole(context, role.roleId),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// [roleId] 역할의 권한 화면을 연다. 같은 Bloc 을 보므로 바꾼 값이 목록에도 바로 보인다.
  void _openRole(BuildContext context, int roleId) {
    final bloc = context.read<ChannelRolePoliciesBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: _RolePolicyPage(roleId: roleId),
        ),
      ),
    );
  }
}

/// 역할 하나의 채널 권한. 권한마다 거부·기본·허용을 고른다.
class _RolePolicyPage extends StatelessWidget {
  const _RolePolicyPage({required this.roleId});

  final int roleId;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      body: SafeArea(
        child: BlocBuilder<ChannelRolePoliciesBloc, ChannelRolePoliciesState>(
          builder: (context, state) {
            final data = switch (state) {
              AsyncSuccess<ChannelRolePoliciesData>(:final data) => data,
              _ => null,
            };
            final role = data?.roleOf(roleId);
            return Column(
              children: [
                SettingsHeader(
                  title: role?.roleName ?? '권한',
                  onBack: () => Navigator.of(context).pop(),
                ),
                if (data != null && role != null)
                  Expanded(
                    child: _RolePolicyBody(
                      role: role,
                      groups: data.groups,
                      saving: data.savingRoleIds.contains(roleId),
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: Text(
                        '역할을 찾을 수 없어요.',
                        style: AppFont.subtextM.copyWith(
                          color: AppColors.neutral300,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RolePolicyBody extends StatelessWidget {
  const _RolePolicyBody({
    required this.role,
    required this.groups,
    required this.saving,
  });

  final ChannelRolePolicy role;
  final List<ChannelPermissionGroup> groups;

  /// 저장하는 동안은 고를 수 없다. 서버가 정책을 통째로 바꿔서다.
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChannelRolePoliciesBloc>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      children: [
        if (role.isAdministrator)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s16),
            child: Text(
              '관리자 역할은 채널 권한 제한을 받지 않아 모든 권한이 늘 허용돼요.',
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
          ),
        for (final group in groups)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: SettingsSection(
              title: group.title,
              children: [
                for (final permission in group.permissions)
                  _PermissionRow(
                    permission: permission,
                    value: role.isAdministrator
                        ? PermissionOverride.allow
                        : role.overrideOf(permission.key),
                    roleAllows:
                        role.isAdministrator ||
                        role.basePermissions[permission.key] == true,
                    enabled: !saving && !role.isAdministrator,
                    onChanged: (value) => bloc.add(
                      ChannelRolePoliciesEvent.overrideChanged(
                        roleId: role.roleId,
                        key: permission.key,
                        value: value,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 권한 하나. 이름·설명 아래에 거부·기본·허용을 고르는 세그먼트를 둔다.
class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.permission,
    required this.value,
    required this.roleAllows,
    required this.enabled,
    required this.onChanged,
  });

  final ChannelPermission permission;
  final PermissionOverride value;

  /// 역할 기본값. `기본` 을 고르면 이 값을 따른다.
  final bool roleAllows;
  final bool enabled;
  final ValueChanged<PermissionOverride> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s4,
        children: [
          Text(
            permission.title,
            style: AppFont.subtextL.copyWith(color: AppColors.darkOnSurface),
          ),
          if (permission.description.isNotEmpty)
            Text(
              permission.description,
              style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
            ),
          const SizedBox(height: AppSpacing.s4),
          CoworkSegmentedControl<PermissionOverride>(
            segments: [
              const CoworkSegment(value: PermissionOverride.deny, label: '거부'),
              CoworkSegment(
                value: PermissionOverride.inherit,
                label: roleAllows ? '기본(허용)' : '기본(거부)',
              ),
              const CoworkSegment(value: PermissionOverride.allow, label: '허용'),
            ],
            groupValue: value,
            enabled: enabled,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
