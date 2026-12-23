import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/pull_request_repository.dart';
import '../../domain/pull_detail_args.dart';
import '../blocs/pull_detail/pull_detail_bloc.dart';
import '../widgets/pull_detail_body.dart';

/// PR 상세. 머지하거나 닫으면 그 동작을 결과로 닫힌다.
class PullDetailView extends StatelessWidget {
  const PullDetailView({required this.args, super.key});

  final PullDetailArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PullDetailBloc(
        context.read<PullRequestRepository>(),
        args.target,
        args.pull.number,
      )..add(const PullDetailEvent.requested()),
      child: PullDetailBody(pull: args.pull),
    );
  }
}
