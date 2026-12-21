import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/settings_header.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/message_repository.dart';
import '../../domain/chat_message.dart';
import '../blocs/pinned_messages/pinned_messages_bloc.dart';
import '../widgets/chat_message_row.dart';

/// 채널에 고정된 메시지 목록. 메시지를 누르면 그 id 를 돌려주며 닫아, 채널 화면이
/// 그 메시지로 옮겨 가게 한다.
class PinnedMessagesView extends StatelessWidget {
  const PinnedMessagesView({required this.channelId, super.key});

  final int channelId;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<PinnedMessagesBloc, List<ChatMessage>>(
      create: (context) => PinnedMessagesBloc(
        channelId: channelId,
        messageRepository: context.read<MessageRepository>(),
        profileRepository: context.read<ProfileRepository>(),
      )..add(const PinnedMessagesEvent.requested()),
      errorTitle: '고정된 메시지를 불러오지 못했어요',
      onRetry: (context) => context.read<PinnedMessagesBloc>().add(
        const PinnedMessagesEvent.requested(),
      ),
      builder: (context, messages) => SafeArea(
        child: Column(
          children: [
            SettingsHeader(title: '고정된 메시지', onBack: () => context.pop()),
            Expanded(
              child: messages.isEmpty
                  ? const Center(
                      child: CoworkEmptyState(
                        icon: Icons.push_pin_outlined,
                        title: '고정된 메시지가 없어요',
                        description: '메시지를 길게 눌러 고정할 수 있어요.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16,
                        vertical: AppSpacing.s8,
                      ),
                      itemCount: messages.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.s18),
                      itemBuilder: (context, index) => ChatMessageRow(
                        message: messages[index],
                        onTap: () => context.pop(messages[index].id),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
