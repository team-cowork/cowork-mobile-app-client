import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/async_state.dart';
import '../../../../shared/widgets/base_scaffold.dart';
import '../../domain/enums/pull_review_decision.dart';
import '../../domain/pull_request.dart';
import '../../domain/pull_request_detail.dart';
import '../blocs/pull_detail/pull_detail_bloc.dart';
import 'pull_actions_bar.dart';
import 'pull_files_section.dart';

class PullDetailBody extends StatelessWidget {
  const PullDetailBody({required this.pull, super.key});

  /// 목록에서 고른 PR. 상세 응답에 없는 초안 여부를 쓴다.
  final PullRequest pull;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PullDetailBloc, PullDetailState>(
      listenWhen: (previous, current) =>
          current.notice != null ||
          (previous.done == null && current.done != null),
      listener: (context, state) {
        if (state.done != null) {
          context.pop(state.done);
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.notice!)));
      },
      // 머지·닫기 답을 기다리는 동안 나가면 결과를 목록에 알리지 못해 막는다.
      child: BlocSelector<PullDetailBloc, PullDetailState, bool>(
        selector: (state) => state.pending != null,
        builder: (context, busy) => PopScope(
          canPop: !busy,
          child: BaseScaffold(
            appBar: CoworkAppBar.detail(
              title: 'PR #${pull.number}',
              onBack: () {
                if (!busy) context.pop();
              },
            ),
            body: BlocBuilder<PullDetailBloc, PullDetailState>(
              buildWhen: (previous, current) =>
                  previous.detail != current.detail,
              builder: (context, state) => switch (state.detail) {
                AsyncSuccess(:final data) => _Detail(pull: pull, detail: data),
                AsyncFailure(:final message) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    child: CoworkErrorState(
                      title: 'PR을 불러오지 못했어요',
                      description: message ?? '잠시 후 다시 시도해 주세요.',
                      retryLabel: '다시 시도',
                      onRetry: () => context.read<PullDetailBloc>().add(
                        const PullDetailEvent.requested(),
                      ),
                    ),
                  ),
                ),
                _ => const Center(child: CoworkLoadingPane()),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.pull, required this.detail});

  final PullRequest pull;
  final PullRequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final decision = detail.reviewDecision;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s6,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            children: [
              Wrap(
                spacing: AppSpacing.s6,
                runSpacing: AppSpacing.s6,
                children: [
                  CoworkStatusBadge(
                    label: !detail.isOpen
                        ? '종료됨'
                        : pull.draft
                        ? '초안'
                        : '리뷰 중',
                    status: detail.isOpen
                        ? CoworkStatusBadgeStatus.open
                        : CoworkStatusBadgeStatus.closed,
                  ),
                  if (decision != null)
                    CoworkBadge(
                      label: switch (decision) {
                        PullReviewDecision.approved => '승인됨',
                        PullReviewDecision.changesRequested => '변경 요청',
                      },
                      color: switch (decision) {
                        PullReviewDecision.approved => CoworkBadgeColor.green,
                        PullReviewDecision.changesRequested =>
                          CoworkBadgeColor.amber,
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s14),
              Text(
                detail.title,
                style: AppFont.titleS.copyWith(
                  height: 1.32,
                  color: AppColors.darkOnSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              _MetaCard(
                rows: [
                  ('작성자', detail.author),
                  ('브랜치', '${detail.headRef} → ${detail.baseRef}'),
                  if (detail.isOpen)
                    (
                      '머지 상태',
                      switch (detail.mergeable) {
                        true => '가능',
                        false => '충돌 있음',
                        null => '알 수 없음',
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              if (detail.htmlUrl.isNotEmpty)
                GestureDetector(
                  onTap: () => launchUrl(
                    Uri.parse(detail.htmlUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    'GitHub에서 열기',
                    style: AppFont.subtextM.copyWith(color: AppColors.blue300),
                  ),
                ),
              const SizedBox(height: AppSpacing.s20),
              Text(
                detail.body.isEmpty ? '작성된 설명이 없어요.' : detail.body,
                style: AppFont.subtextL.copyWith(
                  height: 1.5,
                  color: detail.body.isEmpty
                      ? AppColors.neutral300
                      : AppColors.neutral100,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              const PullFilesSection(),
            ],
          ),
        ),
        if (detail.isOpen) PullActionsBar(pull: pull, detail: detail),
      ],
    );
  }
}

/// 이름과 값을 한 줄씩 보이는 카드. 값이 길면 줄을 바꾼다.
class _MetaCard extends StatelessWidget {
  const _MetaCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral800,
        border: Border.all(color: AppColors.neutral700),
        borderRadius: BorderRadius.circular(AppRadius.r12),
      ),
      child: Column(
        children: [
          for (final (index, (label, value)) in rows.indexed) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.neutral700,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s12,
                children: [
                  Text(
                    label,
                    style: AppFont.subtextM.copyWith(
                      color: AppColors.neutral300,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppFont.labelXs.copyWith(
                        color: AppColors.darkOnSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
