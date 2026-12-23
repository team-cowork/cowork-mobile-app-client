import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/domain/profile_entity.dart';
import '../../../../shared/extensions/chat_avatar_color_mapping.dart';
import '../../../../shared/utils/chat_author.dart';
import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/dm_repository.dart';
import '../blocs/blocked_users/blocked_users_bloc.dart';

/// 차단한 사용자 목록. 설정 화면에서 들어와 차단을 푼다.
class BlockedUsersView extends StatelessWidget {
  const BlockedUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<BlockedUsersBloc, BlockedUsersData>(
      create: (context) => BlockedUsersBloc(
        dmRepository: context.read<DmRepository>(),
        profileRepository: context.read<ProfileRepository>(),
      )..add(const BlockedUsersEvent.requested()),
      errorTitle: '차단 목록을 불러오지 못했어요',
      onRetry: (context) => context.read<BlockedUsersBloc>().add(
        const BlockedUsersEvent.requested(),
      ),
      appBar: CoworkAppBar.detail(
        title: '차단한 사용자',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      builder: (context, data) =>
          BlocListener<BlockedUsersBloc, BlockedUsersState>(
            listenWhen: (previous, current) =>
                current is AsyncSuccess<BlockedUsersData> &&
                current.data.errorMessage != null,
            listener: (context, state) {
              final message =
                  (state as AsyncSuccess<BlockedUsersData>).data.errorMessage!;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(message)));
            },
            child: data.users.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.s16),
                      child: CoworkEmptyState(
                        icon: Icons.block,
                        title: '차단한 사용자가 없어요',
                        description: 'DM 대화 화면의 메뉴에서 차단할 수 있어요.',
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    children: [
                      for (final user in data.users)
                        _BlockedUserTile(
                          user: user,
                          unblocking: data.unblocking.contains(user.id),
                          onUnblock: () => _confirmUnblock(context, user),
                        ),
                    ],
                  ),
          ),
    );
  }

  static Future<void> _confirmUnblock(
    BuildContext context,
    ProfileEntity user,
  ) async {
    final bloc = context.read<BlockedUsersBloc>();
    final confirmed = await CoworkDialog.show(
      context,
      title: '${user.name}님의 차단을 풀까요?',
      message: '다시 이 사람이 보내는 DM을 받아요.',
      confirmLabel: '차단 해제',
      cancelLabel: '취소',
    );
    if (confirmed == true && !bloc.isClosed) {
      bloc.add(BlockedUsersEvent.unblocked(user.id));
    }
  }
}

class _BlockedUserTile extends StatelessWidget {
  const _BlockedUserTile({
    required this.user,
    required this.unblocking,
    required this.onUnblock,
  });

  final ProfileEntity user;
  final bool unblocking;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        children: [
          CoworkAvatar(
            initials: user.avatarInitial,
            backgroundColor: chatAvatarColorOf(user.id).toColor(),
            foregroundColor: AppColors.white,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFont.subtextL.copyWith(color: AppColors.darkOnSurface),
            ),
          ),
          CoworkButton(
            label: '차단 해제',
            variant: CoworkButtonVariant.weak,
            color: CoworkButtonColor.neutral,
            enabled: !unblocking,
            onPressed: onUnblock,
          ),
        ],
      ),
    );
  }
}
