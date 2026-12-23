import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/utils/external_url.dart';
import '../../../../shared/widgets/create_sheet.dart';
import '../../data/repositories/shared_account_repository.dart';
import '../../domain/shared_account.dart';
import '../blocs/shared_account_detail/shared_account_detail_bloc.dart';
import 'shared_account_form_sheet.dart';
import 'shared_account_labels.dart';

/// 공유 계정 상세 바텀시트.
///
/// 아이디·비밀번호를 복사하고, 비밀번호는 보기를 눌렀을 때만 원문을 보인다. 서비스
/// 로그인 페이지를 열고, 계정을 고치거나 지운다. 고치거나 지울 수 있는지는 앱이 알 수
/// 없어(등록자·채널 관리 권한) 버튼을 늘 보이고 서버가 막으면 사유를 보인다.
///
/// 시트를 닫으면 Bloc 과 함께 받아 둔 비밀번호 원문도 버려진다.
class SharedAccountDetailSheet extends StatelessWidget {
  const SharedAccountDetailSheet({
    required this.channelId,
    required this.openUrl,
    super.key,
  });

  final int channelId;
  final UrlOpener openUrl;

  /// 시트를 띄운다. 닫히면 끝난다. 계정이 바뀌었을 수 있어 부른 쪽이 목록을 다시 읽는다.
  static Future<void> show(
    BuildContext context, {
    required int channelId,
    required SharedAccount account,
    required UrlOpener openUrl,
    TextCopier copyText = copyToClipboard,
  }) {
    final repository = context.read<SharedAccountRepository>();
    return CreateSheet.show<void>(
      context,
      (_) => RepositoryProvider.value(
        value: repository,
        child: BlocProvider(
          create: (_) => SharedAccountDetailBloc(
            channelId: channelId,
            account: account,
            repository: repository,
            copyText: copyText,
          )..add(const SharedAccountDetailEvent.requested()),
          child: SharedAccountDetailSheet(
            channelId: channelId,
            openUrl: openUrl,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SharedAccountDetailBloc, SharedAccountDetailState>(
      listenWhen: (previous, current) =>
          current is AsyncSuccess<SharedAccountDetail> && current.data.deleted,
      listener: (context, state) => Navigator.of(context).pop(),
      builder: (context, state) {
        final data = (state as AsyncSuccess<SharedAccountDetail>).data;
        final account = data.account;
        final bloc = context.read<SharedAccountDetailBloc>();
        final colors = context.colors;
        final locked = data.busy || data.deleted;
        final identifier = account.identifier ?? '';
        final loginUrl = account.loginUrl;

        return CreateSheet(
          title: sharedAccountNameOf(account),
          // 지우는 중에만 닫기를 막는다. 비밀번호를 받는 중에 닫으면 결과를 버린다.
          dismissible: !data.deleting,
          children: [
            if (account.connectedViaOAuth)
              const CoworkBadge(
                label: 'OAuth 연결',
                color: CoworkBadgeColor.green,
              ),
            _Field(
              label: '아이디',
              value: identifier.isEmpty ? '등록하지 않았어요' : identifier,
              actions: [
                if (identifier.isNotEmpty)
                  _FieldAction(
                    icon: Icons.copy_outlined,
                    label: '아이디 복사',
                    onPressed: () => bloc.add(
                      const SharedAccountDetailEvent.identifierCopied(),
                    ),
                  ),
              ],
            ),
            _Field(
              label: '비밀번호',
              value:
                  data.revealedCredential ??
                  account.maskedCredential ??
                  '등록하지 않았어요',
              actions: [
                if (account.hasCredential) ...[
                  if (data.revealedCredential == null)
                    _FieldAction(
                      icon: Icons.visibility_outlined,
                      label: '비밀번호 보기',
                      onPressed: locked
                          ? null
                          : () => bloc.add(
                              const SharedAccountDetailEvent.credentialRevealed(),
                            ),
                    )
                  else
                    _FieldAction(
                      icon: Icons.visibility_off_outlined,
                      label: '비밀번호 가리기',
                      onPressed: () => bloc.add(
                        const SharedAccountDetailEvent.credentialHidden(),
                      ),
                    ),
                  _FieldAction(
                    icon: Icons.copy_outlined,
                    label: '비밀번호 복사',
                    onPressed: locked
                        ? null
                        : () => bloc.add(
                            const SharedAccountDetailEvent.credentialCopied(),
                          ),
                  ),
                ],
              ],
            ),
            if (data.errorMessage case final message?)
              Text(
                message,
                style: AppFont.subtextS.copyWith(color: colors.error),
              )
            else if (data.notice case final notice?)
              Text(
                notice,
                style: AppFont.subtextS.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            if (loginUrl != null)
              SizedBox(
                width: double.infinity,
                child: CoworkButton(
                  label: '로그인 페이지 열기',
                  size: CoworkButtonSize.large,
                  onPressed: () => openUrl(loginUrl),
                ),
              ),
            Row(
              spacing: AppSpacing.s8,
              children: [
                Expanded(
                  child: CoworkButton(
                    label: '수정',
                    variant: CoworkButtonVariant.weak,
                    color: CoworkButtonColor.neutral,
                    enabled: !locked,
                    onPressed: () => _edit(context, account),
                  ),
                ),
                Expanded(
                  child: CoworkButton(
                    label: data.deleting ? '삭제 중…' : '삭제',
                    variant: CoworkButtonVariant.weak,
                    color: CoworkButtonColor.danger,
                    enabled: !locked,
                    onPressed: () => _delete(context, account),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _edit(BuildContext context, SharedAccount account) async {
    final bloc = context.read<SharedAccountDetailBloc>();
    final edited = await SharedAccountFormSheet.show(
      context,
      channelId: channelId,
      account: account,
    );
    if (edited != null && !bloc.isClosed) {
      bloc.add(SharedAccountDetailEvent.edited(edited));
    }
  }

  Future<void> _delete(BuildContext context, SharedAccount account) async {
    final bloc = context.read<SharedAccountDetailBloc>();
    final confirmed = await CoworkDialog.show(
      context,
      title: '계정을 삭제할까요?',
      message: '${sharedAccountNameOf(account)} 계정을 채널에서 지워요. 되돌릴 수 없어요.',
      confirmLabel: '삭제',
      cancelLabel: '취소',
      confirmColor: CoworkButtonColor.danger,
    );
    if (confirmed == true && !bloc.isClosed) {
      bloc.add(const SharedAccountDetailEvent.deleteRequested());
    }
  }
}

/// 이름표 + 값 + 오른쪽 동작 버튼 한 줄.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    required this.actions,
  });

  final String label;
  final String value;
  final List<_FieldAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s4,
            children: [
              Text(
                label,
                style: AppFont.subtextS.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: AppFont.subtextL.copyWith(color: colors.onSurface),
              ),
            ],
          ),
        ),
        ...actions,
      ],
    );
  }
}

class _FieldAction extends StatelessWidget {
  const _FieldAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CoworkIconButton(
      icon: icon,
      size: CoworkIconButtonSize.small,
      variant: CoworkIconButtonVariant.ghost,
      color: CoworkIconButtonColor.neutral,
      semanticLabel: label,
      onPressed: onPressed,
    );
  }
}
