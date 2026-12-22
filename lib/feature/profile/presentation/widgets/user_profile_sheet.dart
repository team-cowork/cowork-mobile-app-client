import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../shared/extensions/chat_avatar_color_mapping.dart';
import '../../../../shared/utils/chat_author.dart';
import '../../../../shared/utils/initial.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../../chat/data/repositories/dm_repository.dart';
import '../../data/profile_store.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/profile.dart';
import '../blocs/user_profile/user_profile_bloc.dart';

/// 상대 id 로 DM 채널을 여는(없으면 만드는) 요청 하나를 실행하는 [CommandBloc].
typedef _OpenDm = CommandBloc<int, int>;

/// 다른 사용자의 프로필 바텀시트.
///
/// 웹은 누른 자리 옆에 팝오버를, 데스크톱은 DM 옆에 프로필 패널을 띄운다. 폰은 화면이
/// 좁아 아래에서 올라오는 시트로 보인다. 이름·상태·소개·사진을 보이고, `메시지 보내기`로
/// 그 사람과의 DM 을 연다. 내 프로필이면 DM 대신 `프로필 편집`으로 이어 준다.
class UserProfileSheet extends StatelessWidget {
  const UserProfileSheet({
    required this.userId,
    this.currentChannelId,
    super.key,
  });

  final int userId;

  /// 지금 보고 있는 채널. 그 채널이 이 사람과의 DM 이면 같은 대화를 또 열지 않고
  /// 시트만 닫는다.
  final int? currentChannelId;

  /// [userId] 의 프로필 시트를 띄운다. 시트에서 고른 화면(DM·프로필 편집)으로 간다.
  static Future<void> show(
    BuildContext context,
    int userId, {
    int? currentChannelId,
  }) async {
    final profiles = context.read<ProfileRepository>();
    final dms = context.read<DmRepository>();
    final location = await CreateSheet.show<String>(
      context,
      (_) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                UserProfileBloc(profiles, userId: userId)
                  ..add(const UserProfileEvent.requested()),
          ),
          BlocProvider(create: (_) => _OpenDm(dms.openConversation, tag: 'Dm')),
        ],
        child: UserProfileSheet(
          userId: userId,
          currentChannelId: currentChannelId,
        ),
      ),
    );
    if (location != null && context.mounted) context.push(location);
  }

  /// [userId] 의 프로필을 여는 콜백. 사람이 아닌 작성자(웹훅·시스템)라 id 가 없으면
  /// null 이라 눌러도 아무 일도 없다.
  static VoidCallback? opener(
    BuildContext context,
    int? userId, {
    int? currentChannelId,
  }) => userId == null
      ? null
      : () => show(context, userId, currentChannelId: currentChannelId);

  bool get _isMe => ProfileStore.instance.currentUserId == userId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserProfileBloc, UserProfileState>(
      builder: (context, state) => switch (state) {
        AsyncSuccess(:final data) => _Loaded(
          profile: data,
          isMe: _isMe,
          currentChannelId: currentChannelId,
        ),
        AsyncFailure(:final message) => CreateSheet(
          title: '프로필',
          children: [
            CoworkErrorState(
              title: '프로필을 불러오지 못했어요',
              description: message ?? '잠시 후 다시 시도해 주세요.',
              retryLabel: '다시 시도',
              onRetry: () => context.read<UserProfileBloc>().add(
                const UserProfileEvent.requested(),
              ),
            ),
          ],
        ),
        _ => const CreateSheet(title: '프로필', children: [CoworkLoadingPane()]),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.profile,
    required this.isMe,
    required this.currentChannelId,
  });

  final UserProfile profile;
  final bool isMe;
  final int? currentChannelId;

  /// DM 대화 화면 주소. 채널 이름이 늘 `DM` 이라 상대 이름을 함께 넘긴다.
  String _dmLocation(int channelId) => Uri(
    path: '/chat/channel/$channelId',
    queryParameters: {
      'dm': '',
      if (profile.name.isNotEmpty) 'dmName': profile.name,
    },
  ).toString();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocConsumer<_OpenDm, AsyncState<int>>(
      listener: (context, state) {
        if (state case AsyncSuccess(:final data)) {
          // 이미 그 대화 안이면 같은 화면을 또 쌓지 않고 시트만 닫는다.
          Navigator.of(
            context,
          ).pop(data == currentChannelId ? null : _dmLocation(data));
        }
      },
      builder: (context, state) {
        // 성공 직후 닫히기 전 한 프레임도 잠가 둔다.
        final opening = state is AsyncLoading || state is AsyncSuccess;

        return CreateSheet(
          title: '프로필',
          dismissible: !opening,
          children: [
            Row(
              spacing: AppSpacing.s16,
              children: [
                _Avatar(profile: profile),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s4,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFont.titleM.copyWith(color: colors.onSurface),
                      ),
                      if (profile.subtitle.isNotEmpty)
                        Text(
                          profile.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.subtextM.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      Text(
                        profile.status.label,
                        style: AppFont.labelXs.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (profile.statusMessage.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppRadius.r10),
                ),
                child: Text(
                  profile.statusMessage,
                  style: AppFont.subtextM.copyWith(color: colors.onSurface),
                ),
              ),
            if (profile.description.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  Text(
                    '소개',
                    style: AppFont.labelXs.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    profile.description,
                    style: AppFont.subtextL.copyWith(color: colors.onSurface),
                  ),
                ],
              ),
            if (profile.metaChips.isNotEmpty)
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final label in profile.metaChips)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.outlineVariant),
                        borderRadius: BorderRadius.circular(AppRadius.r14),
                      ),
                      child: Text(
                        label,
                        style: AppFont.subtextS.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            if (state case AsyncFailure(:final message))
              CreateSheetError(
                title: '대화를 열지 못했어요',
                message: message ?? '잠시 후 다시 시도해 주세요.',
              ),
            SizedBox(
              width: double.infinity,
              // 내 프로필은 나에게 DM 을 보낼 수 없어, 프로필 탭처럼 편집으로 이어 준다.
              child: isMe
                  ? CoworkButton(
                      label: '프로필 편집',
                      size: CoworkButtonSize.large,
                      variant: CoworkButtonVariant.weak,
                      color: CoworkButtonColor.neutral,
                      onPressed: () =>
                          Navigator.of(context).pop('/profile/edit'),
                    )
                  : CoworkButton(
                      label: opening ? '대화를 여는 중…' : '메시지 보내기',
                      size: CoworkButtonSize.large,
                      enabled: !opening,
                      onPressed: () => context.read<_OpenDm>().add(
                        CommandEvent.run(profile.id),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// 프로필 사진. 없거나 못 받으면 채팅과 같은 색의 이니셜 아바타로 보인다.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.profile});

  static const double _size = 64;

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final fallback = CoworkAvatar(
      initials: profile.name.isEmpty ? '?' : initialOf(profile.name),
      size: _size,
      backgroundColor: chatAvatarColorOf(profile.id).toColor(),
      foregroundColor: AppColors.white,
    );
    final image = profile.avatarUrl.isEmpty
        ? fallback
        : ClipOval(
            child: Image.network(
              profile.avatarUrl,
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
          );

    return Stack(
      children: [
        image,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: profile.status.dotColor,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.surface, width: 3),
            ),
          ),
        ),
      ],
    );
  }
}
