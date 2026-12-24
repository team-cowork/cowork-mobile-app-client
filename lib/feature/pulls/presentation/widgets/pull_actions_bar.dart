import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/enums/pull_action.dart';
import '../../domain/pull_request.dart';
import '../../domain/pull_request_detail.dart';
import '../blocs/pull_detail/pull_detail_bloc.dart';

/// 열린 PR 의 닫기·승인·머지 버튼. 머지와 닫기는 한 번 더 묻는다.
///
/// 권한은 서버가 판단해, 권한이 없으면 서버 사유를 스낵바로 보인다.
class PullActionsBar extends StatelessWidget {
  const PullActionsBar({required this.pull, required this.detail, super.key});

  final PullRequest pull;
  final PullRequestDetail detail;

  @override
  Widget build(BuildContext context) {
    // 서버가 머지할 수 없다고 알려 준 PR 은 보내 봐야 실패해서 미리 막는다.
    // 초안 여부는 상세 응답에 없어 목록을 읽은 때의 값이다.
    final mergeBlocked = pull.draft
        ? '초안 PR은 머지할 수 없어요.'
        : detail.mergeable == false
        ? '충돌이 있어 머지할 수 없어요.'
        : null;

    return BlocSelector<PullDetailBloc, PullDetailState, PullAction?>(
      selector: (state) => state.pending,
      builder: (context, pending) {
        final idle = pending == null;
        String labelOf(PullAction action, String label) =>
            pending == action ? '처리 중…' : label;

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.neutral850,
            border: Border(top: BorderSide(color: AppColors.neutral700)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s10,
                AppSpacing.s16,
                AppSpacing.s10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s8,
                children: [
                  if (mergeBlocked != null)
                    Text(
                      mergeBlocked,
                      style: AppFont.subtextS.copyWith(
                        color: AppColors.neutral300,
                      ),
                    ),
                  Row(
                    spacing: AppSpacing.s8,
                    children: [
                      Expanded(
                        child: CoworkButton(
                          label: labelOf(PullAction.close, '닫기'),
                          size: CoworkButtonSize.medium,
                          variant: CoworkButtonVariant.weak,
                          color: CoworkButtonColor.neutral,
                          enabled: idle,
                          onPressed: () => _confirmClose(context),
                        ),
                      ),
                      Expanded(
                        child: CoworkButton(
                          label: labelOf(PullAction.approve, '승인'),
                          size: CoworkButtonSize.medium,
                          variant: CoworkButtonVariant.weak,
                          enabled: idle,
                          onPressed: () => context.read<PullDetailBloc>().add(
                            const PullDetailEvent.actionRequested(
                              PullAction.approve,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: CoworkButton(
                          label: labelOf(PullAction.merge, '머지'),
                          size: CoworkButtonSize.medium,
                          enabled: idle && mergeBlocked == null,
                          onPressed: () => _confirmMerge(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmMerge(BuildContext context) async {
    final bloc = context.read<PullDetailBloc>();
    final confirmed = await CoworkDialog.show(
      context,
      title: '이 PR을 머지할까요?',
      message:
          '${detail.headRef} 의 커밋을 하나로 합쳐 ${detail.baseRef} 에 머지해요. (squash merge)\n'
          '같은 저장소의 브랜치면 머지한 뒤 ${detail.headRef} 브랜치도 삭제돼요.',
      confirmLabel: '머지',
      cancelLabel: '취소',
    );
    if (confirmed ?? false) {
      bloc.add(const PullDetailEvent.actionRequested(PullAction.merge));
    }
  }

  Future<void> _confirmClose(BuildContext context) async {
    final bloc = context.read<PullDetailBloc>();
    final confirmed = await CoworkDialog.show(
      context,
      title: '이 PR을 머지하지 않고 닫을까요?',
      message: '닫은 PR은 GitHub에서 다시 열 수 있어요.',
      confirmLabel: '닫기',
      cancelLabel: '취소',
      confirmColor: CoworkButtonColor.danger,
    );
    if (confirmed ?? false) {
      bloc.add(const PullDetailEvent.actionRequested(PullAction.close));
    }
  }
}
