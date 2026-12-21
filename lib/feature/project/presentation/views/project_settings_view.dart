import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/chat_socket.dart';
import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/edit_text_sheet.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../team/presentation/widgets/team_action_dialog.dart';
import '../../data/repositories/project_repository.dart';
import '../../domain/project_settings.dart';
import '../blocs/project_settings/project_settings_bloc.dart';

/// 프로젝트 설정 화면. 홈에서 프로젝트 그룹 이름을 길게 눌러 들어온다.
///
/// 이름·설명을 바꾸고, 볼 수 있는 멤버를 보고, 프로젝트를 지운다. 지우면 true 로
/// 닫혀 홈이 프로젝트 목록을 다시 읽는다. 권한이 없으면 서버가 거절한 사유를 알린다.
class ProjectSettingsView extends StatelessWidget {
  const ProjectSettingsView({required this.projectId, super.key});

  final int projectId;

  static const _chevron = Icon(
    Icons.chevron_right,
    size: 18,
    color: AppColors.neutral300,
  );

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<ProjectSettingsBloc, ProjectSettingsData>(
      create: (context) => ProjectSettingsBloc(
        projectId: projectId,
        projectRepository: context.read<ProjectRepository>(),
        profileRepository: context.read<ProfileRepository>(),
        socket: context.read<ChatSocket>(),
      )..add(const ProjectSettingsEvent.requested()),
      errorTitle: '프로젝트 설정을 불러오지 못했어요',
      onRetry: (context) => context.read<ProjectSettingsBloc>().add(
        const ProjectSettingsEvent.requested(),
      ),
      builder: (context, data) {
        final bloc = context.read<ProjectSettingsBloc>();
        final settings = data.settings;

        return MultiBlocListener(
          listeners: [
            BlocListener<ProjectSettingsBloc, ProjectSettingsState>(
              listenWhen: (previous, current) =>
                  current is AsyncSuccess<ProjectSettingsData> &&
                  current.data.errorMessage != null,
              listener: (context, state) => _showSnackBar(
                context,
                (state as AsyncSuccess<ProjectSettingsData>).data.errorMessage!,
              ),
            ),
            BlocListener<ProjectSettingsBloc, ProjectSettingsState>(
              listenWhen: (previous, current) =>
                  current is AsyncSuccess<ProjectSettingsData> &&
                  current.data.closedReason != null &&
                  (previous is! AsyncSuccess<ProjectSettingsData> ||
                      previous.data.closedReason == null),
              listener: (context, state) => _close(
                context,
                (state as AsyncSuccess<ProjectSettingsData>).data.closedReason!,
              ),
            ),
          ],
          child: SafeArea(
            child: Column(
              children: [
                SettingsHeader(title: '프로젝트 설정', onBack: () => context.pop()),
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
                        _ProjectInfo(
                          name: settings.name,
                          description: settings.description,
                        ),
                        SettingsSection(
                          title: '일반',
                          children: [
                            SettingsTile(
                              label: '프로젝트 이름',
                              trailing: SettingsTrailingValue(
                                value: settings.name,
                              ),
                              onTap: () async {
                                final name = await EditTextSheet.show(
                                  context,
                                  title: '프로젝트 이름',
                                  initialText: settings.name,
                                  allowEmpty: false,
                                  singleLine: true,
                                );
                                if (name != null) {
                                  bloc.add(
                                    ProjectSettingsEvent.nameChanged(name),
                                  );
                                }
                              },
                            ),
                            SettingsTile(
                              label: '프로젝트 설명',
                              trailing: _chevron,
                              onTap: () async {
                                final description = await EditTextSheet.show(
                                  context,
                                  title: '프로젝트 설명',
                                  initialText: settings.description,
                                  allowEmpty: true,
                                );
                                if (description != null) {
                                  bloc.add(
                                    ProjectSettingsEvent.descriptionChanged(
                                      description,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        // 앱에는 아직 멤버 관리가 없어 보기만 한다.
                        if (settings.members.isNotEmpty)
                          SettingsSection(
                            title: '멤버 ${settings.members.length}명',
                            children: [
                              for (final member in settings.members)
                                SettingsTile(label: member.name),
                            ],
                          ),
                        SettingsSection(
                          title: '위험 구역',
                          children: [
                            SettingsTile(
                              label: '프로젝트 삭제',
                              destructive: true,
                              onTap: () => _deleteProject(context, settings),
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

  /// 프로젝트를 지울지 묻고, 지웠으면 true 로 화면을 닫는다.
  Future<void> _deleteProject(
    BuildContext context,
    ProjectSettings settings,
  ) async {
    final repository = context.read<ProjectRepository>();
    final deleted = await TeamActionDialog.show(
      context,
      title: '프로젝트를 삭제할까요?',
      message: '"${settings.name}" 프로젝트가 삭제되며, 되돌릴 수 없어요.',
      confirmLabel: '삭제',
      runningLabel: '삭제하는 중…',
      failureTitle: '프로젝트를 삭제하지 못했어요.',
      action: () => repository.deleteProject(projectId),
    );
    // 그사이 소켓 삭제 이벤트로 이미 닫혔으면 아래 화면을 닫지 않는다.
    if (deleted && context.mounted && ModalRoute.of(context)!.isCurrent) {
      context.pop(true);
    }
  }

  /// 프로젝트를 더는 볼 수 없어 사유를 알리고 이 화면을 닫는다. 위에 띄운 시트·
  /// 다이얼로그도 함께 닫는다.
  static void _close(BuildContext context, String reason) {
    final route = ModalRoute.of(context);
    // 이미 닫히는 중이면(직접 지워 닫은 직후 소켓 이벤트가 온 경우) 아래 화면을 닫지 않는다.
    if (route == null || !route.isActive) return;
    _showSnackBar(context, reason);
    final navigator = Navigator.of(context);
    navigator.popUntil((other) => other == route);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go('/');
    }
  }

  static void _showSnackBar(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
}

/// 맨 위의 프로젝트 아이콘·이름·설명.
class _ProjectInfo extends StatelessWidget {
  const _ProjectInfo({required this.name, required this.description});

  final String name;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.neutral700,
            borderRadius: BorderRadius.circular(AppRadius.r12),
          ),
          child: const Icon(
            Icons.folder_outlined,
            size: AppSize.iconLarge,
            color: AppColors.neutral300,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              Text(
                name,
                style: AppFont.labelM.copyWith(color: AppColors.darkOnSurface),
              ),
              if (description.isNotEmpty)
                Text(
                  description,
                  style: AppFont.subtextM.copyWith(color: AppColors.neutral300),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
