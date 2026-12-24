import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../shared/domain/profile_entity.dart';
import '../../../../shared/utils/chat_author.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/team_repository.dart';

/// 소유권을 받을 수 있는 멤버(나를 뺀 팀 멤버)를 읽는 [CommandBloc]. 인자는 없다.
typedef _LoadMembers = CommandBloc<void, List<ProfileEntity>>;

/// 소유권을 넘길 팀 멤버를 고르는 바텀시트. 고른 멤버를 돌려준다.
///
/// 누구에게 넘기는지 이름으로 골라야 해서, 이름을 못 읽으면 목록 대신 다시 시도를
/// 보인다. 넘기기 전 확인은 시트를 닫은 뒤 다이얼로그가 받는다.
class TransferOwnerSheet extends StatelessWidget {
  const TransferOwnerSheet({super.key});

  /// 시트를 띄우고 고른 멤버를 돌려준다. 고르지 않고 닫으면 null.
  static Future<ProfileEntity?> show(
    BuildContext context, {
    required int teamId,
  }) {
    final teams = context.read<TeamRepository>();
    final profiles = context.read<ProfileRepository>();
    return CreateSheet.show<ProfileEntity>(
      context,
      (_) => BlocProvider(
        create: (_) => _LoadMembers(
          (_) => _candidatesOf(teamId, teams: teams, profiles: profiles),
          tag: 'Team',
        )..add(const CommandRun<void>(null)),
        child: const TransferOwnerSheet(),
      ),
    );
  }

  /// [teamId] 팀에서 나를 뺀 멤버를 이름과 함께 읽는다.
  static Future<List<ProfileEntity>> _candidatesOf(
    int teamId, {
    required TeamRepository teams,
    required ProfileRepository profiles,
  }) async {
    final membersRequest = teams.fetchMembers(teamId);
    final myIdRequest = profiles.fetchMyId();
    await Future.wait([membersRequest, myIdRequest], eagerError: true);
    final myId = await myIdRequest;
    final userIds = [
      for (final member in await membersRequest)
        if (member.userId != myId) member.userId,
    ];
    if (userIds.isEmpty) return const [];
    final names = {
      for (final user in await profiles.fetchDisplayNames(userIds))
        user.id: user.displayName,
    };
    return _distinguishable([
      for (final id in userIds) chatAuthorOf(id, names[id] ?? ''),
    ]);
  }

  /// 이름을 못 읽었거나 같은 이름이 또 있으면 이름에 id 를 붙인다. 되돌릴 수 없는
  /// 일이라 목록과 확인창에서 누구인지 가려낼 수 있어야 한다.
  static List<ProfileEntity> _distinguishable(List<ProfileEntity> members) => [
    for (final member in members)
      if (isUnknownChatAuthor(member) ||
          members.any((m) => m.id != member.id && m.name == member.name))
        ProfileEntity(
          id: member.id,
          name: '${member.name} (ID ${member.id})',
          avatarInitial: member.avatarInitial,
          avatarUrl: member.avatarUrl,
        )
      else
        member,
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_LoadMembers>().state;
    final colors = context.colors;

    return CreateSheet(
      title: '소유권 이전',
      children: [
        Text(
          '팀 소유권을 넘길 멤버를 골라 주세요.',
          style: AppFont.subtextM.copyWith(color: colors.onSurfaceVariant),
        ),
        ...switch (state) {
          AsyncSuccess(:final data) when data.isEmpty => [
            Text(
              '소유권을 받을 다른 멤버가 없어요.',
              style: AppFont.subtextM.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
          AsyncSuccess(:final data) => [
            for (final member in data) _MemberRow(member: member),
          ],
          AsyncFailure(:final message) => [
            CreateSheetError(
              title: '멤버를 불러오지 못했어요',
              message: message ?? '잠시 후 다시 시도해 주세요.',
            ),
            CoworkButton(
              label: '다시 시도',
              variant: CoworkButtonVariant.weak,
              color: CoworkButtonColor.neutral,
              onPressed: () => context.read<_LoadMembers>().add(
                const CommandRun<void>(null),
              ),
            ),
          ],
          AsyncInitial() ||
          AsyncLoading() => const [CoworkLoadingPane(height: 96)],
        },
      ],
    );
  }
}

/// 멤버 한 명. 누르면 그 멤버를 돌려주며 시트를 닫는다.
class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final ProfileEntity member;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(member),
      // 행 전체를 누를 수 있게 위아래 여백까지 터치 영역에 넣는다.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            CoworkAvatar(
              initials: member.avatarInitial,
              backgroundColor: AppColors.neutral700,
              foregroundColor: AppColors.white,
            ),
            Expanded(
              child: Text(
                member.name,
                style: AppFont.subtextL.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
