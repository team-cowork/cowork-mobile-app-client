import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../core/utils/command_bloc.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../data/model/requests/create_shared_account_request.dart';
import '../../data/model/requests/update_shared_account_request.dart';
import '../../data/repositories/shared_account_repository.dart';
import '../../domain/shared_account.dart';
import 'create_sheets.dart';
import 'shared_account_labels.dart';

/// 시트에 적은 값. 앞뒤 공백은 보낼 때 뗀다. 비밀번호는 그대로 보낸다.
typedef SharedAccountInput = ({
  SharedAccountProvider provider,
  String label,
  String identifier,
  String credential,
});

typedef _SaveAccount = CommandBloc<SharedAccountInput, SharedAccount>;

/// 공유 계정 등록·수정 바텀시트.
///
/// 등록은 서비스·아이디·비밀번호를, 수정은 아이디·비밀번호를 받는다. 서비스 종류는
/// 서버에서 바꿀 수 없어 수정 때는 고르지 않는다. 직접 적은 서비스면 이름도 고친다.
/// 수정 때 비밀번호 칸을 비워 두면 기존 비밀번호를 그대로 둔다.
///
/// 저장하는 동안 입력과 닫기를 잠그고, 실패하면 입력값을 둔 채 사유를 보인다.
/// 성공하면 서버가 돌려준 계정을 돌려주며 닫힌다.
class SharedAccountFormSheet extends StatefulWidget {
  const SharedAccountFormSheet({this.account, super.key});

  /// 고칠 계정. null 이면 새로 등록한다.
  final SharedAccount? account;

  /// 시트를 띄우고 저장한 계정을 돌려준다. 저장하지 않고 닫으면 null.
  static Future<SharedAccount?> show(
    BuildContext context, {
    required int channelId,
    SharedAccount? account,
  }) {
    final repository = context.read<SharedAccountRepository>();

    Future<SharedAccount> save(SharedAccountInput input) => switch (account) {
      null => repository.createAccount(channelId, createRequestOf(input)),
      final account => repository.updateAccount(
        channelId,
        account.id,
        updateRequestOf(account, input),
      ),
    };

    return CreateSheet.show<SharedAccount>(
      context,
      (_) => BlocProvider(
        create: (_) => _SaveAccount(save, tag: 'SharedAccount'),
        child: SharedAccountFormSheet(account: account),
      ),
    );
  }

  /// 등록 요청. 빈 칸은 보내지 않는다.
  @visibleForTesting
  static CreateSharedAccountRequest createRequestOf(SharedAccountInput input) =>
      CreateSharedAccountRequest.of(
        provider: input.provider,
        providerLabel: input.provider == SharedAccountProvider.custom
            ? _nonEmpty(input.label.trim())
            : null,
        accountIdentifier: _nonEmpty(input.identifier.trim()),
        credential: _nonEmpty(input.credential),
      );

  /// 수정 요청. 바뀐 값만 싣는다. 비밀번호는 적었을 때만 바꾼다.
  @visibleForTesting
  static UpdateSharedAccountRequest updateRequestOf(
    SharedAccount account,
    SharedAccountInput input,
  ) {
    final identifier = input.identifier.trim();
    final label = input.label.trim();
    return UpdateSharedAccountRequest(
      // 서버는 빈 값을 무시하지 않고 그대로 넣는다. 아이디·이름을 비우면 처음부터 없던
      // 계정(null)과 달라져 비우지는 못하게 하고, 비운 칸은 기존 값을 둔다.
      accountIdentifier: identifier.isEmpty || identifier == account.identifier
          ? null
          : identifier,
      credential: _nonEmpty(input.credential),
      providerLabel:
          account.provider == SharedAccountProvider.custom &&
              label.isNotEmpty &&
              label != account.providerLabel
          ? label
          : null,
    );
  }

  static String? _nonEmpty(String value) => value.isEmpty ? null : value;

  @override
  State<SharedAccountFormSheet> createState() => _SharedAccountFormSheetState();
}

class _SharedAccountFormSheetState extends State<SharedAccountFormSheet> {
  late SharedAccountProvider _provider =
      widget.account?.provider ?? SharedAccountProvider.github;
  late String _label = widget.account?.providerLabel ?? '';
  late String _identifier = widget.account?.identifier ?? '';
  bool _credentialVisible = false;

  /// 수정할 때 기존 값을 채워 두는 컨트롤러.
  late final _labelController = TextEditingController(text: _label);
  late final _identifierController = TextEditingController(text: _identifier);

  /// 보낼 비밀번호도 여기서 읽는다. 값을 따로 들면 서비스를 바꿔 입력칸이 새로 만들어질
  /// 때 칸은 비어 보이는데 예전 비밀번호가 보내질 수 있다.
  final _credentialController = TextEditingController();

  @override
  void dispose() {
    _labelController.dispose();
    _identifierController.dispose();
    _credentialController.dispose();
    super.dispose();
  }

  bool get _editing => widget.account != null;

  bool get _isCustom => _provider == SharedAccountProvider.custom;

  SharedAccountInput get _input => (
    provider: _provider,
    label: _label,
    identifier: _identifier,
    credential: _credentialController.text,
  );

  /// 직접 적는 서비스는 이름이 있어야 등록된다. 수정은 바뀐 값이 있어야 보낸다.
  bool get _canSubmit {
    if (_isCustom && _label.trim().isEmpty) return false;
    final account = widget.account;
    if (account == null) return true;
    final request = SharedAccountFormSheet.updateRequestOf(account, _input);
    return request.accountIdentifier != null ||
        request.credential != null ||
        request.providerLabel != null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<_SaveAccount, AsyncState<SharedAccount>>(
      listener: (context, state) {
        if (state case AsyncSuccess(:final data)) {
          Navigator.of(context).pop(data);
        }
      },
      builder: (context, state) {
        // 성공 직후 닫히기 전 한 프레임도 잠가 둔다.
        final submitting = state is AsyncLoading || state is AsyncSuccess;
        final colors = context.colors;

        return CreateSheet(
          title: _editing ? '계정 수정' : '계정 등록',
          dismissible: !submitting,
          children: [
            if (!_editing)
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  for (final MapEntry(key: provider, value: label)
                      in sharedAccountProviderLabels.entries)
                    SelectableCard(
                      selected: provider == _provider,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s8,
                      ),
                      onTap: submitting
                          ? null
                          : () => setState(() => _provider = provider),
                      child: Text(
                        label,
                        style: AppFont.labelXs.copyWith(
                          height: null,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                ],
              ),
            if (_isCustom)
              CoworkTextField(
                controller: _labelController,
                labelText: '서비스 이름',
                hintText: '사내 Jenkins',
                enabled: !submitting,
                textInputAction: TextInputAction.next,
                onChanged: (value) => setState(() => _label = value),
              ),
            CoworkTextField(
              controller: _identifierController,
              labelText: '아이디',
              hintText: '이메일 또는 사용자 이름 (선택)',
              enabled: !submitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (value) => setState(() => _identifier = value),
            ),
            CoworkTextField(
              controller: _credentialController,
              labelText: '비밀번호',
              hintText: _editing ? '바꿀 때만 적어 주세요' : '비밀번호 또는 API 키 (선택)',
              enabled: !submitting,
              obscureText: !_credentialVisible,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              suffixIcon: CoworkIconButton(
                icon: _credentialVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: CoworkIconButtonSize.small,
                variant: CoworkIconButtonVariant.ghost,
                color: CoworkIconButtonColor.neutral,
                semanticLabel: _credentialVisible ? '비밀번호 가리기' : '비밀번호 보기',
                onPressed: () =>
                    setState(() => _credentialVisible = !_credentialVisible),
              ),
            ),
            if (state case AsyncFailure(:final message))
              CreateSheetError(
                title: _editing ? '계정을 고치지 못했어요' : '계정을 등록하지 못했어요',
                message: message ?? '잠시 후 다시 시도해 주세요.',
              ),
            SizedBox(
              width: double.infinity,
              child: CoworkButton(
                label: submitting
                    ? '저장 중…'
                    : _editing
                    ? '저장'
                    : '등록',
                size: CoworkButtonSize.large,
                enabled: _canSubmit && !submitting,
                onPressed: () =>
                    context.read<_SaveAccount>().add(CommandEvent.run(_input)),
              ),
            ),
          ],
        );
      },
    );
  }
}
