import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/edit_text_sheet.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../domain/webhook.dart';
import '../blocs/channel_webhooks/channel_webhooks_bloc.dart';

/// 웹훅 하나의 상세. 실행 URL 복사, 이름·활성·보안 모드 변경, URL 재발급, 삭제.
///
/// 웹훅 목록 화면의 [ChannelWebhooksBloc] 을 받아 쓴다. 결과 문구와 새 비밀키는 목록
/// 화면이 받아 띄운다. 웹훅이 목록에서 빠지면(삭제) 닫힌다.
class WebhookDetailView extends StatelessWidget {
  const WebhookDetailView({required this.webhookId, super.key});

  final int webhookId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChannelWebhooksBloc, ChannelWebhooksState>(
      listenWhen: (previous, current) =>
          current is AsyncSuccess<ChannelWebhooksData> &&
          current.data.webhookOf(webhookId) == null,
      // 뒤로 가기로 이미 나가는 중이거나 위에 다이얼로그가 떠 있으면 닫지 않는다. 두 번
      // 닫혀 목록까지 사라지는 것을 막는다.
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        final data = switch (state) {
          AsyncSuccess(:final data) => data,
          _ => null,
        };
        final webhook = data?.webhookOf(webhookId);
        final busy = data?.busy.contains(webhookId) ?? false;
        // 답을 기다리는 동안은 나가지 않는다. 나가면 Bloc 이 닫혀 새 비밀키를 놓친다.
        return PopScope(
          canPop: !busy,
          child: Scaffold(
            appBar: CoworkAppBar.detail(
              title: webhook?.name ?? '웹훅',
              onBack: () => Navigator.of(context).maybePop(),
            ),
            body: webhook == null
                ? const SizedBox.shrink()
                : _DetailBody(webhook: webhook, busy: busy),
          ),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.webhook, required this.busy});

  final Webhook webhook;

  /// 이 웹훅에 보낸 요청의 답을 기다리는 중. 조작을 잠근다.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bloc = context.read<ChannelWebhooksBloc>();
    final id = webhook.id;

    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Text(
        text,
        style: AppFont.subtextS.copyWith(color: colors.onSurfaceVariant),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s32,
      ),
      children: [
        _UrlCard(url: webhook.url),
        note(
          'URL에 서명이 들어 있어, 아는 사람은 누구나 이 채널에 메시지를 보낼 수 있어요. '
          '비밀번호처럼 다뤄 주세요.',
        ),
        const SizedBox(height: AppSpacing.s20),
        SettingsSection(
          title: '설정',
          children: [
            SettingsTile(
              label: '이름',
              trailing: SettingsTrailingValue(value: webhook.name),
              onTap: busy
                  ? null
                  : () async {
                      final name = await EditTextSheet.show(
                        context,
                        title: '웹훅 이름',
                        initialText: webhook.name,
                        allowEmpty: false,
                        singleLine: true,
                      );
                      if (name != null && name != webhook.name) {
                        bloc.add(ChannelWebhooksEvent.renamed(id, name));
                      }
                    },
            ),
            SettingsTile(
              label: '활성',
              trailing: CoworkSwitch(
                value: webhook.isActive,
                enabled: !busy,
                semanticLabel: '활성',
                onChanged: (value) =>
                    bloc.add(ChannelWebhooksEvent.activeToggled(id, value)),
              ),
            ),
            SettingsTile(
              label: '보안 모드',
              trailing: CoworkSwitch(
                value: webhook.isSecure,
                enabled: !busy,
                semanticLabel: '보안 모드',
                onChanged: (value) => bloc.add(
                  ChannelWebhooksEvent.securityModeToggled(id, value),
                ),
              ),
            ),
          ],
        ),
        note(
          '꺼 두면 실행 요청을 받지 않아요. 보안 모드를 켜면 실행 요청에 '
          'X-Webhook-Secret 헤더로 비밀키를 보내야 하고, 켤 때 새 비밀키를 한 번만 보여 '
          '드려요. 보안 모드는 바꾼 뒤 잠시 동안 다시 바꿀 수 없어요.',
        ),
        const SizedBox(height: AppSpacing.s20),
        SettingsSection(
          title: '관리',
          children: [
            SettingsTile(
              label: '실행 URL 새로 발급',
              onTap: busy ? null : () => _rotate(context, bloc),
            ),
            SettingsTile(
              label: '웹훅 삭제',
              destructive: true,
              onTap: busy ? null : () => _delete(context, bloc),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _rotate(BuildContext context, ChannelWebhooksBloc bloc) async {
    final confirmed = await CoworkDialog.show(
      context,
      title: '실행 URL을 새로 발급할까요?',
      message: '지금 URL은 곧 더 이상 작동하지 않아요. 연결한 서비스의 URL도 새 URL로 바꿔 주세요.',
      confirmLabel: '새로 발급',
      cancelLabel: '취소',
    );
    if (confirmed ?? false) {
      bloc.add(ChannelWebhooksEvent.urlRotated(webhook.id));
    }
  }

  Future<void> _delete(BuildContext context, ChannelWebhooksBloc bloc) async {
    final confirmed = await CoworkDialog.show(
      context,
      title: '웹훅을 삭제할까요?',
      message: '${webhook.name} 웹훅이 삭제되고 되돌릴 수 없어요. 이 웹훅으로 보내는 메시지도 더 받지 않아요.',
      confirmLabel: '삭제',
      cancelLabel: '취소',
      confirmColor: CoworkButtonColor.danger,
    );
    if (confirmed ?? false) {
      bloc.add(ChannelWebhooksEvent.deleted(webhook.id));
    }
  }
}

/// 실행 URL 과 복사 버튼.
class _UrlCard extends StatelessWidget {
  const _UrlCard({required this.url});

  final String url;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('실행 URL을 복사했어요.')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s14,
        AppSpacing.s10,
        AppSpacing.s8,
        AppSpacing.s10,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.r10),
      ),
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '실행 URL',
                  style: AppFont.labelS.copyWith(color: colors.onSurface),
                ),
                Text(
                  url,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppFont.subtextS.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          CoworkIconButton(
            icon: Icons.copy_rounded,
            size: CoworkIconButtonSize.small,
            variant: CoworkIconButtonVariant.weak,
            color: CoworkIconButtonColor.neutral,
            semanticLabel: '실행 URL 복사',
            enabled: url.isNotEmpty,
            onPressed: () => _copy(context),
          ),
        ],
      ),
    );
  }
}
