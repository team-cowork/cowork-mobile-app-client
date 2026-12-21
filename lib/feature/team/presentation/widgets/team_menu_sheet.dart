import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

class TeamMenuSheet extends StatelessWidget {
  const TeamMenuSheet({
    required this.teamName,
    this.canInviteMembers = true,
    this.canCreateChannels = true,
    this.canCreateProjects = true,
    this.onOpenSettings,
    this.onInviteMembers,
    this.onCreateChannel,
    this.onCreateProject,
    this.onReorder,
    this.onLeaveTeam,
    super.key,
  });

  final String teamName;

  /// '멤버 초대' 를 보일지. 초대 권한(`manage_invites`)이 없으면 숨긴다.
  final bool canInviteMembers;

  /// '채널 만들기' 를 보일지. 채널 생성 권한(`manage_channels`)이 없으면 숨긴다.
  final bool canCreateChannels;

  /// '카테고리 만들기' 를 보일지. 프로젝트 생성 권한(`manage_projects`)이 없으면 숨긴다.
  final bool canCreateProjects;

  /// '팀 설정' 을 눌렀을 때. 시트가 닫힌 뒤에 불린다.
  final VoidCallback? onOpenSettings;

  /// '멤버 초대' 를 눌렀을 때. 시트가 닫힌 뒤에 불린다.
  final VoidCallback? onInviteMembers;

  /// '채널 만들기' 를 눌렀을 때. 시트가 닫힌 뒤에 불린다.
  final VoidCallback? onCreateChannel;

  /// '카테고리 만들기' 를 눌렀을 때. 시트가 닫힌 뒤에 불린다.
  final VoidCallback? onCreateProject;

  /// '순서 편집' 을 눌렀을 때. 시트가 닫힌 뒤에 불린다. null 이면 항목을 숨긴다.
  ///
  /// 재정렬 권한은 채널·프로젝트마다 따로라 미리 가리지 않는다. 권한이 없으면 저장할 때
  /// 서버가 403 으로 막는다.
  final VoidCallback? onReorder;

  /// '팀 나가기' 를 눌렀을 때. 시트가 닫힌 뒤에 불린다.
  ///
  /// null 이면 항목을 숨긴다. 소유자는 소유권을 넘기기 전엔 나갈 수 없다.
  final VoidCallback? onLeaveTeam;

  static const double _sheetRadius = 20;

  static Future<void> show(
    BuildContext context, {
    required String teamName,
    bool canInviteMembers = true,
    bool canCreateChannels = true,
    bool canCreateProjects = true,
    VoidCallback? onOpenSettings,
    VoidCallback? onInviteMembers,
    VoidCallback? onCreateChannel,
    VoidCallback? onCreateProject,
    VoidCallback? onReorder,
    VoidCallback? onLeaveTeam,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.neutral800,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
      ),
      builder: (_) => TeamMenuSheet(
        teamName: teamName,
        canInviteMembers: canInviteMembers,
        canCreateChannels: canCreateChannels,
        canCreateProjects: canCreateProjects,
        onOpenSettings: onOpenSettings,
        onInviteMembers: onInviteMembers,
        onCreateChannel: onCreateChannel,
        onCreateProject: onCreateProject,
        onReorder: onReorder,
        onLeaveTeam: onLeaveTeam,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.s8,
          bottom: AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              decoration: BoxDecoration(
                color: AppColors.neutral400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s6,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      teamName,
                      style: AppFont.labelM.copyWith(
                        color: AppColors.darkOnSurface,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(
                      AppIcon.close,
                      size: 24,
                      color: AppColors.neutral300,
                    ),
                  ),
                ],
              ),
            ),
            _MenuRow(emoji: '⚙️', label: '팀 설정', onSelected: onOpenSettings),
            if (canInviteMembers)
              _MenuRow(emoji: '➕', label: '멤버 초대', onSelected: onInviteMembers),
            if (canCreateChannels)
              _MenuRow(
                emoji: '#',
                label: '채널 만들기',
                onSelected: onCreateChannel,
              ),
            if (canCreateProjects)
              _MenuRow(
                emoji: '📁',
                label: '카테고리 만들기',
                onSelected: onCreateProject,
              ),
            if (onReorder case final onReorder?)
              _MenuRow(emoji: '↕️', label: '순서 편집', onSelected: onReorder),
            // '알림 설정' 은 뺐다. 서버에 "이 팀에 대한 내 알림" API 가 없다(#150).
            if (onLeaveTeam case final onLeaveTeam?) ...[
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.neutral600,
              ),
              _MenuRow(
                emoji: '🚪',
                label: '팀 나가기',
                destructive: true,
                onSelected: onLeaveTeam,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.emoji,
    required this.label,
    this.onSelected,
    this.destructive = false,
  });

  final String emoji;
  final String label;

  /// 시트를 닫은 뒤에 불린다. 없으면 닫히기만 한다.
  final VoidCallback? onSelected;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        onSelected?.call();
      },
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Row(
          spacing: AppSpacing.s14,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            Text(
              label,
              style: AppFont.labelS.copyWith(
                color: destructive ? AppColors.red400 : AppColors.darkOnSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
