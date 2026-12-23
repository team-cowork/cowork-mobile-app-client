import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/edit_text_sheet.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/model/team_role_mapping.dart';
import '../../data/repositories/team_repository.dart';
import '../../data/repositories/team_role_repository.dart';
import '../../domain/role_permission_group.dart';
import '../../domain/team_member.dart';
import '../../domain/team_role.dart';
import '../blocs/team_role_detail/team_role_detail_bloc.dart';
import '../blocs/team_role_failure_message.dart';
import '../widgets/team_action_dialog.dart';
import '../widgets/team_role_dot.dart';

/// 역할 상세 화면. 역할 목록에서 역할을 누르면 들어온다.
///
/// 이름·색상, 권한 스위치, 이 역할을 가진 멤버, 역할 삭제를 한 화면에 둔다. 바꾼 내용은
/// 바로 서버에 보내고, 서버가 처리하는 동안은 바꾸는 항목을 모두 잠근다.
///
/// - 기본 역할(`@everyone`): 이름을 바꾸거나 지울 수 없고, 모든 멤버에게 붙어 멤버 목록이
///   없다. 권한·색상은 바꿀 수 있다.
/// - 소유자 역할: 소유권을 넘길 때만 바뀌어 모두 읽기 전용이다.
///
/// 그 밖에 바꿀 수 있는지(내 역할보다 낮은지, 내가 가진 권한인지)는 서버가 판단하고,
/// 거절하면 사유를 알린다.
class TeamRoleDetailView extends StatelessWidget {
  const TeamRoleDetailView({
    required this.teamId,
    required this.roleId,
    super.key,
  });

  final int teamId;
  final int roleId;

  static const _chevron = Icon(
    Icons.chevron_right,
    size: 18,
    color: AppColors.neutral300,
  );

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<TeamRoleDetailBloc, TeamRoleDetailData>(
      create: (context) => TeamRoleDetailBloc(
        teamId: teamId,
        roleId: roleId,
        teamRoleRepository: context.read<TeamRoleRepository>(),
        teamRepository: context.read<TeamRepository>(),
        profileRepository: context.read<ProfileRepository>(),
      )..add(const TeamRoleDetailEvent.requested()),
      errorTitle: '역할을 불러오지 못했어요',
      onRetry: (context) => context.read<TeamRoleDetailBloc>().add(
        const TeamRoleDetailEvent.requested(),
      ),
      builder: (context, data) {
        final role = data.role;
        // 서버가 처리하는 동안은 다른 변경을 받지 않는다.
        final editable = !role.isOwner && !data.saving;

        return BlocListener<TeamRoleDetailBloc, TeamRoleDetailState>(
          listenWhen: (previous, current) =>
              current is AsyncSuccess<TeamRoleDetailData> &&
              current.data.errorMessage != null,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  (state as AsyncSuccess<TeamRoleDetailData>)
                      .data
                      .errorMessage!,
                ),
              ),
            ),
          child: SafeArea(
            child: Column(
              children: [
                SettingsHeader(title: role.name, onBack: () => context.pop()),
                if (data.saving)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.neutral300,
                    backgroundColor: Colors.transparent,
                  ),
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
                        if (role.isOwner)
                          _note('소유자 역할은 바꿀 수 없어요. 소유권을 넘기면 새 소유자에게 옮겨 가요.')
                        else if (role.isDefault)
                          _note('기본 역할의 권한은 팀의 모든 멤버에게 적용돼요.'),
                        _displaySection(context, role, editable: editable),
                        for (final group in data.permissionGroups)
                          if (_visiblePermissions(group, role)
                              case final permissions
                              when permissions.isNotEmpty)
                            SettingsSection(
                              title: group.title,
                              children: [
                                for (final permission in permissions)
                                  _PermissionTile(
                                    permission: permission,
                                    allowed: role.allows(permission.key),
                                    onChanged: editable
                                        ? (allowed) => context
                                              .read<TeamRoleDetailBloc>()
                                              .add(
                                                TeamRoleDetailEvent.permissionChanged(
                                                  permission.key,
                                                  allowed: allowed,
                                                ),
                                              )
                                        : null,
                                  ),
                              ],
                            ),
                        if (!role.isDefault)
                          _membersSection(context, data, editable: editable),
                        if (!role.isDefault && !role.isOwner)
                          SettingsSection(
                            title: '위험 구역',
                            children: [
                              SettingsTile(
                                label: '역할 삭제',
                                destructive: true,
                                onTap: editable
                                    ? () => _deleteRole(context, role)
                                    : null,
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

  /// [group] 에서 [role] 에 보일 권한. 소유권 이양은 소유자 역할을 가르는 표시라 소유자
  /// 역할에서만 보인다. 다른 역할에서 켜면 서버가 거절한다.
  static List<RolePermission> _visiblePermissions(
    RolePermissionGroup group,
    TeamRole role,
  ) => [
    for (final permission in group.permissions)
      if (role.isOwner || permission.key != transferTeamOwnershipKey)
        permission,
  ];

  static Widget _note(String text) =>
      Text(text, style: AppFont.subtextM.copyWith(color: AppColors.neutral300));

  Widget _displaySection(
    BuildContext context,
    TeamRole role, {
    required bool editable,
  }) {
    final bloc = context.read<TeamRoleDetailBloc>();
    // 기본 역할 이름은 서버가 바꾸지 못하게 한다.
    final renamable = !role.isDefault && !role.isOwner;
    return SettingsSection(
      title: '표시',
      children: [
        SettingsTile(
          label: '역할 이름',
          trailing: renamable
              ? SettingsTrailingValue(value: role.name)
              : Text(
                  role.name,
                  style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
                ),
          onTap: editable && renamable
              ? () async {
                  final name = await EditTextSheet.show(
                    context,
                    title: '역할 이름',
                    initialText: role.name,
                    allowEmpty: false,
                    singleLine: true,
                  );
                  if (name != null && !bloc.isClosed) {
                    bloc.add(TeamRoleDetailEvent.renamed(name));
                  }
                }
              : null,
        ),
        SettingsTile(
          label: '색상',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s6,
            children: [
              TeamRoleDot(colorHex: role.colorHex, size: 16),
              if (!role.isOwner) _chevron,
            ],
          ),
          onTap: editable
              ? () async {
                  final colorHex = await _ColorSheet.show(
                    context,
                    selected: role.colorHex,
                  );
                  if (colorHex != null && !bloc.isClosed) {
                    bloc.add(TeamRoleDetailEvent.colorChanged(colorHex));
                  }
                }
              : null,
        ),
      ],
    );
  }

  Widget _membersSection(
    BuildContext context,
    TeamRoleDetailData data, {
    required bool editable,
  }) {
    final bloc = context.read<TeamRoleDetailBloc>();
    final holders = data.holders;
    final candidates = data.candidates;
    final everyone = [...holders, ...candidates];
    return SettingsSection(
      title: '멤버 ${holders.length}명',
      children: [
        for (final member in holders)
          SettingsTile(
            label: _nameOf(member, everyone),
            trailing: data.role.isOwner
                ? null
                : CoworkIconButton(
                    icon: Icons.close,
                    size: CoworkIconButtonSize.small,
                    variant: CoworkIconButtonVariant.ghost,
                    color: CoworkIconButtonColor.neutral,
                    enabled: editable,
                    semanticLabel: '${_nameOf(member, everyone)}에게서 역할 빼기',
                    onPressed: () => bloc.add(
                      TeamRoleDetailEvent.memberRemoved(member.userId),
                    ),
                  ),
          ),
        if (!data.role.isOwner && candidates.isNotEmpty)
          SettingsTile(
            icon: Icons.person_add_alt,
            label: '멤버 추가',
            onTap: editable
                ? () async {
                    final userId = await _MemberPickerSheet.show(
                      context,
                      members: candidates,
                      everyone: everyone,
                    );
                    if (userId != null && !bloc.isClosed) {
                      bloc.add(TeamRoleDetailEvent.memberAdded(userId));
                    }
                  }
                : null,
          ),
        if (holders.isEmpty && candidates.isEmpty)
          const SettingsTile(label: '팀에 멤버가 없어요.'),
      ],
    );
  }

  /// 역할을 지울지 묻고, 지웠으면 화면을 닫는다. 목록이 다시 읽는다.
  Future<void> _deleteRole(BuildContext context, TeamRole role) async {
    final repository = context.read<TeamRoleRepository>();
    final deleted = await TeamActionDialog.show(
      context,
      title: '역할을 삭제할까요?',
      message: '"${role.name}" 역할이 이 역할을 가진 멤버 모두에게서 빠지며, 되돌릴 수 없어요.',
      confirmLabel: '삭제',
      runningLabel: '삭제하는 중…',
      failureTitle: '역할을 삭제하지 못했어요.',
      action: () => repository.deleteRole(teamId, roleId),
      // 서버가 처리하다 거절한 사유도 보이게 역할 작업 문구로 바꾼다.
      messageOf: (e) => roleFailureMessageOf(e, '잠시 후 다시 시도해 주세요.'),
    );
    if (deleted && context.mounted) context.pop();
  }
}

/// [member] 를 [members] 안에서 가려낼 수 있는 이름. 이름을 못 읽었거나 같은 이름이 또
/// 있으면 id 를 붙여, 누구에게 역할을 주고 빼는지 알 수 있게 한다.
String _nameOf(TeamMember member, List<TeamMember> members) {
  final ambiguous =
      member.name.isEmpty ||
      members.any((m) => m.userId != member.userId && m.name == member.name);
  final name = member.name.isEmpty ? '알 수 없음' : member.name;
  return ambiguous ? '$name (ID ${member.userId})' : name;
}

/// 권한 한 줄. 이름·설명과 켜고 끄는 스위치.
class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.permission,
    required this.allowed,
    required this.onChanged,
  });

  final RolePermission permission;
  final bool allowed;

  /// null 이면 잠근다.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!allowed),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s14),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    permission.title,
                    style: AppFont.subtextL.copyWith(
                      color: AppColors.darkOnSurface,
                    ),
                  ),
                  if (permission.description.isNotEmpty)
                    Text(
                      permission.description,
                      style: AppFont.subtextS.copyWith(
                        color: AppColors.neutral300,
                      ),
                    ),
                ],
              ),
            ),
            CoworkSwitch(
              value: allowed,
              onChanged: onChanged,
              semanticLabel: permission.title,
            ),
          ],
        ),
      ),
    );
  }
}

/// 역할 색상을 고르는 시트. 고른 `#RRGGBB` 를 돌려주고, 닫으면 null.
class _ColorSheet extends StatelessWidget {
  const _ColorSheet({required this.selected});

  final String selected;

  /// 고를 수 있는 색. 서버는 `#RRGGBB` 면 무엇이든 받는다. 첫 색이 서버 기본값이다.
  static const _colors = [
    '#99AAB5',
    '#5865F2',
    '#3BA55C',
    '#57F287',
    '#1ABC9C',
    '#FEE75C',
    '#E67E22',
    '#ED4245',
    '#EB459E',
    '#9B59B6',
  ];

  static Future<String?> show(
    BuildContext context, {
    required String selected,
  }) => showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.neutral800,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _ColorSheet(selected: selected),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s16,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s16,
          children: [
            Text(
              '색상',
              style: AppFont.labelM.copyWith(color: AppColors.darkOnSurface),
            ),
            Wrap(
              spacing: AppSpacing.s12,
              runSpacing: AppSpacing.s12,
              children: [
                for (final colorHex in _colors)
                  Semantics(
                    button: true,
                    selected: colorHex == selected.toUpperCase(),
                    label: colorHex,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(colorHex),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: TeamRoleDot.colorOf(colorHex),
                          shape: BoxShape.circle,
                        ),
                        child: colorHex == selected.toUpperCase()
                            ? const Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 역할을 줄 멤버를 고르는 시트. 고른 멤버의 사용자 id 를 돌려주고, 닫으면 null.
class _MemberPickerSheet extends StatelessWidget {
  const _MemberPickerSheet({required this.members, required this.everyone});

  final List<TeamMember> members;

  /// 팀 멤버 모두. 이미 역할이 있는 사람과 이름이 같아도 가려낼 수 있게 한다.
  final List<TeamMember> everyone;

  static Future<int?> show(
    BuildContext context, {
    required List<TeamMember> members,
    required List<TeamMember> everyone,
  }) => showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.neutral800,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _MemberPickerSheet(members: members, everyone: everyone),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        // 멤버가 많아도 화면을 다 덮지 않게 높이를 묶고 안에서 스크롤한다.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s16,
                AppSpacing.s20,
                AppSpacing.s8,
              ),
              child: Text(
                '역할을 줄 멤버',
                style: AppFont.labelM.copyWith(color: AppColors.darkOnSurface),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                children: [
                  for (final member in members)
                    InkWell(
                      onTap: () => Navigator.of(context).pop(member.userId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s20,
                          vertical: AppSpacing.s12,
                        ),
                        child: Text(
                          _nameOf(member, everyone),
                          style: AppFont.subtextL.copyWith(
                            color: AppColors.darkOnSurface,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
