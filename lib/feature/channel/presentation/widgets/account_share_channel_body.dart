import 'dart:async';

import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/utils/external_url.dart';
import '../../../../shared/utils/initial.dart';
import '../../data/repositories/shared_account_repository.dart';
import '../../domain/shared_account.dart';
import '../blocs/shared_account_detail/shared_account_detail_bloc.dart';
import '../blocs/shared_accounts/shared_accounts_bloc.dart';
import 'shared_account_detail_sheet.dart';
import 'shared_account_form_sheet.dart';
import 'shared_account_labels.dart';

/// 계정 공유(ACCOUNT_SHARE) 채널 본문. 팀이 같이 쓰는 계정을 모아 보인다.
///
/// 계정을 누르면 상세 시트가 열리고, 위의 `계정 등록` 으로 새 계정을 등록한다. 서버가
/// 계정 변경을 실시간으로 알리지 않아, 시트를 닫은 뒤와 당겨서 새로고침할 때 목록을
/// 다시 읽는다.
class AccountShareChannelBody extends StatelessWidget {
  const AccountShareChannelBody({
    required this.channelId,
    required this.openUrl,
    this.copyText = copyToClipboard,
    super.key,
  });

  final int channelId;
  final UrlOpener openUrl;

  /// 클립보드에 넣는 방법. 테스트에서 기기 클립보드 대신 쓴다.
  final TextCopier copyText;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SharedAccountsBloc(
        channelId: channelId,
        repository: context.read<SharedAccountRepository>(),
      )..add(const SharedAccountsEvent.requested()),
      child: BlocConsumer<SharedAccountsBloc, SharedAccountsState>(
        listenWhen: (previous, current) =>
            current is AsyncSuccess<SharedAccountsData> &&
            current.data.errorMessage != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                (state as AsyncSuccess<SharedAccountsData>).data.errorMessage!,
              ),
            ),
          ),
        builder: (context, state) => switch (state) {
          AsyncSuccess(:final data) => _AccountList(
            accounts: data.accounts,
            onRefresh: () => _refresh(context),
            onAdd: () => _add(context),
            onOpen: (account) => _open(context, account),
          ),
          AsyncFailure(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: CoworkErrorState(
                title: '계정을 불러오지 못했어요',
                description: message ?? '잠시 후 다시 시도해 주세요.',
                retryLabel: '다시 시도',
                onRetry: () => context.read<SharedAccountsBloc>().add(
                  const SharedAccountsEvent.requested(),
                ),
              ),
            ),
          ),
          _ => const Center(child: CoworkLoadingPane()),
        },
      ),
    );
  }

  Future<void> _refresh(BuildContext context) {
    final done = Completer<void>();
    context.read<SharedAccountsBloc>().add(
      SharedAccountsEvent.refreshed(done: done),
    );
    return done.future;
  }

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<SharedAccountsBloc>();
    final created = await SharedAccountFormSheet.show(
      context,
      channelId: channelId,
    );
    if (created != null && !bloc.isClosed) {
      bloc.add(const SharedAccountsEvent.refreshed());
    }
  }

  Future<void> _open(BuildContext context, SharedAccount account) async {
    final bloc = context.read<SharedAccountsBloc>();
    await SharedAccountDetailSheet.show(
      context,
      channelId: channelId,
      account: account,
      openUrl: openUrl,
      copyText: copyText,
    );
    if (!bloc.isClosed) bloc.add(const SharedAccountsEvent.refreshed());
  }
}

class _AccountList extends StatelessWidget {
  const _AccountList({
    required this.accounts,
    required this.onRefresh,
    required this.onAdd,
    required this.onOpen,
  });

  final List<SharedAccount> accounts;
  final Future<void> Function() onRefresh;
  final VoidCallback onAdd;
  final ValueChanged<SharedAccount> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            AppSpacing.s8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '공유 계정 ${accounts.length}개',
                  style: AppFont.labelXs.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              CoworkButton(
                label: '계정 등록',
                size: CoworkButtonSize.small,
                onPressed: onAdd,
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            // 당기려면 스크롤이 되어야 하므로 빈 화면도 항상 스크롤되게 둔다.
            child: accounts.isEmpty
                ? const CustomScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.s16),
                            child: CoworkEmptyState(
                              icon: Icons.key_outlined,
                              title: '등록된 계정이 없어요',
                              description: '팀이 같이 쓰는 계정을 등록해 보세요',
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    itemCount: accounts.length,
                    itemBuilder: (context, index) => _AccountTile(
                      account: accounts[index],
                      onTap: () => onOpen(accounts[index]),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.onTap});

  final SharedAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = sharedAccountNameOf(account);
    final identifier = account.identifier ?? '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.r10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s10,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            CoworkAvatar(initials: initialOf(name)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFont.subtextL.copyWith(color: colors.onSurface),
                  ),
                  Text(
                    identifier.isEmpty ? '아이디 없음' : identifier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFont.subtextS.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (account.connectedViaOAuth)
              const CoworkBadge(label: 'OAuth', color: CoworkBadgeColor.green),
            Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
