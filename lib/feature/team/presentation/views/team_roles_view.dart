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
import '../../data/repositories/team_role_repository.dart';
import '../../domain/team_role.dart';
import '../blocs/team_roles/team_roles_bloc.dart';
import '../widgets/team_role_dot.dart';

/// 팀 역할 목록 화면. 팀 설정의 `역할 관리` 에서 들어온다.
///
/// 역할을 누르면 역할 상세로 가고, 돌아오면 바뀐 내용을 보이려고 목록을 다시 읽는다.
class TeamRolesView extends StatelessWidget {
  const TeamRolesView({required this.teamId, super.key});

  final int teamId;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<TeamRolesBloc, TeamRolesData>(
      create: (context) => TeamRolesBloc(
        teamId: teamId,
        teamRoleRepository: context.read<TeamRoleRepository>(),
      )..add(const TeamRolesEvent.requested()),
      errorTitle: '역할을 불러오지 못했어요',
      onRetry: (context) =>
          context.read<TeamRolesBloc>().add(const TeamRolesEvent.requested()),
      builder: (context, data) => BlocListener<TeamRolesBloc, TeamRolesState>(
        listenWhen: (previous, current) =>
            current is AsyncSuccess<TeamRolesData> &&
            current.data.errorMessage != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                (state as AsyncSuccess<TeamRolesData>).data.errorMessage!,
              ),
            ),
          ),
        child: SafeArea(
          child: Column(
            children: [
              SettingsHeader(title: '역할', onBack: () => context.pop()),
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
                      SettingsSection(
                        title: '역할 ${data.roles.length}개',
                        children: [
                          for (final role in data.roles)
                            _RoleTile(
                              role: role,
                              onTap: () => _openRole(context, role),
                            ),
                        ],
                      ),
                      SettingsSection(
                        title: '새 역할',
                        children: [
                          SettingsTile(
                            icon: Icons.add,
                            label: '역할 만들기',
                            trailing: data.creating
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.neutral300,
                                    ),
                                  )
                                : null,
                            onTap: data.creating
                                ? null
                                : () => _createRole(context),
                          ),
                        ],
                      ),
                      Text(
                        '위에 있을수록 높은 역할이에요.',
                        style: AppFont.subtextM.copyWith(
                          color: AppColors.neutral300,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createRole(BuildContext context) async {
    final bloc = context.read<TeamRolesBloc>();
    final name = await EditTextSheet.show(
      context,
      title: '새 역할 이름',
      initialText: '',
      allowEmpty: false,
      singleLine: true,
    );
    if (name != null && !bloc.isClosed) {
      bloc.add(TeamRolesEvent.created(name));
    }
  }

  Future<void> _openRole(BuildContext context, TeamRole role) async {
    final bloc = context.read<TeamRolesBloc>();
    await context.push<void>('/teams/$teamId/roles/${role.id}');
    if (!bloc.isClosed) bloc.add(const TeamRolesEvent.requested());
  }
}

/// 역할 한 줄. 색상·이름과, 기본·소유자 역할이면 그 표시.
class _RoleTile extends StatelessWidget {
  const _RoleTile({required this.role, required this.onTap});

  final TeamRole role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final note = role.isDefault
        ? '모든 멤버'
        : role.isOwner
        ? '소유자'
        : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s14),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            TeamRoleDot(colorHex: role.colorHex),
            Expanded(
              child: Text(
                role.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFont.subtextL.copyWith(
                  color: AppColors.darkOnSurface,
                ),
              ),
            ),
            if (note != null)
              SettingsTrailingValue(value: note)
            else
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.neutral300,
              ),
          ],
        ),
      ),
    );
  }
}
