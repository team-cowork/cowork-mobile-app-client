import 'dart:async';

import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/bloc_scaffold.dart';
import '../../../issues/domain/issue_target.dart';
import '../../data/repositories/pull_request_repository.dart';
import '../../domain/enums/pull_action.dart';
import '../../domain/pull_detail_args.dart';
import '../../domain/pull_request.dart';
import '../blocs/pulls/pulls_bloc.dart';
import '../widgets/pull_card.dart';

/// [target] 저장소의 열린 PR 목록. 리뷰 중과 초안을 나눠 보여 준다.
class PullsView extends StatefulWidget {
  const PullsView({required this.target, super.key});

  final IssueTarget target;

  @override
  State<PullsView> createState() => _PullsViewState();
}

class _PullsViewState extends State<PullsView> {
  bool _draft = false;

  @override
  Widget build(BuildContext context) {
    return BlocScaffold<PullsBloc, PullsData>(
      create: (context) =>
          PullsBloc(context.read<PullRequestRepository>(), widget.target)
            ..add(const PullsEvent.requested()),
      appBar: CoworkAppBar.section(
        title: 'PR',
        subtitle: widget.target.label,
        onBack: () => context.pop(),
      ),
      errorTitle: 'PR을 불러오지 못했어요',
      onRetry: (context) =>
          context.read<PullsBloc>().add(const PullsEvent.requested()),
      builder: (context, data) {
        final pulls = _draft ? data.draft : data.inReview;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s4,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: CoworkSegmentedControl<bool>(
                groupValue: _draft,
                onChanged: (draft) => setState(() => _draft = draft),
                segments: [
                  CoworkSegment(
                    value: false,
                    label: '리뷰 중 ${data.inReview.length}',
                  ),
                  CoworkSegment(value: true, label: '초안 ${data.draft.length}'),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () {
                  final done = Completer<void>();
                  context.read<PullsBloc>().add(
                    PullsEvent.refreshed(done: done),
                  );
                  return done.future;
                },
                child: pulls.isEmpty
                    ? ListView(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.s16),
                            child: CoworkEmptyState(
                              icon: Icons.merge_type,
                              title: _draft ? '초안 PR이 없어요' : '리뷰 중인 PR이 없어요',
                              description: '열린 PR만 보여요. 아래로 당겨 새로고침할 수 있어요.',
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s16,
                          0,
                          AppSpacing.s16,
                          AppSpacing.s16,
                        ),
                        itemCount: pulls.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.s10),
                        itemBuilder: (context, index) => PullCard(
                          pull: pulls[index],
                          onTap: () => _open(context, pulls[index]),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 상세에서 머지하거나 닫고 돌아오면 목록에서 빼고 알린다.
  Future<void> _open(BuildContext context, PullRequest pull) async {
    final bloc = context.read<PullsBloc>();
    final messenger = ScaffoldMessenger.of(context);
    final done = await context.push<PullAction>(
      '/pulls/detail',
      extra: PullDetailArgs(target: widget.target, pull: pull),
    );
    if (done == null) return;
    bloc.add(PullsEvent.removed(pull.number));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(done == PullAction.merge ? 'PR을 머지했어요.' : 'PR을 닫았어요.'),
        ),
      );
  }
}
