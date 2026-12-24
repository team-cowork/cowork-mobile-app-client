import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals, mapEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/chat_socket.dart';
import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/utils/initial.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../../project/data/model/responses/project_summary_response.dart';
import '../../../../project/data/repositories/project_repository.dart';
import '../../../../team/data/model/responses/team_response.dart';
import '../../../../team/data/model/responses/team_summary_response.dart';
import '../../../../team/data/repositories/team_repository.dart';
import '../../../../team/domain/enums/team_permission.dart';
import '../../../data/model/channel_socket_event.dart';
import '../../../data/repositories/channel_repository.dart';
import '../../../data/repositories/channel_unread_repository.dart';
import '../../../domain/channel.dart';
import '../../../domain/enums/workspace_avatar_color.dart';
import '../../../domain/workspace_shortcut.dart';

part 'channel_list_event.dart';
part 'channel_list_state.dart';

/// 홈 화면에 보일, 고른 팀의 채널 목록을 관리하는 Bloc.
///
/// 팀 목록([TeamRepository]) → 고른 팀의 채널 목록([ChannelRepository]) 순서로
/// 읽는다. 두 단계 중 어디서 실패했는지를 실패 사유 앞에 붙여, 팀 조회가 실패했는데
/// 채널 문제로 보이지 않게 한다.
///
/// 채널은 팀의 프로젝트([ProjectRepository])별로 묶는다. 프로젝트 목록은 채널 목록과
/// 함께 읽되, 실패해도 홈을 실패로 바꾸지 않고 채널을 묶지 않은 채 보여 준다. 묶음은
/// 덤이고 채널을 못 보는 게 더 큰 손해라서다.
///
/// 읽은 뒤에는 다시 조회하지 않고, 보고 있는 팀 방을 소켓으로 구독해 다른 기기·
/// 사람이 만들고 바꾸고 지운 채널을 목록에 반영한다. 다른 사람이 나를 팀에 넣은 것은
/// 소켓 이벤트가 없어 [invitedTeams] 로 받는다.
///
/// 채널 목록과 함께 그 팀에서 내 권한도 읽어, 팀 메뉴가 할 수 없는 항목을 숨기게 한다.
///
/// 채널별 안 읽은 수([ChannelUnreadRepository])도 채널 목록과 함께 읽는다. 실패해도
/// 홈을 실패로 바꾸지 않고 숫자 없이 보여 준다. 서버는 내가 읽음 처리했을 때만
/// `channel:unread:updated` 를 보내고, 다른 사람의 새 메시지로 늘어난 수는 보내지
/// 않는다. 그래서 홈이 보이고([ChannelListVisibilityChanged]) 앱이 앞에 있는 동안
/// [unreadPollInterval] 마다 다시 읽는다(웹과 같은 30초). 다시 보이게 되면 바로 한 번
/// 읽는다. 채널에서 돌아오거나 앱으로 돌아온 경우다.
///
/// ponytail: 실패 단계를 문자열로 붙이는 건 임시다. 화면 제목까지 단계별로 나누는
/// 작업은 #94 에서 한다.
class ChannelListBloc extends Bloc<ChannelListEvent, ChannelListState> {
  ChannelListBloc(
    this._teamRepository,
    this._channelRepository,
    this._projectRepository,
    this._socket, {
    required ProfileRepository profileRepository,
    required ChannelUnreadRepository unreadRepository,
    Stream<int> invitedTeams = const Stream.empty(),
    Stream<AppLifecycleState>? lifecycle,
    this.unreadPollInterval = const Duration(seconds: 30),
  }) : _profileRepository = profileRepository,
       _unreadRepository = unreadRepository,
       super(const ChannelListState.initial()) {
    on<ChannelListRequested>(_onLoad);
    on<ChannelListTeamSelected>(_onTeamSelected);
    on<ChannelListTeamCreated>(_onTeamCreated);
    on<ChannelListChannelAdded>(_onChannelAdded);
    on<ChannelListProjectAdded>(_onProjectAdded);
    on<ChannelListReorderRequested>(_onReorderRequested);
    on<ChannelListTeamLeft>((event, emit) => _leaveTeam(event.teamId, emit));
    on<ChannelListTeamsRefreshed>(_onTeamsRefreshed);
    on<ChannelListProjectsRefreshed>((event, emit) => _projectsChanged(emit));
    on<_ChannelListSocketEventReceived>(_onSocketEvent);
    on<_ChannelListReconnected>(_onReconnected);
    on<_ChannelListTeamInvited>(_onTeamInvited);
    on<ChannelListVisibilityChanged>(
      (event, emit) => _updatePolling(visible: event.visible),
    );
    on<_ChannelListForegroundChanged>(
      (event, emit) => _updatePolling(foreground: event.foreground),
    );
    on<_ChannelListUnreadPolled>(_onUnreadPolled);

    _socketEvents = _socket.events
        .map(ChannelSocketEvent.from)
        .where((event) => event != null)
        .listen((event) => add(_ChannelListSocketEventReceived(event!)));
    _reconnects = _socket.reconnected.listen(
      (_) => add(const _ChannelListReconnected()),
    );
    _invites = invitedTeams.listen(
      (teamId) => add(_ChannelListTeamInvited(teamId)),
    );
    _lifecycle = lifecycle?.listen(
      (state) => add(
        _ChannelListForegroundChanged(
          foreground: state == AppLifecycleState.resumed,
        ),
      ),
    );
    _updatePolling();
  }

  /// 홈이 보이는 동안 안 읽은 수를 다시 읽는 간격.
  final Duration unreadPollInterval;

  final TeamRepository _teamRepository;
  final ChannelRepository _channelRepository;
  final ProjectRepository _projectRepository;
  final ChatSocket _socket;
  final ProfileRepository _profileRepository;
  final ChannelUnreadRepository _unreadRepository;
  late final StreamSubscription<ChannelSocketEvent?> _socketEvents;
  late final StreamSubscription<void> _reconnects;
  late final StreamSubscription<int> _invites;
  StreamSubscription<AppLifecycleState>? _lifecycle;

  /// 보고 있는 팀의 채널 id 별 안 읽은 수. 바꿀 때는 새 Map 으로 갈아 끼운다.
  /// 화면 상태가 이 Map 을 그대로 들고 있어서다.
  Map<String, int> _unread = const {};

  /// 마지막으로 시작한 안 읽은 수 읽기 번호. 늦게 끝난 이전 읽기가 새 값을 덮지
  /// 않도록, 끝났을 때 번호가 그대로인 읽기만 반영한다.
  int _unreadRequest = 0;

  /// 주기적으로 다시 읽는 동안 소켓으로 온 안 읽은 수. 응답이 그보다 먼저 찍혔을 수
  /// 있어 응답을 반영한 뒤 다시 덮는다. 읽는 중이 아니면 null.
  List<UnreadCountChanged>? _unreadDuringPoll;

  /// 홈이 화면에 보이는지와 앱이 앞에 있는지. 둘 다일 때만 주기적으로 다시 읽는다.
  bool _visible = true;
  bool _foreground = true;
  Timer? _unreadTimer;

  /// [close] 가 시작됐다. 그 뒤로는 타이머를 만들지 않는다.
  bool _closing = false;

  /// 마지막으로 읽은 팀 목록. 팀을 바꿀 때는 다시 읽지 않고 여기서 고른다.
  List<TeamSummaryResponse> _teams = const [];

  /// 보이는 채널 전체를 서버 순서(position) 그대로. 그룹은 이걸로 매번 다시 묶는다.
  ///
  /// 그룹을 펼쳐 되돌리면 그룹 순서로 섞여, 채널이 다른 그룹으로 옮겨 갈 때 서버
  /// 순서를 잃는다. 그래서 묶기 전 목록을 따로 든다.
  List<Channel> _channels = const [];

  /// 보고 있는 팀의 프로젝트. 채널을 이 순서대로 묶는다.
  List<ProjectSummaryResponse> _projects = const [];

  /// 마지막으로 시작한 프로젝트 목록 읽기 번호. 늦게 끝난 이전 읽기가 새 목록을 덮지
  /// 않도록, 끝났을 때 번호가 그대로인 읽기만 반영한다.
  int _projectsRequest = 0;

  /// 채널 목록을 읽는 동안 프로젝트가 바뀌었다. 같이 읽던 프로젝트 목록이 그 변경보다
  /// 먼저 찍혔을 수 있어, 목록을 받은 뒤 한 번 더 읽는다.
  bool _projectsChangedWhileLoading = false;

  /// 보고 있는 팀. 다시 시도해도 첫 팀으로 튀지 않게 기억한다.
  int? _teamId;

  /// 소켓으로 구독 중인 팀 방.
  int? _followedTeamId;

  /// 채널 목록을 읽는 동안 온 변경. 목록을 받은 뒤 순서대로 반영한다.
  final _pending = <ChannelListChange>[];

  /// 재연결 후 목록을 다시 읽는 동안 반영한 변경. 응답으로 목록을 바꾼 뒤 다시 반영해,
  /// 응답이 그 변경보다 먼저 찍힌 목록이어도 덮이지 않게 한다. 읽는 중이 아니면 null.
  List<ChannelListChange>? _resyncChanges;

  /// 보고 있는 팀에서 내 권한. 아직 못 읽었거나 읽기에 실패했으면 null 이다.
  Set<TeamPermission>? _permissions;

  /// 보고 있는 팀의 소유자가 나인지. 아직 못 읽었거나 읽기에 실패했으면 null 이다.
  bool? _isOwner;

  /// 단축 바 아바타 색. 같은 팀이 늘 같은 색이 되도록 id 로 고른다.
  static const _avatarColors = [
    WorkspaceAvatarColor.red,
    WorkspaceAvatarColor.blue,
    WorkspaceAvatarColor.green,
  ];

  Future<void> _onLoad(
    ChannelListRequested event,
    Emitter<ChannelListState> emit,
  ) async {
    emit(const ChannelListState.loading());
    try {
      _teams = await _teamRepository.fetchMyTeams();
    } catch (e, s) {
      Logger.e('팀 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      emit(ChannelListState.failure(_reasonOf('팀 목록 조회 실패', e)));
      return;
    }

    final team = _currentTeam();
    if (team == null) {
      _showNoTeam(emit);
      return;
    }
    await _loadChannels(team, emit);
  }

  /// [ChannelListTeamSelected.teamId] 팀으로 옮긴다.
  ///
  /// 알림으로 들어온 팀(새로 초대된 팀 등)은 아직 읽은 목록에 없을 수 있어 팀 목록을
  /// 다시 읽어 찾는다. 그래도 없으면(그 사이 빠진 팀) 보던 팀에 남는다.
  Future<void> _onTeamSelected(
    ChannelListTeamSelected event,
    Emitter<ChannelListState> emit,
  ) async {
    if (event.teamId == _teamId) return;
    var team = _teams.where((team) => team.id == event.teamId).firstOrNull;
    emit(const ChannelListState.loading());
    if (team == null) {
      try {
        _teams = await _teamRepository.fetchMyTeams();
      } catch (e, s) {
        Logger.e('팀 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
        emit(ChannelListState.failure(_reasonOf('팀 목록 조회 실패', e)));
        return;
      }
      team =
          _teams.where((team) => team.id == event.teamId).firstOrNull ??
          _currentTeam();
      if (team == null) {
        _showNoTeam(emit);
        return;
      }
    }
    await _loadChannels(team, emit);
  }

  /// 새로 만든 팀으로 옮긴다.
  ///
  /// 서버는 팀을 만들 때 채널을 만들지 않으므로 채널 목록을 읽지 않고 빈 목록으로
  /// 보여준다. 만든 직후엔 채널 서비스가 아직 새 팀 멤버십을 모를 수 있어(이벤트로
  /// 전파된다) 바로 읽으면 403 이 날 수 있다는 점도 있다.
  void _onTeamCreated(
    ChannelListTeamCreated event,
    Emitter<ChannelListState> emit,
  ) {
    final team = event.team;
    _teams = [..._teams.where((other) => other.id != team.id), team];
    _teamId = team.id;
    _resetProjects();
    // 채널이 없으니 안 읽은 수도 없다.
    _resetUnread();
    // 권한도 읽지 않는다. 모르면 메뉴를 다 보이고 서버가 막게 둔다.
    _permissions = null;
    // 만든 사람이 소유자가 된다.
    _isOwner = true;
    _follow(team.id);
    emit(ChannelListState.success(_homeOf(team, const [])));
  }

  /// 새 채널을 목록 끝에 붙인다.
  ///
  /// 서버는 새 채널을 팀의 마지막 순서로 저장하므로, 목록을 다시 읽지 않고 붙여도
  /// 서버 순서와 같다. 다시 읽으면 홈 전체가 로딩 화면으로 깜빡인다.
  void _onChannelAdded(
    ChannelListChannelAdded event,
    Emitter<ChannelListState> emit,
  ) {
    final teamId = _teamId;
    if (teamId == null) return;
    // 소켓으로 온 변경과 같은 경로로 반영해, 다시 읽는 동안이면 함께 지켜진다.
    _apply(ChannelUpserted(teamId: teamId, channel: event.channel), emit);
  }

  /// 프로젝트 생성 시트가 서버에 만든 프로젝트를 빈 그룹으로 붙인다.
  ///
  /// 서버는 새 프로젝트를 팀의 마지막 순서로 둔다. 곧 올 `project:created` 가 목록을
  /// 다시 읽어 맞춘다.
  void _onProjectAdded(
    ChannelListProjectAdded event,
    Emitter<ChannelListState> emit,
  ) {
    if (_teamId == null) return;
    // 이 프로젝트가 없던 때 시작한 읽기가 늦게 와서 지우지 않게 한다.
    _projectsRequest++;
    _projects = [
      ..._projects.where((project) => project.id != event.project.id),
      event.project,
    ];
    _editChannels(emit, (channels) => channels);
  }

  /// 순서 편집 결과를 화면에 먼저 반영하고 서버에 저장한다. 실패하면 되돌린다.
  ///
  /// 프로젝트와 채널은 API 가 따로라 바뀐 쪽만 보낸다. 둘 다 바뀌었으면 함께 보내고,
  /// 한쪽만 실패하면 그쪽만 되돌린다.
  ///
  /// 편집 화면을 연 때([ChannelListReorderRequested.before])와 같은 부분은 사용자가
  /// 손대지 않은 것이라 보내지 않는다. 그 사이 다른 사람이 바꾼 순서를 옛 순서로
  /// 되돌리거나, 권한 없는 그룹까지 옮겨 403 이 나지 않게 하려는 것이다.
  Future<void> _onReorderRequested(
    ChannelListReorderRequested event,
    Emitter<ChannelListState> emit,
  ) async {
    String? failure;
    try {
      final teamId = event.teamId;
      if (state is! AsyncSuccess<ChannelListData> || teamId != _teamId) {
        // 편집하는 사이 팀을 옮겼거나 목록을 다시 읽는 중이다.
        failure = '목록이 바뀌어 저장하지 않았어요. 다시 시도해 주세요.';
        return;
      }
      List<int> projectIdsOf(List<ChannelGroup> groups) => [
        for (final group in groups) ?group.projectId,
      ];
      List<String> channelIdsOf(ChannelGroup group) => [
        for (final channel in group.channels) channel.id,
      ];
      final before = {
        for (final group in event.before) group.projectId: channelIdsOf(group),
      };
      final editedGroups = [
        for (final group in event.after)
          if (!listEquals(channelIdsOf(group), before[group.projectId])) group,
      ];
      final failures = await Future.wait([
        if (!listEquals(projectIdsOf(event.before), projectIdsOf(event.after)))
          _reorderProjects(teamId, event.after, emit),
        if (editedGroups.isNotEmpty)
          _reorderChannels(teamId, editedGroups, emit),
      ]);
      failure = failures.nonNulls.firstOrNull;
    } finally {
      // 예상 못 한 오류로 끝나도 화면이 기다리다 멈추지 않게 한다.
      event.done?.complete(failure);
    }
  }

  /// [groups] 의 프로젝트 순서로 바꾼다. 바뀐 게 없으면 보내지 않는다.
  ///
  /// 편집 화면이 열린 사이 프로젝트가 생기거나 지워졌을 수 있다. 서버는 볼 수 있는
  /// 프로젝트 id 를 빠짐없이 받아야 하므로, 지금 목록에 없는 것은 빼고 편집 화면에
  /// 없던 것은 끝에 그대로 둔다. 실패하면 사용자 문구를, 성공하면 null 을 준다.
  Future<String?> _reorderProjects(
    int teamId,
    List<ChannelGroup> groups,
    Emitter<ChannelListState> emit,
  ) async {
    final previous = _projects;
    final byId = {for (final project in previous) project.id: project};
    final editedIds = <int>{
      for (final group in groups)
        if (group.projectId case final id? when byId.containsKey(id)) id,
    };
    final next = [
      for (final id in editedIds) byId[id]!,
      for (final project in previous)
        if (!editedIds.contains(project.id)) project,
    ];
    if (listEquals(next, previous)) return null;

    // 이 순서보다 먼저 시작한 읽기가 늦게 와서 옛 순서로 덮지 않게 한다.
    _projectsRequest++;
    _projects = next;
    _editChannels(emit, (channels) => channels);
    try {
      await _projectRepository.reorderProjects(teamId, [
        for (final project in next) project.id,
      ]);
      // 서버가 옮긴 프로젝트마다 `project:updated` 를 보내 목록을 다시 읽으므로 응답은
      // 따로 반영하지 않는다.
      return null;
    } catch (e, s) {
      Logger.e('프로젝트 순서 저장 실패', tag: 'Chat', error: e, stackTrace: s);
      // 그 사이 다시 읽었으면 그 목록이 서버 순서라 그대로 둔다.
      if (!isClosed && teamId == _teamId && identical(_projects, next)) {
        _projects = previous;
        _editChannels(emit, (channels) => channels);
      }
      return _reorderFailureOf(e);
    }
  }

  /// [groups] 의 그룹별 채널 순서로 바꾼다. 바뀐 게 없으면 보내지 않는다.
  ///
  /// 그룹 안에서만 순서를 바꾸므로 각 그룹 채널이 팀 전체 목록에서 차지하던 자리끼리만
  /// 섞는다. 그룹 순서대로 펼쳐 다시 매기면 손대지 않은 그룹의 채널까지 자리가 바뀌어,
  /// 그 채널의 재정렬 권한이 없을 때 403 이 나기 때문이다.
  ///
  /// 서버처럼 원래 자리 값(position)을 새 순서에 다시 나눠 준다. 저장을 기다리는 사이
  /// `channel:updated` 가 와도 같은 기준으로 정렬되게 하려는 것이다.
  Future<String?> _reorderChannels(
    int teamId,
    List<ChannelGroup> groups,
    Emitter<ChannelListState> emit,
  ) async {
    final previous = _channels;
    final byId = {for (final channel in previous) channel.id: channel};
    // 지금 홈에서 묶이는 그룹. [_groupsOf] 와 같은 기준이다.
    final known = {for (final project in _projects) project.id};
    int? groupKeyOf(Channel channel) =>
        known.contains(channel.projectId) ? channel.projectId : null;
    // 편집 화면이 열린 사이 지워졌거나 다른 그룹으로 옮겨 간 채널은 빼고, 지금도 그
    // 그룹에 있는 채널만 그 그룹 자리끼리 섞는다.
    final groupOf = <String, int>{};
    for (final (index, group) in groups.indexed) {
      for (final channel in group.channels) {
        final current = byId[channel.id];
        if (current != null && groupKeyOf(current) == group.projectId) {
          groupOf.putIfAbsent(channel.id, () => index);
        }
      }
    }
    // 그룹마다 편집한 순서. 같은 채널이 두 번 와도 한 번만 센다.
    final orders = [
      for (final (index, group) in groups.indexed)
        <String>{
          for (final channel in group.channels)
            if (groupOf[channel.id] == index) channel.id,
        }.toList(),
    ];
    final taken = List.filled(groups.length, 0);
    final reordered = [
      for (final channel in previous)
        switch (groupOf[channel.id]) {
          final index? => byId[orders[index][taken[index]++]]!,
          null => channel,
        },
    ];
    if (listEquals(reordered, previous)) return null;

    final slots = [for (final channel in previous) ?channel.position]..sort();
    final next = slots.length == previous.length
        ? [
            for (final (index, channel) in reordered.indexed)
              _withPosition(channel, slots[index]),
          ]
        : reordered;
    _editChannels(emit, (channels) => next);
    try {
      await _channelRepository.reorderChannels(teamId, [
        for (final channel in next) int.parse(channel.id),
      ]);
      return null;
    } catch (e, s) {
      Logger.e('채널 순서 저장 실패', tag: 'Chat', error: e, stackTrace: s);
      if (!isClosed && teamId == _teamId) {
        _editChannels(
          emit,
          (channels) => identical(channels, next)
              ? previous
              : _restorePositions(channels, previous),
        );
      }
      return _reorderFailureOf(e);
    }
  }

  /// [channels] 의 자리 값을 [previous] 의 것으로 되돌리고 다시 정렬한다.
  ///
  /// 저장을 기다리는 사이 소켓으로 바뀐 채널은 살리고 순서만 서버 것으로 돌린다.
  static List<Channel> _restorePositions(
    List<Channel> channels,
    List<Channel> previous,
  ) {
    final positionOf = {
      for (final channel in previous) channel.id: channel.position,
    };
    return _byPosition([
      for (final channel in channels)
        positionOf.containsKey(channel.id)
            ? _withPosition(channel, positionOf[channel.id])
            : channel,
    ]);
  }

  static String _reorderFailureOf(Object error) =>
      failureMessageOf(error) ?? '잠시 후 다시 시도해 주세요.';

  static Channel _withPosition(Channel channel, int? position) => Channel(
    id: channel.id,
    name: channel.name,
    type: channel.type,
    projectId: channel.projectId,
    position: position,
  );

  /// 자리 값(position) 순으로 정렬한다. 값이 같으면 원래 순서를 지킨다.
  ///
  /// 하나라도 값이 없으면 기준이 없어 그대로 둔다.
  static List<Channel> _byPosition(List<Channel> channels) {
    if (channels.any((channel) => channel.position == null)) return channels;
    final indexed = channels.indexed.toList()
      ..sort((a, b) {
        final byPosition = a.$2.position!.compareTo(b.$2.position!);
        return byPosition != 0 ? byPosition : a.$1.compareTo(b.$1);
      });
    return [for (final (_, channel) in indexed) channel];
  }

  Future<void> _onSocketEvent(
    _ChannelListSocketEventReceived event,
    Emitter<ChannelListState> emit,
  ) async {
    switch (event.event) {
      case final ChannelListChange change
          when state is AsyncLoading<ChannelListData>:
        // 목록을 읽는 중이라 고칠 목록이 없다. 받은 뒤 [_loadChannels] 가 반영한다.
        _pending.add(change);
      case final ChannelListChange change:
        _apply(change, emit);
      case TeamAccessRevoked(:final teamId):
        await _leaveTeam(teamId, emit);
      case ProjectsChanged(:final teamId) when teamId == _teamId:
        await _projectsChanged(emit);
      case ProjectsChanged():
        // 다른 팀의 프로젝트다. 그 팀으로 옮길 때 새로 읽는다.
        break;
    }
  }

  /// 소켓이 끊김 복구(2분) 없이 다시 붙었다. 끊긴 동안 생기거나 바뀌거나 지워진 채널,
  /// 빠진 팀은 이벤트로 오지 않으므로 내 팀 목록과 보고 있는 팀의 채널 목록을 다시 읽어
  /// 맞춘다.
  ///
  /// 화면을 로딩으로 바꾸지 않고 목록만 갈아 끼운다. 목록이 없거나(읽는 중·실패) 다시
  /// 읽는 사이 다른 팀으로 옮겼다면 하지 않는다. 읽기에 실패하면 보던 목록을 둔다.
  /// 읽는 사이 소켓으로 온 변경은 응답으로 바꾼 뒤 다시 반영한다.
  Future<void> _onReconnected(
    _ChannelListReconnected event,
    Emitter<ChannelListState> emit,
  ) async {
    final team = _currentTeam();
    if (state is! AsyncSuccess<ChannelListData> || team == null) return;

    final changes = _resyncChanges = <ChannelListChange>[];
    final List<TeamSummaryResponse> teams;
    final List<Channel> channels;
    final List<ProjectSummaryResponse>? projects;
    final Map<String, int>? unread;
    // 끊긴 동안 바뀐 프로젝트·안 읽은 수도 이벤트로 오지 않는다. 채널과 함께 다시 읽는다.
    final projectsRequest = _fetchProjects(team.id);
    final unreadRequest = _fetchUnread(team.id);
    try {
      // 403 만 보고 팀에서 빠졌다고 판단하면 막 만든 팀의 일시적인 403 에도 팀을 떠나
      // 버리므로, 팀 목록으로 확인한다.
      teams = await _teamRepository.fetchMyTeams();
      if (!teams.any((other) => other.id == team.id)) {
        if (isClosed || team.id != _teamId) return;
        // 끊긴 동안 팀에서 빠졌다. team:access:revoked 를 받은 것과 같게 처리한다.
        _resyncChanges = null;
        await _leaveTeam(team.id, emit);
        return;
      }
      channels = await _channelRepository.fetchChannels(team.id);
      // 기다리는 것은 모두 여기서 끝낸다. 아래 확인과 화면 갱신 사이에 기다림이 끼면 그
      // 사이 다른 팀으로 옮겨도 옛 팀 화면을 내보내고, [_resyncChanges] 가 이미 비워져
      // 그 사이 온 변경을 응답으로 덮어 잃는다. 둘 다 실패해도 던지지 않는다.
      projects = await projectsRequest;
      unread = await unreadRequest;
    } catch (e, s) {
      Logger.e('재연결 후 채널 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return;
    } finally {
      if (identical(_resyncChanges, changes)) _resyncChanges = null;
    }
    if (isClosed || team.id != _teamId) return;
    if (state is! AsyncSuccess<ChannelListData>) return;

    _teams = teams;
    _applyProjects(projects);
    if (unread != null) _unread = unread;
    emit(
      ChannelListState.success(
        _homeOf(teams.firstWhere((other) => other.id == team.id), channels),
      ),
    );
    // 같은 변경이 응답에 이미 들어 있어도 upsert·삭제라 다시 반영해도 결과가 같다.
    for (final change in changes) {
      _apply(change, emit);
    }
  }

  /// 팀 설정에서 돌아왔다. 이름이 바뀌었거나 팀이 지워졌을 수 있어 팀 목록을 다시
  /// 읽는다. 소유권을 넘겼을 수도 있어 내 권한도 다시 읽는다.
  ///
  /// 화면을 로딩으로 바꾸지 않고 팀 이름·단축 바·메뉴만 바꾼다. 보던 팀이 목록에 없으면
  /// 다른 팀으로 옮긴다. 목록 읽기에 실패하면 보던 화면을 두고, 권한만 못 읽으면 이전
  /// 권한을 둔다.
  Future<void> _onTeamsRefreshed(
    ChannelListTeamsRefreshed event,
    Emitter<ChannelListState> emit,
  ) async {
    final teamId = _teamId;
    if (state is! AsyncSuccess<ChannelListData> || teamId == null) return;

    // 실패해도 던지지 않는다.
    final accessRequest = _fetchAccess(teamId);
    final List<TeamSummaryResponse> teams;
    try {
      teams = await _teamRepository.fetchMyTeams();
    } catch (e, s) {
      Logger.e('팀 목록 다시 읽기 실패', tag: 'Chat', error: e, stackTrace: s);
      return;
    }
    final access = await accessRequest;
    // 기다리는 사이 다른 팀으로 옮겼으면 그쪽이 읽은 목록이 더 새롭다.
    if (isClosed || teamId != _teamId) return;

    _teams = teams;
    _isOwner = access.isOwner ?? _isOwner;
    _permissions = access.permissions ?? _permissions;
    if (teams.any((team) => team.id == teamId)) {
      _editChannels(emit, (channels) => channels);
    } else {
      await _leaveTeam(teamId, emit);
    }
  }

  /// 다른 사람이 나를 [_ChannelListTeamInvited.teamId] 팀에 바로 넣었다(알림
  /// `MEMBER_INVITED`). 팀 목록을 다시 읽어 그 팀을 보이게 한다.
  ///
  /// 팀이 없던 홈이면 그 팀으로 들어간다. 빈 화면이 초대받으면 여기에 보인다고
  /// 안내하기 때문이다. 보던 팀이 있으면 보던 화면은 두고 단축 바에만 붙인다.
  ///
  /// 목록이 없으면(읽는 중·실패) 하지 않는다. 그 읽기나 다시 시도가 새 팀까지 읽는다.
  /// 다시 읽기에 실패해도 보던 화면은 그대로 둔다.
  Future<void> _onTeamInvited(
    _ChannelListTeamInvited event,
    Emitter<ChannelListState> emit,
  ) async {
    if (state is! AsyncSuccess<ChannelListData>) return;
    if (_teams.any((team) => team.id == event.teamId)) return;

    final List<TeamSummaryResponse> teams;
    try {
      teams = await _teamRepository.fetchMyTeams();
    } catch (e, s) {
      Logger.e('초대받은 팀 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return;
    }
    if (isClosed || state is! AsyncSuccess<ChannelListData>) return;

    final viewing = _teamId;
    if (viewing == null) {
      _teams = teams;
      final next =
          teams.where((team) => team.id == event.teamId).firstOrNull ??
          teams.firstOrNull;
      if (next == null) return;
      emit(const ChannelListState.loading());
      await _loadChannels(next, emit);
      return;
    }
    // 읽는 사이 만든 팀이 아직 응답에 없으면, 지금 보는 팀을 잃고 다른 팀 이름으로
    // 그려진다. 그런 낡은 응답은 버린다. 정말 빠진 팀은 소켓·재연결이 처리한다.
    if (!teams.any((team) => team.id == viewing)) return;
    _teams = teams;
    // 채널은 그대로 두고 단축 바만 다시 그린다.
    _editChannels(emit, (channels) => channels);
  }

  void _apply(ChannelListChange change, Emitter<ChannelListState> emit) {
    _resyncChanges?.add(change);
    switch (change) {
      case ChannelUpserted(:final teamId, :final channel):
        if (teamId == _teamId) _upsert(channel, emit);
      case ChannelRemoved(:final channelId):
        _editChannels(
          emit,
          (channels) => [
            for (final channel in channels)
              if (channel.id != channelId) channel,
          ],
        );
      case UnreadCountChanged(:final channelId, :final unreadCount):
        _unreadDuringPoll?.add(change);
        // 서버는 내가 메시지를 보낼 때마다 보내므로 같은 값이 자주 온다. 화면은 그대로
        // 두되, 위에서 기록한 것은 다시 읽은 응답을 덮는 데 쓴다.
        if (_unread[channelId] == unreadCount) return;
        _unread = {..._unread, channelId: unreadCount};
        _editChannels(emit, (channels) => channels);
    }
  }

  /// [teamId] 팀의 안 읽은 수를 읽는다. 실패하면 로그를 남기고 null 을 준다.
  ///
  /// 끝났을 때 이보다 나중에 시작한 읽기가 있거나 다른 팀으로 옮겼어도 null 이다.
  Future<Map<String, int>?> _fetchUnread(int teamId) async {
    final request = ++_unreadRequest;
    final Map<String, int> unread;
    try {
      unread = await _unreadRepository.fetchTeamUnread(teamId);
    } catch (e, s) {
      // 숫자 없이도 채널은 보여 줄 수 있어 홈을 실패로 바꾸지 않는다.
      Logger.e('안 읽은 수 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return null;
    }
    if (request != _unreadRequest || teamId != _teamId) return null;
    return unread;
  }

  /// 팀이 바뀌었다. 이전 팀의 안 읽은 수와 진행 중인 읽기를 버린다.
  void _resetUnread() {
    _unread = const {};
    _unreadRequest++;
  }

  /// 홈이 보이는지([visible])·앱이 앞에 있는지([foreground])가 바뀌었다.
  ///
  /// 둘 다 참이면 [unreadPollInterval] 마다 다시 읽고, 하나라도 거짓이면 멈춘다.
  /// 멈춰 있다가 다시 읽게 되면 바로 한 번 읽는다. 가려진 동안 늘었을 수 있어서다.
  void _updatePolling({bool? visible, bool? foreground}) {
    // 닫는 중이다. [close] 가 기다리는 사이 처리된 이벤트가 타이머를 다시 만들면 닫힌
    // 뒤에도 남는다.
    if (_closing) return;
    final wasActive = _unreadTimer != null;
    _visible = visible ?? _visible;
    _foreground = foreground ?? _foreground;
    if (!_visible || !_foreground) {
      _unreadTimer?.cancel();
      _unreadTimer = null;
      return;
    }
    if (wasActive) return;
    // 처음 만들 때는 곧 목록과 함께 읽으므로 바로 읽지 않는다.
    if (visible != null || foreground != null) {
      add(const _ChannelListUnreadPolled());
    }
    // 닫힐 때 [close] 가 먼저 끄고 [_closing] 이 다시 만들지 않게 하므로, 닫힌 뒤에는
    // 불리지 않는다.
    _unreadTimer = Timer.periodic(
      unreadPollInterval,
      (_) => add(const _ChannelListUnreadPolled()),
    );
  }

  /// 보고 있는 팀의 안 읽은 수만 다시 읽어 바꾼다. 화면을 로딩으로 바꾸지 않는다.
  ///
  /// 목록이 없으면(읽는 중·실패·팀 없음) 하지 않는다. 읽기에 실패하면 보던 숫자를
  /// 둔다. 읽는 사이 소켓으로 온 숫자는 응답 위에 다시 덮는다.
  Future<void> _onUnreadPolled(
    _ChannelListUnreadPolled event,
    Emitter<ChannelListState> emit,
  ) async {
    final teamId = _teamId;
    if (state is! AsyncSuccess<ChannelListData> || teamId == null) return;
    // 앞 읽기가 아직 안 끝났다. 그 응답이 곧 온다.
    if (_unreadDuringPoll != null) return;

    final changes = _unreadDuringPoll = <UnreadCountChanged>[];
    final Map<String, int>? unread;
    try {
      unread = await _fetchUnread(teamId);
    } finally {
      _unreadDuringPoll = null;
    }
    if (isClosed || unread == null || teamId != _teamId) return;

    final next = {
      ...unread,
      for (final change in changes) change.channelId: change.unreadCount,
    };
    // 30초마다 같은 화면을 다시 그리지 않는다.
    if (mapEquals(next, _unread)) return;
    _unread = next;
    _editChannels(emit, (channels) => channels);
  }

  /// 같은 id 가 있으면 그 자리에서 바꾸고, 없으면 끝에 붙인 뒤 자리 값 순으로 놓는다.
  ///
  /// 내가 만든 채널은 시트 결과와 `channel:created` 이벤트로 두 번 오므로 id 로
  /// 하나만 남긴다. 다른 사람이 순서를 바꾸면 옮겨진 채널마다 새 자리 값을 실은
  /// `channel:updated` 가 와서, 다시 정렬해야 그 순서가 보인다.
  void _upsert(Channel channel, Emitter<ChannelListState> emit) =>
      _editChannels(
        emit,
        (channels) => _byPosition(
          channels.any((other) => other.id == channel.id)
              ? [
                  for (final other in channels)
                    other.id == channel.id ? channel : other,
                ]
              : [...channels, channel],
        ),
      );

  /// 내가 [teamId] 팀에서 빠졌다. 보던 팀이면 다른 팀으로 옮긴다.
  Future<void> _leaveTeam(int teamId, Emitter<ChannelListState> emit) async {
    _teams = [
      for (final team in _teams)
        if (team.id != teamId) team,
    ];
    if (teamId != _teamId) {
      // 단축 바에서 그 팀만 뺀다.
      _editChannels(emit, (channels) => channels);
      return;
    }

    final next = _teams.firstOrNull;
    if (next == null) {
      _showNoTeam(emit);
      return;
    }
    emit(const ChannelListState.loading());
    await _loadChannels(next, emit);
  }

  /// 보이는 채널 목록을 [edit] 결과로 바꾼다. 보이는 목록이 없으면 하지 않는다.
  void _editChannels(
    Emitter<ChannelListState> emit,
    List<Channel> Function(List<Channel> channels) edit,
  ) {
    final current = state;
    if (current is! AsyncSuccess<ChannelListData>) return;
    final team = _currentTeam();
    if (team == null) return;
    emit(ChannelListState.success(_homeOf(team, edit(_channels))));
  }

  /// 보고 있던 팀. 그 팀에서 나갔으면 첫 팀, 팀이 없으면 null.
  TeamSummaryResponse? _currentTeam() =>
      _teams.where((team) => team.id == _teamId).firstOrNull ??
      _teams.firstOrNull;

  /// 속한 팀이 하나도 없을 때의 홈.
  static const ChannelListData _noTeam = (
    teamId: null,
    workspaceName: '',
    isTeamOwner: false,
    canInviteMembers: false,
    canCreateChannels: false,
    canCreateProjects: false,
    workspaceShortcuts: [],
    channelGroups: [],
    unreadCounts: {},
  );

  void _showNoTeam(Emitter<ChannelListState> emit) {
    _teamId = null;
    _channels = const [];
    _resetProjects();
    _resetUnread();
    _follow(null);
    emit(const ChannelListState.success(_noTeam));
  }

  Future<void> _loadChannels(
    TeamSummaryResponse team,
    Emitter<ChannelListState> emit,
  ) async {
    _teamId = team.id;
    // 목록을 읽는 사이에 생긴 변경도 받도록 읽기 전에 구독한다. 그 사이 온 변경은
    // [_pending] 에 모인다. 이전 팀을 읽는 동안 모인 것은 이 팀과 관계없어 버린다.
    _pending.clear();
    _follow(team.id);
    _resetProjects();
    _projectsChangedWhileLoading = false;
    // 채널 목록과 같이 읽는다. 실패해도 던지지 않으므로 채널이 먼저 실패해도 남은
    // Future 가 처리되지 않은 오류가 되지 않는다.
    final projects = _fetchProjects(team.id);
    // 내 권한은 채널 목록과 같이 읽는다. 실패해도 던지지 않는다.
    _permissions = null;
    _isOwner = null;
    final accessRequest = _fetchAccess(team.id);
    // 안 읽은 수도 같이 읽는다. 실패해도 던지지 않는다.
    _resetUnread();
    final unreadRequest = _fetchUnread(team.id);

    final List<Channel> channels;
    try {
      channels = await _channelRepository.fetchChannels(team.id);
    } catch (e, s) {
      Logger.e('채널 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      if (team.id == _teamId) {
        emit(ChannelListState.failure(_reasonOf('채널 목록 조회 실패', e)));
      }
      return;
    }
    final access = await accessRequest;
    final unread = await unreadRequest;
    // 기다리는 사이 다른 팀으로 옮겼다면(팀에서 빠져 다음 팀을 읽는 등) 늦게 온 이
    // 응답이 지금 팀 화면을 덮지 않게 버린다.
    if (team.id != _teamId) return;
    _applyProjects(await projects);
    if (isClosed || team.id != _teamId) return;

    _permissions = access.permissions;
    _isOwner = access.isOwner;
    if (unread != null) _unread = unread;
    emit(ChannelListState.success(_homeOf(team, channels)));
    // 같은 변경이 목록에 이미 들어 있어도 upsert·삭제라 다시 반영해도 결과가 같다.
    final pending = [..._pending];
    _pending.clear();
    for (final change in pending) {
      _apply(change, emit);
    }
    if (_projectsChangedWhileLoading) {
      _projectsChangedWhileLoading = false;
      await _refreshProjects(emit);
    }
  }

  /// [teamId] 팀의 프로젝트 목록을 읽는다. 실패하면 로그를 남기고 null 을 준다.
  ///
  /// 끝났을 때 이보다 나중에 시작한 읽기가 있거나 다른 팀으로 옮겼어도 null 이다.
  Future<List<ProjectSummaryResponse>?> _fetchProjects(int teamId) async {
    final request = ++_projectsRequest;
    final List<ProjectSummaryResponse> projects;
    try {
      projects = await _projectRepository.fetchTeamProjects(teamId);
    } catch (e, s) {
      // 프로젝트 없이도 채널은 보여 줄 수 있어 홈을 실패로 바꾸지 않는다.
      Logger.e('프로젝트 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return null;
    }
    if (request != _projectsRequest || teamId != _teamId) return null;
    return projects;
  }

  /// 읽은 프로젝트 목록을 반영한다. null(실패·낡은 응답)이면 보던 목록을 둔다.
  void _applyProjects(List<ProjectSummaryResponse>? projects) {
    if (projects != null) _projects = projects;
  }

  /// 보고 있는 팀의 프로젝트가 바뀌었다. 목록을 읽는 중이면 다 읽은 뒤에 다시 읽는다.
  Future<void> _projectsChanged(Emitter<ChannelListState> emit) async {
    if (state is AsyncLoading<ChannelListData>) {
      _projectsChangedWhileLoading = true;
    } else {
      await _refreshProjects(emit);
    }
  }

  /// 프로젝트 목록만 다시 읽어 그룹을 다시 묶는다. 화면을 로딩으로 바꾸지 않는다.
  Future<void> _refreshProjects(Emitter<ChannelListState> emit) async {
    final teamId = _teamId;
    if (teamId == null) return;
    final projects = await _fetchProjects(teamId);
    if (isClosed || projects == null) return;
    _applyProjects(projects);
    _editChannels(emit, (channels) => channels);
  }

  /// 팀이 바뀌었다. 이전 팀의 프로젝트와 진행 중인 읽기를 버린다.
  void _resetProjects() {
    _projects = const [];
    _projectsRequest++;
  }

  /// [teamId] 팀의 소유자가 나인지와 내 권한. 못 읽은 값은 null 이다.
  ///
  /// 소유자인지는 팀 상세의 `ownerId` 로 본다. 팀 설정 화면과 같은 기준이다.
  /// 둘 다 메뉴 항목을 숨기는 데만 쓰고 서버가 다시 검사하므로, 못 읽었다고 홈을
  /// 실패로 만들지 않는다.
  Future<({bool? isOwner, Set<TeamPermission>? permissions})> _fetchAccess(
    int teamId,
  ) async {
    final TeamResponse team;
    final int myId;
    try {
      final teamRequest = _teamRepository.fetchTeam(teamId);
      final myIdRequest = _profileRepository.fetchMyId();
      await Future.wait([teamRequest, myIdRequest], eagerError: true);
      team = await teamRequest;
      myId = await myIdRequest;
    } catch (e, s) {
      Logger.e('팀 상세 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return (isOwner: null, permissions: null);
    }
    final isOwner = team.isOwnedBy(myId);
    try {
      final permissions = await _teamRepository.fetchMyPermissions(
        team,
        userId: myId,
      );
      return (isOwner: isOwner, permissions: permissions);
    } catch (e, s) {
      Logger.e('팀 권한 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return (isOwner: isOwner, permissions: null);
    }
  }

  /// 소켓 구독을 [teamId] 팀 방 하나로 맞춘다. null 이면 모두 나간다.
  void _follow(int? teamId) {
    if (teamId == _followedTeamId) return;
    final previous = _followedTeamId;
    if (previous != null) _socket.leaveTeam(previous);
    if (teamId != null) _socket.joinTeam(teamId);
    _followedTeamId = teamId;
  }

  @override
  Future<void> close() async {
    // 방 구독부터 끊는다. 구독 취소(cancel)는 비동기라 기다리는 동안 이벤트가 더 온다.
    _follow(null);
    // 타이머는 기다리기 전에 끈다. 화면이 닫힐 때 바로 멈춰야 하고, 기다리는 사이
    // 다시 만들지 않게 [_closing] 으로 막는다.
    _closing = true;
    _unreadTimer?.cancel();
    _unreadTimer = null;
    await _socketEvents.cancel();
    await _reconnects.cancel();
    await _invites.cancel();
    await _lifecycle?.cancel();
    return super.close();
  }

  /// [team] 홈 화면 데이터. 채널은 [_groupsOf] 로 묶는다.
  ///
  /// 묶기 전 [channels] 는 다음 변경에 쓰도록 [_channels] 에 남긴다.
  ChannelListData _homeOf(TeamSummaryResponse team, List<Channel> channels) {
    _channels = channels;
    return _homeData(team, channels);
  }

  ChannelListData _homeData(TeamSummaryResponse team, List<Channel> channels) =>
      (
        teamId: team.id,
        workspaceName: team.name,
        // 모르면 소유자가 아니라고 본다. 나가기가 보이고, 소유자면 서버가 막는다.
        isTeamOwner: _isOwner ?? false,
        // 권한을 모르면 보인다. 숨겨서 쓸 수 있는 사람이 못 쓰는 것보다, 보이고 서버가
        // 막는 쪽(초대 화면의 403 안내)이 낫다.
        canInviteMembers:
            _permissions?.contains(TeamPermission.manageInvites) ?? true,
        canCreateChannels:
            _permissions?.contains(TeamPermission.manageChannels) ?? true,
        canCreateProjects:
            _permissions?.contains(TeamPermission.manageProjects) ?? true,
        workspaceShortcuts: [
          for (final other in _teams)
            WorkspaceShortcut(
              id: other.id,
              initial: initialOf(other.name),
              color: _avatarColors[other.id % _avatarColors.length],
              isSelected: other.id == team.id,
            ),
        ],
        channelGroups: _groupsOf(channels),
        unreadCounts: _unread,
      );

  /// 채널을 프로젝트 순서대로 묶고, 어느 프로젝트에도 속하지 않은 채널은 맨 끝
  /// `채널` 그룹에 둔다. (웹 사이드바와 같은 순서)
  ///
  /// 채널이 없는 프로젝트도 빈 그룹으로 둬 그 프로젝트에 채널을 만들 수 있게 한다.
  /// 목록에 없는 프로젝트(볼 수 없거나 아직 못 읽은)의 채널은 이름 없는 그룹을 만들지
  /// 않고 `채널` 그룹에 둔다.
  List<ChannelGroup> _groupsOf(List<Channel> channels) {
    final known = {for (final project in _projects) project.id};
    return [
      for (final project in _projects)
        ChannelGroup(
          name: project.name,
          projectId: project.id,
          channels: [
            for (final channel in channels)
              if (channel.projectId == project.id) channel,
          ],
        ),
      ChannelGroup(
        name: '채널',
        channels: [
          for (final channel in channels)
            if (!known.contains(channel.projectId)) channel,
        ],
      ),
    ];
  }

  /// `팀 목록 조회 실패 · (503) 서비스를 잠시 사용할 수 없습니다.` 꼴의 실패 사유.
  static String _reasonOf(String stage, Object error) =>
      '$stage · ${failureMessageOf(error, '잠시 후 다시 시도해 주세요.')}';
}
