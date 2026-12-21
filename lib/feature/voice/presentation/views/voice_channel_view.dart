import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/extensions/chat_avatar_color_mapping.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/livekit_voice_room.dart';
import '../../data/repositories/voice_repository.dart';
import '../../data/voice_room.dart';
import '../../domain/voice_participant.dart';
import '../blocs/voice_channel/voice_channel_bloc.dart';

/// 음성 채널 본문. 채널 화면 머리 아래에 들어간다.
///
/// 참여자 목록과 참여·나가기·마이크 버튼을 보인다. 통화는 이 화면에 묶여, 화면을
/// 닫으면 음성 채널에서도 나간다.
class VoiceChannelView extends StatelessWidget {
  const VoiceChannelView({
    required this.channelId,
    this.createRoom = LiveKitVoiceRoom.new,
    super.key,
  });

  final int channelId;

  /// 음성 방을 만드는 방법. 테스트에서 LiveKit 대신 가짜 방을 넣는다.
  final VoiceRoom Function() createRoom;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VoiceChannelBloc(
        channelId: channelId,
        voiceRepository: context.read<VoiceRepository>(),
        profileRepository: context.read<ProfileRepository>(),
        createRoom: createRoom,
      )..add(const VoiceChannelEvent.started()),
      child: BlocConsumer<VoiceChannelBloc, VoiceChannelState>(
        listenWhen: (previous, current) => current.errorMessage != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        builder: (context, state) => Column(
          children: [
            Expanded(child: _ParticipantList(state: state)),
            if (state.connection == VoiceConnection.connected &&
                !state.canSpeak)
              Text(
                '말하기 권한이 없어 듣기만 할 수 있어요',
                style: AppFont.subtextS.copyWith(color: AppColors.neutral300),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                AppSpacing.s24,
              ),
              child: _VoiceControls(state: state),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantList extends StatelessWidget {
  const _ParticipantList({required this.state});

  final VoiceChannelState state;

  @override
  Widget build(BuildContext context) {
    final participants = state.participants;
    if (participants.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s16),
          child: CoworkEmptyState(
            icon: Icons.headset_mic_outlined,
            title: '지금 음성 채널에 아무도 없어요',
            description: '참여하기를 눌러 대화를 시작해 보세요',
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s8,
            AppSpacing.s4,
            AppSpacing.s4,
          ),
          child: Text(
            state.connection == VoiceConnection.connected
                ? '참여 중 · ${participants.length}명'
                : '${participants.length}명이 대화 중',
            style: AppFont.subtextS.copyWith(color: AppColors.neutral300),
          ),
        ),
        for (final participant in participants)
          _ParticipantTile(participant: participant),
      ],
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.participant});

  final VoiceParticipant participant;

  @override
  Widget build(BuildContext context) {
    final name = participant.isMe
        ? '${participant.profile.name} (나)'
        : participant.profile.name;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        children: [
          // 말하는 사람은 아바타에 테두리를 둘러 보인다. 테두리 두께는 늘 같게 두어
          // 말할 때마다 줄이 흔들리지 않게 한다.
          Semantics(
            label: participant.speaking ? '말하는 중' : null,
            child: Container(
              key: ValueKey('voice-avatar-${participant.profile.id}'),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: participant.speaking
                      ? AppColors.green500
                      : Colors.transparent,
                ),
              ),
              child: CoworkAvatar(
                initials: participant.profile.avatarInitial,
                backgroundColor: participant.avatarColor.toColor(),
                foregroundColor: AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFont.subtextL.copyWith(color: AppColors.darkOnSurface),
            ),
          ),
          if (participant.muted)
            const Icon(
              Icons.mic_off,
              size: 18,
              color: AppColors.neutral300,
              semanticLabel: '마이크 꺼짐',
            ),
        ],
      ),
    );
  }
}

class _VoiceControls extends StatelessWidget {
  const _VoiceControls({required this.state});

  final VoiceChannelState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VoiceChannelBloc>();
    return switch (state.connection) {
      VoiceConnection.idle => SizedBox(
        width: double.infinity,
        child: CoworkButton(
          label: '참여하기',
          size: CoworkButtonSize.large,
          onPressed: () => bloc.add(const VoiceChannelEvent.joinRequested()),
        ),
      ),
      VoiceConnection.connecting => const SizedBox(
        width: double.infinity,
        child: CoworkButton(
          label: '연결 중',
          size: CoworkButtonSize.large,
          enabled: false,
        ),
      ),
      VoiceConnection.connected => Row(
        children: [
          CoworkIconButton(
            icon: state.micEnabled ? Icons.mic : Icons.mic_off,
            size: CoworkIconButtonSize.large,
            variant: state.micEnabled
                ? CoworkIconButtonVariant.weak
                : CoworkIconButtonVariant.fill,
            color: state.micEnabled
                ? CoworkIconButtonColor.neutral
                : CoworkIconButtonColor.danger,
            // 말하기 권한이 없으면 듣기만 한다.
            enabled: state.canSpeak,
            semanticLabel: state.micEnabled ? '마이크 끄기' : '마이크 켜기',
            onPressed: () => bloc.add(const VoiceChannelEvent.micToggled()),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: CoworkButton(
              label: '나가기',
              size: CoworkButtonSize.large,
              color: CoworkButtonColor.danger,
              onPressed: () =>
                  bloc.add(const VoiceChannelEvent.leaveRequested()),
            ),
          ),
        ],
      ),
    };
  }
}
