import 'dart:async';

import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../../../shared/widgets/settings_section.dart';
import '../../../../shared/widgets/settings_tile.dart';
import '../../data/repositories/webhook_repository.dart';
import '../../domain/webhook.dart';
import '../blocs/channel_webhooks/channel_webhooks_bloc.dart';
import '../widgets/create_webhook_sheet.dart';
import 'webhook_detail_view.dart';

/// 채널 설정 `웹훅` 화면. 웹훅 목록과 만들기.
///
/// 웹은 목록 한 줄에 URL·활성 스위치·메뉴를 다 두지만, 폰에서는 줄이 좁아 목록에는 이름과
/// 상태만 두고 눌러서 상세로 들어간다. 상세는 이 화면의 Bloc 을 같이 쓴다.
///
/// 비밀키는 만들거나 보안 모드를 켠 응답에만 한 번 오므로, 받은 즉시 시트로 보여 주고
/// 어디에도 남기지 않는다.
class ChannelWebhooksView extends StatelessWidget {
  const ChannelWebhooksView({required this.channelId, super.key});

  final int channelId;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<ChannelWebhooksBloc, ChannelWebhooksData>(
      create: (context) => ChannelWebhooksBloc(
        context.read<WebhookRepository>(),
        channelId: channelId,
      )..add(const ChannelWebhooksEvent.requested()),
      errorTitle: '웹훅을 불러오지 못했어요',
      onRetry: (context) => context.read<ChannelWebhooksBloc>().add(
        const ChannelWebhooksEvent.requested(),
      ),
      appBar: CoworkAppBar.detail(title: '웹훅', onBack: () => context.pop()),
      builder: (context, data) =>
          _WebhooksBody(channelId: channelId, webhooks: data.webhooks),
    );
  }
}

class _WebhooksBody extends StatefulWidget {
  const _WebhooksBody({required this.channelId, required this.webhooks});

  final int channelId;
  final List<Webhook> webhooks;

  @override
  State<_WebhooksBody> createState() => _WebhooksBodyState();
}

class _WebhooksBodyState extends State<_WebhooksBody> {
  late final StreamSubscription<String> _messages;
  late final StreamSubscription<WebhookSecret> _secrets;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ChannelWebhooksBloc>();
    _messages = bloc.messages.listen(_showSnackBar);
    // 상세 화면에서 보안 모드를 켜도 여기서 받아 맨 위에 띄운다.
    _secrets = bloc.secrets.listen(
      (secret) => _showSecret(secret.webhookName, secret.secret),
    );
  }

  @override
  void dispose() {
    _messages.cancel();
    _secrets.cancel();
    super.dispose();
  }

  void _showSnackBar(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _showSecret(String webhookName, String secret) async {
    if (!mounted) return;
    await _WebhookSecretSheet.show(context, webhookName, secret);
  }

  Future<void> _create() async {
    final bloc = context.read<ChannelWebhooksBloc>();
    final issued = await CreateWebhookSheet.show(context, widget.channelId);
    if (issued == null || bloc.isClosed) return;
    bloc.add(ChannelWebhooksEvent.added(issued.webhook));
    if (issued.secret case final secret?) {
      await _showSecret(issued.webhook.name, secret);
    } else {
      _showSnackBar('웹훅을 만들었어요.');
    }
  }

  void _open(Webhook webhook) {
    final bloc = context.read<ChannelWebhooksBloc>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: WebhookDetailView(webhookId: webhook.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final webhooks = widget.webhooks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s32,
      ),
      children: [
        Text(
          '외부 서비스가 이 채널에 메시지를 보낼 수 있어요.',
          style: AppFont.subtextS.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.s12),
        SizedBox(
          width: double.infinity,
          child: CoworkButton(label: '웹훅 만들기', onPressed: _create),
        ),
        const SizedBox(height: AppSpacing.s20),
        if (webhooks.isEmpty)
          const CoworkEmptyState(
            icon: Icons.webhook,
            title: '아직 웹훅이 없어요',
            description: '웹훅을 만들어 외부 서비스의 알림을 받아 보세요.',
          )
        else
          SettingsSection(
            title: '웹훅 ${webhooks.length}개',
            children: [
              for (final webhook in webhooks)
                SettingsTile(
                  icon: Icons.webhook,
                  label: webhook.name,
                  trailing: _WebhookStatus(webhook: webhook),
                  onTap: () => _open(webhook),
                ),
            ],
          ),
      ],
    );
  }
}

/// 목록 줄 오른쪽의 보안·꺼짐 표시와 화살표.
class _WebhookStatus extends StatelessWidget {
  const _WebhookStatus({required this.webhook});

  final Webhook webhook;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s6,
      children: [
        if (webhook.isSecure)
          const CoworkBadge(label: '보안', color: CoworkBadgeColor.brand),
        if (!webhook.isActive) const CoworkBadge(label: '꺼짐'),
        const Icon(Icons.chevron_right, size: 18, color: AppColors.neutral300),
      ],
    );
  }
}

/// 새로 받은 비밀키를 한 번만 보여 주는 시트.
///
/// 서버는 비밀키를 다시 보여 주지 않아, 실수로 닫히지 않게 `확인` 으로만 닫는다. 값은
/// 화면에 그대로 보이므로 복사 버튼과 함께 비밀이라는 안내를 둔다. 시트가 스낵바를 덮어서
/// 복사했다는 표시는 버튼 문구로 한다.
class _WebhookSecretSheet extends StatefulWidget {
  const _WebhookSecretSheet({required this.webhookName, required this.secret});

  final String webhookName;
  final String secret;

  static Future<void> show(
    BuildContext context,
    String webhookName,
    String secret,
  ) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) =>
        _WebhookSecretSheet(webhookName: webhookName, secret: secret),
  );

  @override
  State<_WebhookSecretSheet> createState() => _WebhookSecretSheetState();
}

class _WebhookSecretSheetState extends State<_WebhookSecretSheet> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.secret));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CreateSheet(
      title: '비밀키를 저장해 주세요',
      dismissible: false,
      children: [
        Text(
          '${widget.webhookName} 웹훅의 비밀키예요. 지금 한 번만 보여 드리고 다시 볼 수 '
          '없어요. 안전한 곳에 보관하고, 실행 요청의 X-Webhook-Secret 헤더로 보내 주세요.',
          style: AppFont.subtextS.copyWith(color: colors.onSurfaceVariant),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.s12),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.r10),
          ),
          child: SelectableText(
            widget.secret,
            style: AppFont.subtextM.copyWith(color: colors.onSurface),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: CoworkButton(
            label: _copied ? '복사했어요' : '비밀키 복사',
            variant: CoworkButtonVariant.weak,
            color: CoworkButtonColor.neutral,
            onPressed: _copy,
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: CoworkButton(
            label: '확인',
            size: CoworkButtonSize.large,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
