import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/command_bloc.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../data/model/responses/project_response.dart';
import '../../data/repositories/github_repo_repository.dart';

/// 내가 참여한 프로젝트를 읽는 [CommandBloc].
typedef _Projects = CommandBloc<void, List<ProjectResponse>>;

/// 이슈 탭 `저장소 관리`. 저장소를 연결할 프로젝트를 고른다.
///
/// 고르면 그 프로젝트의 저장소 화면으로 간다. 돌아오면 이슈 탭이 대상 저장소를 다시 읽는다.
class GithubProjectsView extends StatelessWidget {
  const GithubProjectsView({super.key});

  static const _chevron = Icon(
    Icons.chevron_right,
    size: 18,
    color: AppColors.neutral300,
  );

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<_Projects, List<ProjectResponse>>(
      create: (context) {
        final repos = context.read<GithubRepoRepository>();
        return _Projects((_) => repos.fetchMyProjects(), tag: 'GithubRepo')
          ..add(const CommandEvent<void>.run(null));
      },
      errorTitle: '프로젝트를 불러오지 못했어요',
      onRetry: (context) =>
          context.read<_Projects>().add(const CommandEvent<void>.run(null)),
      builder: (context, projects) => SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsHeader(title: '저장소 관리', onBack: () => context.pop()),
            Expanded(
              child: projects.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.s16),
                        child: CoworkEmptyState(
                          icon: Icons.folder_off_outlined,
                          title: '참여한 프로젝트가 없어요',
                          description: '프로젝트에 참여하면 GitHub 저장소를 연결할 수 있어요.',
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s8,
                        AppSpacing.s16,
                        AppSpacing.s16,
                      ),
                      child: SettingsSection(
                        title: '프로젝트',
                        children: [
                          for (final project in projects)
                            SettingsTile(
                              label: project.name,
                              trailing: _chevron,
                              onTap: () => context.push(
                                '/issues/repos/project',
                                extra: project,
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
