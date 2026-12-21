import 'package:cowork_design_system/design_system.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../shared/utils/client_message_id.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../data/model/requests/create_webhook_request.dart';
import '../../data/repositories/webhook_repository.dart';

/// 웹훅 생성 요청 하나를 실행하는 [CommandBloc].
typedef _CreateWebhook = CommandBloc<CreateWebhookRequest, IssuedWebhook>;

/// 웹훅 생성 바텀시트.
///
/// 이름과 보안 모드를 받는다. 만드는 동안은 입력과 닫기를 잠그고, 실패하면 입력값을 둔 채
/// 사유를 보여 준다. 성공하면 서버가 만든 웹훅과(보안 모드면) 비밀키를 돌려주며 닫힌다.
///
/// 같은 입력으로 다시 누르면 같은 `Idempotency-Key` 를 보낸다. 응답을 못 받았지만 서버는
/// 만들었을 때 웹훅이 두 개 생기지 않고, 처음 발급한 비밀키를 다시 받는다.
class CreateWebhookSheet extends StatefulWidget {
  const CreateWebhookSheet({super.key});

  /// 시트를 띄우고 만든 웹훅을 돌려준다. 만들지 않고 닫으면 null.
  static Future<IssuedWebhook?> show(BuildContext context, int channelId) {
    final repository = context.read<WebhookRepository>();
    return CreateSheet.show<IssuedWebhook>(
      context,
      (_) => BlocProvider(
        create: (_) => _CreateWebhook(
          _idempotent(
            (request, key) => repository.createWebhook(
              channelId,
              request,
              idempotencyKey: key,
            ),
          ),
          tag: 'Webhook',
        ),
        child: const CreateWebhookSheet(),
      ),
    );
  }

  /// 같은 요청을 다시 보내면 같은 키를 쓴다. 요청이 바뀌었거나, 409(키가 이미 다른
  /// 결과로 쓰였거나 폐기됨)를 받으면 새 키를 만든다.
  static Future<IssuedWebhook> Function(CreateWebhookRequest) _idempotent(
    Future<IssuedWebhook> Function(CreateWebhookRequest request, String key)
    send,
  ) {
    ({CreateWebhookRequest request, String key})? last;
    return (request) async {
      final key = last?.request == request ? last!.key : newClientMessageId();
      last = (request: request, key: key);
      try {
        return await send(request, key);
      } on DioException catch (e) {
        if (e.response?.statusCode == 409) last = null;
        rethrow;
      }
    };
  }

  @override
  State<CreateWebhookSheet> createState() => _CreateWebhookSheetState();
}

class _CreateWebhookSheetState extends State<CreateWebhookSheet> {
  String _name = '';
  bool _isSecure = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocConsumer<_CreateWebhook, AsyncState<IssuedWebhook>>(
      listener: (context, state) {
        if (state case AsyncSuccess(:final data)) {
          Navigator.of(context).pop(data);
        }
      },
      builder: (context, state) {
        // 성공 직후 닫히기 전 한 프레임도 잠가 둔다.
        final submitting = state is AsyncLoading || state is AsyncSuccess;
        final name = _name.trim();

        return CreateSheet(
          title: '새 웹훅',
          dismissible: !submitting,
          children: [
            CoworkTextField(
              labelText: '웹훅 이름',
              hintText: '메시지에 보낸 사람으로 보여요',
              enabled: !submitting,
              textInputAction: TextInputAction.done,
              onChanged: (value) => setState(() => _name = value),
            ),
            Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        '보안 모드',
                        style: AppFont.labelS.copyWith(color: colors.onSurface),
                      ),
                      Text(
                        '실행 요청에 X-Webhook-Secret 헤더로 비밀키를 보내야 해요. '
                        '비밀키는 만든 직후 한 번만 보여 드려요.',
                        style: AppFont.subtextS.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                CoworkSwitch(
                  value: _isSecure,
                  enabled: !submitting,
                  semanticLabel: '보안 모드',
                  onChanged: (value) => setState(() => _isSecure = value),
                ),
              ],
            ),
            if (state case AsyncFailure(:final message))
              CreateSheetError(
                title: '웹훅을 만들지 못했어요',
                message: message ?? '잠시 후 다시 시도해 주세요.',
              ),
            SizedBox(
              width: double.infinity,
              child: CoworkButton(
                label: submitting ? '만드는 중…' : '웹훅 만들기',
                size: CoworkButtonSize.large,
                enabled: name.isNotEmpty && !submitting,
                onPressed: () => context.read<_CreateWebhook>().add(
                  CommandEvent.run(
                    CreateWebhookRequest(name: name, isSecure: _isSecure),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
