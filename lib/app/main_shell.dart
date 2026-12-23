import 'dart:async';

import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../feature/channel/presentation/views/chat_view.dart';
import '../feature/issues/presentation/views/issues_view.dart';
import '../feature/notes/presentation/views/notes_view.dart';
import '../feature/team/data/pending_invite.dart';
import '../feature/profile/presentation/views/my_profile_view.dart';
import '../shared/widgets/base_scaffold.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _items = [
    CoworkBottomNavigationItem(icon: AppIcon.navChannel, label: '채널'),
    CoworkBottomNavigationItem(icon: AppIcon.navIssue, label: '이슈'),
    CoworkBottomNavigationItem(icon: AppIcon.navNote, label: '회의록'),
    CoworkBottomNavigationItem(icon: AppIcon.navProfile, label: '프로필'),
  ];

  int _index = 0;
  final Set<int> _visited = {0};

  /// 초대 링크는 채널 탭이 참여 시트를 띄우고 참여한 팀을 연다. 다른 탭에 있으면
  /// 참여한 팀이 안 보이므로 채널 탭으로 옮긴다.
  late final StreamSubscription<void> _inviteReceived;

  @override
  void initState() {
    super.initState();
    _inviteReceived = context.read<PendingInvite>().received.listen(
      (_) => setState(() => _index = 0),
    );
  }

  @override
  void dispose() {
    _inviteReceived.cancel();
    super.dispose();
  }

  Widget _tabView(int index) {
    if (!_visited.contains(index)) return const SizedBox.shrink();
    return switch (index) {
      0 => const ChatView(),
      1 => const IssuesView(),
      2 => const NotesView(),
      _ => const MyProfileView(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      body: IndexedStack(
        index: _index,
        children: [
          // IndexedStack 은 가려진 탭의 TickerMode 를 끄지 않는다. 직접 꺼서 가려진 탭의
          // 애니메이션을 멈추고, 탭이 자기가 보이는지 알 수 있게 한다. 채널 탭은 이 값으로
          // 보이는 동안만 안 읽은 수를 다시 읽는다.
          for (var i = 0; i < _items.length; i++)
            TickerMode(enabled: i == _index, child: _tabView(i)),
        ],
      ),
      bottomNavigationBar: CoworkBottomNavigationBar(
        items: _items,
        currentIndex: _index,
        onTap: (next) => setState(() {
          _index = next;
          _visited.add(next);
        }),
      ),
    );
  }
}
