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
      builder: (context, data) {
        final ambiguous = _ambiguousIdsOf(data.users);
        return BlocListener<BlockedUsersBloc, BlockedUsersState>(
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
                        showId: ambiguous.contains(user.id),
                        unblocking: data.unblocking.contains(user.id),
                        onUnblock: () => _confirmUnblock(
                          context,
                          user,
                          showId: ambiguous.contains(user.id),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }

  /// 이름만으로는 누구인지 알 수 없는 사용자 id. 이름을 못 읽었거나 같은 이름이 또
  /// 있으면 목록과 확인창에 id 를 함께 보여, 누구의 차단을 푸는지 가릴 수 있게 한다.
  /// 이름 조회(`/users/batch`)는 id·이름·닉네임만 주고, 닉네임은 비거나 겹칠 수 있어
  /// 늘 하나뿐인 id 를 쓴다.
  static Set<int> _ambiguousIdsOf(List<ProfileEntity> users) {
    final counts = <String, int>{};
    for (final user in users) {
      counts.update(user.name, (count) => count + 1, ifAbsent: () => 1);
    }
    return {
      for (final user in users)
        if (isUnknownChatAuthor(user) || counts[user.name]! > 1) user.id,
    };
  }

  static Future<void> _confirmUnblock(
    BuildContext context,
    ProfileEntity user, {
    required bool showId,
  }) async {
    final bloc = context.read<BlockedUsersBloc>();
    final name = showId ? '${user.name}(${_idLabelOf(user)})' : user.name;
    final confirmed = await CoworkDialog.show(
      context,
      title: '$name님의 차단을 풀까요?',
      message: '다시 이 사람이 보내는 DM을 받아요.',
      confirmLabel: '차단 해제',
      cancelLabel: '취소',
    );
    if (confirmed == true && !bloc.isClosed) {
      bloc.add(BlockedUsersEvent.unblocked(user.id));
    }
  }
}

String _idLabelOf(ProfileEntity user) => 'ID ${user.id}';

class _BlockedUserTile extends StatelessWidget {
  const _BlockedUserTile({
    required this.user,
    required this.showId,
    required this.unblocking,
    required this.onUnblock,
  });

  final ProfileEntity user;

  /// 이름 아래에 id 를 보일지. 이름만으로 구분할 수 없을 때 켠다.
  final bool showId;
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFont.subtextL.copyWith(
                    color: AppColors.darkOnSurface,
                  ),
                ),
                if (showId)
                  Text(
                    _idLabelOf(user),
                    style: AppFont.subtextS.copyWith(
                      color: AppColors.neutral300,
                    ),
                  ),
              ],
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
