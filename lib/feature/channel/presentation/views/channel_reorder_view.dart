import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/base_scaffold.dart';
import '../../domain/channel.dart';

/// 홈 채널 목록의 카테고리(프로젝트)·채널 순서를 바꾸는 화면.
///
/// 홈 목록은 프로젝트 헤더 길게 누르기 등 다른 동작이 있어, 끌어서 옮기기는 이 화면에서만
/// 한다. 오른쪽 손잡이를 끌어 옮기고 `완료` 를 누르면 편집한 그룹 목록을 돌려준다.
/// 바꾼 게 없거나 `취소` 면 null 이다. 저장은 홈이 한다.
///
/// 채널은 같은 그룹 안에서만 옮긴다. 다른 프로젝트로 옮기는 것은 소속을 바꾸는 일이라
/// 순서 API 로 할 수 없다. 프로젝트 밖 `채널` 그룹은 늘 맨 끝이라 그룹 자체는 옮기지 않는다.
class ChannelReorderView extends StatefulWidget {
  const ChannelReorderView({required this.groups, super.key});

  /// 홈에 보이던 그룹. 프로젝트 그룹 다음에 프로젝트 밖 그룹이 온다.
  final List<ChannelGroup> groups;

  @override
  State<ChannelReorderView> createState() => _ChannelReorderViewState();
}

class _ChannelReorderViewState extends State<ChannelReorderView> {
  /// 프로젝트 그룹. 이 순서가 카테고리 순서다.
  late List<ChannelGroup> _projectGroups = [
    for (final group in widget.groups)
      if (group.projectId != null) group,
  ];

  /// 프로젝트 밖 `채널` 그룹. 늘 맨 끝이다.
  late ChannelGroup? _otherGroup = widget.groups
      .where((group) => group.projectId == null)
      .firstOrNull;

  List<ChannelGroup> get _groups => [..._projectGroups, ?_otherGroup];

  void _done() {
    final edited = _groups;
    context.pop(listEquals(edited, widget.groups) ? null : edited);
  }

  /// [to] 는 [from] 항목을 뺀 뒤의 목록 기준이다. (`onReorderItem`)
  static List<T> _moved<T>(List<T> items, int from, int to) {
    final next = [...items];
    next.insert(to, next.removeAt(from));
    return next;
  }

  void _moveProject(int from, int to) =>
      setState(() => _projectGroups = _moved(_projectGroups, from, to));

  void _moveChannel(ChannelGroup group, int from, int to) => setState(() {
    final moved = ChannelGroup(
      name: group.name,
      projectId: group.projectId,
      channels: _moved(group.channels, from, to),
    );
    if (identical(group, _otherGroup)) {
      _otherGroup = moved;
    } else {
      _projectGroups = [
        for (final other in _projectGroups)
          identical(other, group) ? moved : other,
      ];
    }
  });

  @override
  Widget build(BuildContext context) {
    final channelGroups = [
      for (final group in _groups)
        if (group.channels.length > 1) group,
    ];
    return BaseScaffold(
      appBar: CoworkAppBar.form(
        title: '순서 편집',
        leadingLabel: '취소',
        actionLabel: '완료',
        onLeading: () => context.pop(),
        onAction: _done,
      ),
      body: _projectGroups.length < 2 && channelGroups.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.s16),
                child: CoworkEmptyState(
                  icon: Icons.swap_vert,
                  title: '바꿀 순서가 없어요',
                  description: '카테고리나 한 그룹의 채널이 둘 이상이면 순서를 바꿀 수 있어요.',
                ),
              ),
            )
          : CustomScrollView(
              slivers: [
                if (_projectGroups.length > 1) ...[
                  const _SectionHeader(label: '카테고리'),
                  SliverReorderableList(
                    itemCount: _projectGroups.length,
                    onReorderItem: _moveProject,
                    proxyDecorator: _proxy,
                    itemBuilder: (context, index) {
                      final group = _projectGroups[index];
                      return _ReorderRow(
                        key: ValueKey('project-${group.projectId}'),
                        index: index,
                        label: group.name,
                      );
                    },
                  ),
                ],
                for (final group in channelGroups) ...[
                  // 프로젝트 밖 그룹 이름은 이미 `채널` 이다.
                  _SectionHeader(
                    label: group.projectId == null
                        ? group.name
                        : '${group.name} 채널',
                  ),
                  SliverReorderableList(
                    itemCount: group.channels.length,
                    onReorderItem: (from, to) => _moveChannel(group, from, to),
                    proxyDecorator: _proxy,
                    itemBuilder: (context, index) {
                      final channel = group.channels[index];
                      return _ReorderRow(
                        key: ValueKey('channel-${channel.id}'),
                        index: index,
                        label: '# ${channel.name}',
                      );
                    },
                  ),
                ],
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.s24),
                ),
              ],
            ),
    );
  }

  /// 끄는 동안 들린 항목. 글자 스타일이 목록 밖에서도 같게 Material 로 감싼다.
  static Widget _proxy(Widget child, int index, Animation<double> animation) =>
      Material(color: AppColors.neutral750, child: child);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s16,
          AppSpacing.s20,
          AppSpacing.s4,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFont.itemCount.copyWith(color: AppColors.neutral300),
        ),
      ),
    );
  }
}

/// 옮길 수 있는 항목 한 줄. 오른쪽 손잡이를 끌어 옮긴다.
class _ReorderRow extends StatelessWidget {
  const _ReorderRow({required this.index, required this.label, super.key});

  /// 목록 안 위치. 손잡이가 어느 항목을 끄는지 알려 준다.
  final int index;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.s20),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFont.labelS.copyWith(color: AppColors.darkOnSurface),
            ),
          ),
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              label: '$label 순서 옮기기',
              child: const Padding(
                // 아이콘은 작아도 끄는 영역은 넉넉히 둔다.
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s20,
                  vertical: AppSpacing.s14,
                ),
                child: Icon(
                  Icons.drag_handle,
                  size: AppSize.iconSmall,
                  color: AppColors.neutral300,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
