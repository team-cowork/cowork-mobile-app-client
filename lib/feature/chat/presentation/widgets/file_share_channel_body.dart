import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/chat_socket.dart';
import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/logger.dart';
import '../../../../shared/domain/upload_file.dart';
import '../../../../shared/utils/external_url.dart';
import '../../../../shared/utils/file_picking.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../data/repositories/chat_file_repository.dart';
import '../../data/repositories/message_repository.dart';
import '../../domain/channel_file.dart';
import '../../domain/chat_message.dart';
import '../blocs/channel_files/channel_files_bloc.dart';
import '../blocs/channel_message/channel_message_bloc.dart';
import '../utils/attachment_labels.dart';
import '../utils/attachment_opener.dart';

/// 파일 공유 채널의 본문. 올라온 파일을 최신순으로 보여 주고, 파일을 올리면 첨부
/// 메시지로 보낸다.
///
/// 올리기는 채널 대화 Bloc([ChannelMessageBloc])이 채팅 첨부와 같은 길(업로드 주소 →
/// 스토리지 PUT → 확인 → 메시지 전송)로 한다. 진행률·실패·다시 보내기도 그쪽 상태를
/// 그대로 쓰므로, 이 위젯은 [ChannelMessageBloc] 아래에 있어야 한다.
class FileShareChannelBody extends StatelessWidget {
  const FileShareChannelBody({
    required this.channelId,
    required this.uploads,
    this.openUrl = launchExternally,
    this.pickFiles = pickUploadFiles,
    super.key,
  });

  final int channelId;

  /// 내가 올리는 중이거나 올리지 못한 파일 메시지. 오래된 것부터.
  final List<ChatMessage> uploads;

  /// 파일 주소를 여는 방법. 테스트에서 바꾼다.
  final UrlOpener openUrl;

  /// 올릴 파일을 고르는 방법. 테스트에서 바꾼다.
  final UploadFilesPicker pickFiles;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChannelFilesBloc(
        channelId: channelId,
        fileRepository: context.read<ChatFileRepository>(),
        profileRepository: context.read<ProfileRepository>(),
        socket: context.read<ChatSocket>(),
      )..add(const ChannelFilesEvent.requested()),
      child: _FileShareContent(
        channelId: channelId,
        uploads: uploads,
        openUrl: openUrl,
        pickFiles: pickFiles,
      ),
    );
  }
}

class _FileShareContent extends StatefulWidget {
  const _FileShareContent({
    required this.channelId,
    required this.uploads,
    required this.openUrl,
    required this.pickFiles,
  });

  final int channelId;
  final List<ChatMessage> uploads;
  final UrlOpener openUrl;
  final UploadFilesPicker pickFiles;

  @override
  State<_FileShareContent> createState() => _FileShareContentState();
}

class _FileShareContentState extends State<_FileShareContent> {
  /// 아래 끝에서 이만큼 남으면 미리 이전 파일을 부른다.
  static const _loadMoreExtent = 400.0;

  late final _opener = AttachmentOpener(
    repository: context.read<MessageRepository>(),
    open: widget.openUrl,
  );

  /// 파일을 골라 올린다. 한 메시지에 붙일 수 있는 수를 넘으면 나눠서 보낸다.
  Future<void> _upload() async {
    final List<UploadFile> files;
    try {
      files = await widget.pickFiles();
    } catch (e, s) {
      Logger.e('올릴 파일 선택 실패', tag: 'Chat', error: e, stackTrace: s);
      if (mounted) _notify(context, '고른 파일을 읽지 못했어요.');
      return;
    }
    if (!mounted || files.isEmpty) return;
    final bloc = context.read<ChannelMessageBloc>();
    const max = ChannelMessageBloc.maxAttachments;
    for (var start = 0; start < files.length; start += max) {
      bloc.add(
        ChannelMessageEvent.sent(
          '',
          files: files.sublist(start, (start + max).clamp(0, files.length)),
        ),
      );
    }
  }

  Future<void> _open(ChannelFile file) async {
    final failure = await _opener.open(
      widget.channelId,
      file.messageId,
      file.attachmentIndex,
    );
    if (failure != null && mounted) _notify(context, failure);
  }

  Future<void> _delete(ChannelFile file) async {
    final bloc = context.read<ChannelFilesBloc>();
    final confirmed = await CoworkDialog.show(
      context,
      title: '파일을 삭제할까요?',
      // 서버는 파일이 붙은 메시지를 통째로 지운다.
      message: '같이 올린 파일도 함께 삭제되고, 되돌릴 수 없어요.',
      confirmLabel: '삭제',
      cancelLabel: '취소',
      confirmColor: CoworkButtonColor.danger,
    );
    if (confirmed ?? false) bloc.add(ChannelFilesEvent.deleted(file.id));
  }

  bool _onScroll(ScrollNotification notification, ChannelFileList data) {
    if (data.hasMore &&
        !data.loadingMore &&
        notification.metrics.extentAfter < _loadMoreExtent) {
      context.read<ChannelFilesBloc>().add(
        const ChannelFilesEvent.moreRequested(),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: BlocConsumer<ChannelFilesBloc, ChannelFilesState>(
            listenWhen: (previous, current) =>
                current is AsyncSuccess<ChannelFileList> &&
                current.data.errorMessage != null,
            listener: (context, state) => _notify(
              context,
              (state as AsyncSuccess<ChannelFileList>).data.errorMessage!,
            ),
            builder: (context, state) => switch (state) {
              AsyncFailure<ChannelFileList>(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: CoworkErrorState(
                    title: '파일 목록을 불러오지 못했어요',
                    description: message ?? '잠시 후 다시 시도해 주세요.',
                    retryLabel: '다시 시도',
                    onRetry: () => context.read<ChannelFilesBloc>().add(
                      const ChannelFilesEvent.requested(),
                    ),
                  ),
                ),
              ),
              AsyncSuccess<ChannelFileList>(:final data) => _list(data),
              _ => const Center(child: CoworkLoadingPane()),
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            AppSpacing.s24,
          ),
          child: CoworkButton(
            label: '파일 올리기',
            size: CoworkButtonSize.large,
            onPressed: _upload,
          ),
        ),
      ],
    );
  }

  Widget _list(ChannelFileList data) {
    // 최근에 올린 것이 위에 오도록 뒤집는다. 파일 목록도 최신순이다.
    final uploads = widget.uploads.reversed.toList();
    // 불러온 파일을 다 지워도 이전 파일이 남아 있으면 더 보기를 둔다.
    if (uploads.isEmpty &&
        data.files.isEmpty &&
        !data.hasMore &&
        !data.loadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s16),
          child: CoworkEmptyState(
            icon: Icons.folder_open_outlined,
            title: '아직 올라온 파일이 없어요',
            description: '파일 올리기로 첫 파일을 공유해 보세요',
          ),
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) => _onScroll(notification, data),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          for (final upload in uploads) _UploadRow(message: upload),
          for (final file in data.files)
            _FileRow(
              key: ValueKey(file.id),
              file: file,
              deleting: data.deletingIds.contains(file.id),
              onTap: () => _open(file),
              onDelete: () => _delete(file),
            ),
          if (data.loadingMore)
            const CoworkLoadingPane(height: AppSize.componentLarge)
          // 목록이 화면보다 짧으면 스크롤이 없어 이어 읽지 못하므로 버튼도 둔다.
          else if (data.hasMore)
            Center(
              child: CoworkButton(
                label: '더 보기',
                variant: CoworkButtonVariant.weak,
                color: CoworkButtonColor.neutral,
                onPressed: () => context.read<ChannelFilesBloc>().add(
                  const ChannelFilesEvent.moreRequested(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 올라온 파일 하나. 누르면 연다. 내가 올린 파일이면 오른쪽에 삭제 버튼이 있다.
class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.deleting,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final ChannelFile file;
  final bool deleting;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          Expanded(
            child: CoworkAttachmentCard(
              filename: file.name,
              subtitle: [
                if (file.spoiler) '스포일러',
                file.uploaderName,
                file.uploadedAt,
                fileSizeLabel(file.size),
              ].join(' · '),
              icon: attachmentIconOf(file.mimeType),
              onTap: onTap,
            ),
          ),
          if (file.deletable)
            IconButton(
              tooltip: '파일 삭제',
              onPressed: deleting ? null : onDelete,
              icon: Icon(
                Icons.delete_outline,
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// 내가 올리는 중이거나 올리지 못한 파일 메시지 하나.
class _UploadRow extends StatelessWidget {
  const _UploadRow({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final upload = message.upload!;
    final name = attachmentsLabel(message.attachments);
    if (!upload.failed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        child: CoworkFileUploadProgress(
          filename: name,
          progress: upload.progress,
        ),
      );
    }
    final bloc = context.read<ChannelMessageBloc>();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          CoworkAttachmentCard(
            filename: name,
            subtitle: '올리지 못했어요',
            icon: Icons.error_outline,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.s8,
            children: [
              CoworkButton(
                label: '지우기',
                variant: CoworkButtonVariant.weak,
                color: CoworkButtonColor.neutral,
                onPressed: () =>
                    bloc.add(ChannelMessageEvent.discarded(message.id)),
              ),
              CoworkButton(
                label: '다시 올리기',
                variant: CoworkButtonVariant.weak,
                onPressed: () =>
                    bloc.add(ChannelMessageEvent.retried(message.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
