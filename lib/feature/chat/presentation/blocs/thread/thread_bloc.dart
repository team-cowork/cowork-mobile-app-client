import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/chat_socket.dart';
import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/domain/profile_entity.dart';
import '../../../../../shared/utils/chat_author.dart';
import '../../../../../shared/utils/client_message_id.dart';
import '../../../../channel/data/model/requests/create_thread_request.dart';
import '../../../../channel/data/model/requests/update_thread_request.dart';
import '../../../../channel/data/model/responses/thread_response.dart';
import '../../../../channel/data/repositories/channel_repository.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/chat_message_mapping.dart';
import '../../../data/model/message_embed_updates.dart';
import '../../../data/model/message_socket_event.dart';
import '../../../data/model/requests/send_message_request.dart';
import '../../../data/model/responses/message_response.dart';
import '../../../data/repositories/message_repository.dart';
import '../../../domain/message_thread.dart';

part 'thread_event.dart';
part 'thread_state.dart';

/// 스레드 화면 상태를 관리하는 Bloc.
///
/// 스레드는 [parentMessageId] 메시지와 거기에 달린 답글이다. 답글을 읽은 뒤에는 채널
/// 방을 소켓으로 구독해 새 답글·수정·삭제를 반영한다. 전송은 서버가 큐에 넣고 바로
/// 돌아오므로, 저장된 답글이 소켓으로 와야 목록에 나타난다. 그 답글이
/// [confirmTimeout] 안에 오지 않거나 소켓이 끊김 복구 없이 다시 붙으면 답글을 다시 읽어
/// 맞춘다.
///
/// 스레드 이름·보관 여부도 소켓(`thread:*`)으로 받아 바꾼다. 이름을 붙여 스레드를 만들면
/// 서버는 부모 메시지를 확인한 뒤에 확정(`thread:created`)하거나 거부(`thread:rejected`)
/// 한다. 확정되기 전에는 이름을 먼저 보이고, 거부되거나 [confirmTimeout] 안에 확정되지
/// 않으면 이름을 거두고 알린다.
class ThreadBloc extends Bloc<ThreadEvent, ThreadState> {
  ThreadBloc({
    required this.channelId,
    required this.parentMessageId,
    required ChannelRepository channelRepository,
    required MessageRepository messageRepository,
    required ProfileRepository profileRepository,
    required ChatSocket socket,
    this.confirmTimeout = const Duration(seconds: 10),
  }) : _channelRepository = channelRepository,
       _messageRepository = messageRepository,
       _profileRepository = profileRepository,
       _socket = socket,
       super(const ThreadState.initial()) {
    on<ThreadRequested>(_onLoad);
    on<ThreadReplySent>(_onSend);
    on<ThreadRenamed>(_onRename);
    on<ThreadArchivedChanged>(_onArchive);
    on<_ThreadSocketEventReceived>(_onSocketEvent);
    on<_ThreadAuthorsResolved>(_onAuthorsResolved);
    on<_ThreadConfirmTimedOut>(_onConfirmTimedOut);
    on<_ThreadCreateTimedOut>(_onCreateTimedOut);
    on<_ThreadResynced>(_onResynced);

    _socketEvents = _socket.events
        .map(MessageSocketEvent.from)
        .where((event) => event != null)
        .listen((event) => add(_ThreadSocketEventReceived(event!)));
    _reconnects = _socket.reconnected.listen(
      (_) => add(const _ThreadResynced()),
    );
    // 답글을 읽는 사이에 온 것도 받도록 읽기 전에 들어간다.
    _socket.joinChannel(channelId);
  }

  final int channelId;

  /// 스레드의 부모(맨 위) 메시지 id.
  final String parentMessageId;

  /// 보낸 답글이 소켓으로 저장돼 오기를, 만든 스레드가 확정되기를 기다리는 시간.
  final Duration confirmTimeout;

  final ChannelRepository _channelRepository;
  final MessageRepository _messageRepository;
  final ProfileRepository _profileRepository;
  final ChatSocket _socket;
  late final StreamSubscription<MessageSocketEvent?> _socketEvents;
  late final StreamSubscription<void> _reconnects;

  ChannelHeader? _header;

  /// 이 부모 메시지에 이름을 붙여 만든 스레드. 만든 적이 없거나 못 읽었으면 null.
  ThreadResponse? _thread;

  /// [_thread] 가 null 인 게 '만든 적 없음'이 맞는지. 스레드 조회가 실패했으면 false 다.
  /// 이미 있는 스레드를 모르고 새로 만들면 서버가 부모 메시지 하나에 스레드 하나만
  /// 허용해서 실패한다.
  bool _threadKnown = false;

  /// 만들기를 요청하고 확정을 기다리는 스레드 id. 확정 전에는 [_thread] 에 이 스레드가
  /// 들어 있지만 서버가 아직 찾지 못해 바꿀 수 없다.
  int? _creatingThreadId;

  /// 만들기 응답보다 먼저 거부가 온 스레드 id.
  int? _rejectedThreadId;

  /// [_creatingThreadId] 의 확정 확인 타이머.
  Timer? _createTimer;

  /// 소켓(`thread:*`)으로 받거나 직접 바꿔 스레드 정보를 새로 받은 횟수. 스레드를 읽는
  /// 사이 늘었으면 읽은 값이 그보다 오래됐으니 버린다.
  int _threadRevision = 0;

  /// 이름을 바꾸는 중인지. 연달아 눌러 스레드를 두 번 만들지 않게 막는다.
  bool _renaming = false;

  /// 소켓 이벤트를 반영하다 생긴, 화면에 한 번 알릴 사유.
  String? _socketError;

  /// 부모 메시지. 불러오기에 성공하면 채워진다.
  MessageResponse? _root;

  /// 부모 메시지가 지워졌다. 답글을 달 곳이 없어 화면을 실패로 바꾼다.
  bool _rootDeleted = false;

  /// 보이는 답글. 시간 오름차순(오래된 답글이 앞)이다.
  final _replies = <MessageResponse>[];

  /// 작성자 id 별 표시 이름.
  final _authors = <int, ProfileEntity>{};

  /// 이름을 받아 오는 중인 작성자. 같은 사람을 여러 번 묻지 않는다.
  final _resolving = <int>{};

  /// 답글을 읽는 동안 온 소켓 이벤트. 목록을 받은 뒤 순서대로 반영한다.
  final _pending = <MessageSocketEvent>[];

  /// 답글을 다시 읽는 동안 온 미리보기 갱신. 다시 읽은 답글에 붙인다.
  final _embedUpdates = MessageEmbedUpdates();

  /// 보낸 답글(`clientMessageId`)별 저장 확인 타이머.
  final _confirmTimers = <String, Timer>{};

  Future<void> _onLoad(ThreadRequested event, Emitter<ThreadState> emit) async {
    emit(const ThreadState.loading());
    _root = null;
    _rootDeleted = false;
    _threadKnown = false;
    _pending.clear();
    try {
      final headerRequest = _channelRepository.fetchChannelHeader(channelId);
      // 안에서 실패를 받아 던지지 않으므로, 다른 요청과 같이 보내 두고 기다리기만 한다.
      final threadRequest = _lookUpThread();
      final rootRequest = _messageRepository.fetchMessage(
        channelId,
        parentMessageId,
      );
      final repliesRequest = _messageRepository.fetchReplies(
        channelId,
        parentMessageId,
      );
      // 셋은 같이 보내고, 하나라도 실패하면 그 예외를 그대로 받는다.
      await Future.wait([
        headerRequest,
        rootRequest,
        repliesRequest,
      ], eagerError: true);
      final header = await headerRequest;
      final root = await rootRequest;
      final replies = await repliesRequest;
      await _fetchAuthors([root, ...replies]);

      final lookup = await threadRequest;
      _header = header;
      _root = root;
      // 확정을 기다리는 스레드는 아직 목록에 없으니, 못 찾아도 보이던 이름을 둔다.
      if (lookup.thread case final found?) {
        _settle(found);
      } else if (_creatingThreadId == null) {
        _thread = null;
        _threadKnown = lookup.known;
      }
      _replies
        ..clear()
        ..addAll(replies.reversed);
    } catch (e, s) {
      Logger.e('스레드 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      emit(ThreadState.failure(failureMessageOf(e)));
      return;
    }

    for (final change in _pending) {
      _apply(change);
    }
    _pending.clear();
    _emit(emit, error: _socketError);
    _socketError = null;
  }

  /// 이 스레드의 이름·보관 정보. 못 읽어도 답글은 보이도록 null 로 두되, 못 읽은 것과
  /// 없는 것을 `known` 으로 가른다.
  Future<({ThreadResponse? thread, bool known})> _lookUpThread() async {
    try {
      final thread = await _channelRepository.fetchThread(
        channelId,
        parentMessageId,
      );
      return (thread: thread, known: true);
    } catch (e, s) {
      Logger.e('스레드 이름 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return (thread: null, known: false);
    }
  }

  Future<void> _onRename(ThreadRenamed event, Emitter<ThreadState> emit) async {
    final name = event.name.trim();
    if (_root == null || name.isEmpty || _renaming) return;
    if (_creatingThreadId != null) {
      _emit(emit, error: _creatingMessage);
      return;
    }
    _renaming = true;
    try {
      // 스레드를 읽지 못했던 채로는 새로 만들지 않는다. 이미 있으면 만들기가 실패한다.
      if (!_threadKnown) {
        final revision = _threadRevision;
        final found = await _channelRepository.fetchThread(
          channelId,
          parentMessageId,
        );
        // 없으면 만들었는지 몰랐던 스레드도 만들지 못한 것이니 새로 만든다. 읽는 사이
        // 소켓으로 바뀌었으면 그쪽이 더 최근이라 읽은 값을 버린다.
        if (revision == _threadRevision) _thread = found;
        _threadKnown = true;
      }
      final before = _thread;
      if (before == null) {
        final created = await _channelRepository.createThread(
          channelId,
          CreateThreadRequest(name: name, parentMessageId: parentMessageId),
        );
        // 응답보다 소켓이 먼저 왔을 수 있다.
        if (_rejectedThreadId == created.id) {
          _emit(emit, error: _rejectedMessage);
          return;
        }
        if (_thread?.id != created.id) {
          _thread = created;
          _waitForCreated(created.id);
        }
      } else {
        _thread = await _channelRepository.updateThread(
          channelId,
          before.id,
          UpdateThreadRequest(name: name),
        );
        _threadRevision++;
      }
      _emit(emit);
    } catch (e, s) {
      Logger.e('스레드 이름 변경 실패', tag: 'Chat', error: e, stackTrace: s);
      _emit(emit, error: _reasonOf('스레드 이름을 바꾸지 못했어요.', e));
    } finally {
      _renaming = false;
    }
  }

  Future<void> _onArchive(
    ThreadArchivedChanged event,
    Emitter<ThreadState> emit,
  ) async {
    final thread = _thread;
    if (_root == null || thread == null) return;
    if (_creatingThreadId != null) {
      _emit(emit, error: _creatingMessage);
      return;
    }
    try {
      _thread = await _channelRepository.updateThread(
        channelId,
        thread.id,
        UpdateThreadRequest(isArchived: event.archived),
      );
      _threadRevision++;
      _emit(emit);
    } catch (e, s) {
      Logger.e('스레드 보관 변경 실패', tag: 'Chat', error: e, stackTrace: s);
      _emit(
        emit,
        error: _reasonOf(
          event.archived ? '스레드를 보관하지 못했어요.' : '스레드 보관을 풀지 못했어요.',
          e,
        ),
      );
    }
  }

  Future<void> _onSend(ThreadReplySent event, Emitter<ThreadState> emit) async {
    final text = event.text.trim();
    if (_root == null || text.isEmpty) return;

    final clientMessageId = newClientMessageId();
    try {
      await _messageRepository.sendMessage(
        channelId,
        SendMessageRequest(
          content: text,
          clientMessageId: clientMessageId,
          parentMessageId: parentMessageId,
        ),
      );
    } catch (e, s) {
      Logger.e('답글 전송 실패', tag: 'Chat', error: e, stackTrace: s);
      _emit(emit, error: _reasonOf('답글을 보내지 못했어요.', e));
      return;
    }
    // 전송 응답보다 저장된 답글이 소켓으로 먼저 왔으면 기다릴 것이 없다.
    if (!_hasReply(clientMessageId) && !isClosed) {
      _confirmTimers[clientMessageId] = Timer(
        confirmTimeout,
        () => add(_ThreadConfirmTimedOut(clientMessageId)),
      );
    }
  }

  void _onSocketEvent(
    _ThreadSocketEventReceived event,
    Emitter<ThreadState> emit,
  ) {
    if (event.event case final MessageEmbedsUpdated update) {
      _embedUpdates.record(update);
    }
    if (_root == null) {
      _pending.add(event.event);
      return;
    }
    if (_apply(event.event)) _emit(emit, error: _socketError);
    _socketError = null;
  }

  /// 만든 스레드가 기다린 시간 안에 확정되지 않았다. 스레드를 다시 읽어 보고, 없으면
  /// 만들지 못한 것으로 보고 이름을 거둔다. 다시 읽지 못하면 이름은 두고 확인하지
  /// 못했다고 알린다. 다음 이름 변경 때 다시 읽는다.
  Future<void> _onCreateTimedOut(
    _ThreadCreateTimedOut event,
    Emitter<ThreadState> emit,
  ) async {
    if (_creatingThreadId != event.threadId) return;
    final lookup = await _lookUpThread();
    // 다시 읽는 사이 소켓으로 확정이나 거부가 왔다.
    if (_creatingThreadId != event.threadId) return;
    _creatingThreadId = null;
    _createTimer = null;
    if (!lookup.known) {
      _threadKnown = false;
      _emit(emit, error: '스레드를 만들었는지 확인하지 못했어요.');
      return;
    }
    _thread = lookup.thread;
    _threadKnown = true;
    _emit(emit, error: lookup.thread == null ? _rejectedMessage : null);
  }

  /// 보낸 답글이 소켓으로 오지 않았다. 답글을 다시 읽어 보고, 그래도 없으면 저장되지
  /// 않은 것으로 보고 알린다.
  Future<void> _onConfirmTimedOut(
    _ThreadConfirmTimedOut event,
    Emitter<ThreadState> emit,
  ) async {
    _confirmTimers.remove(event.clientMessageId);
    if (_hasReply(event.clientMessageId)) return;
    try {
      await _syncReplies();
    } catch (e, s) {
      Logger.e('보낸 답글 확인 실패', tag: 'Chat', error: e, stackTrace: s);
    }
    if (_hasReply(event.clientMessageId)) {
      _emit(emit);
      return;
    }
    _emit(emit, error: '답글이 전송되지 않았어요. 다시 보내 주세요.');
  }

  /// 소켓이 끊김 복구 없이 다시 붙었다. 끊긴 동안의 변경을 다시 읽어 맞춘다.
  Future<void> _onResynced(
    _ThreadResynced event,
    Emitter<ThreadState> emit,
  ) async {
    if (_root == null) return;
    final revision = _threadRevision;
    final lookup = _lookUpThread();
    try {
      await _syncReplies();
    } catch (e, s) {
      Logger.e('재연결 후 답글 동기화 실패', tag: 'Chat', error: e, stackTrace: s);
      return;
    }
    // 끊긴 사이 바뀐 이름·보관 여부를 맞춘다. 확정을 기다리는 스레드는 아직 목록에 없을
    // 수 있어, 찾았을 때만 확정으로 본다. 읽는 사이 소켓으로 바뀌었으면 읽은 값을 버린다.
    final (:thread, :known) = await lookup;
    if (revision == _threadRevision) {
      if (thread != null) {
        _settle(thread);
      } else if (known && _creatingThreadId == null) {
        _thread = null;
        _threadKnown = true;
      }
    }
    _emit(emit);
  }

  void _onAuthorsResolved(
    _ThreadAuthorsResolved event,
    Emitter<ThreadState> emit,
  ) {
    for (final author in event.authors) {
      _authors[author.id] = author;
    }
    if (_root != null) _emit(emit);
  }

  /// 소켓 이벤트를 부모 메시지·[_replies] 에 반영한다. 바뀐 게 있으면 true.
  bool _apply(MessageSocketEvent event) {
    switch (event) {
      case MessageReceived(:final message):
        if (message.channelId != channelId ||
            message.parentMessageId != parentMessageId) {
          return false;
        }
        final index = _replies.indexWhere((other) => other.id == message.id);
        if (index == -1) {
          _replies.add(message);
        } else {
          _replies[index] = message;
        }
        _confirmTimers.remove(message.clientMessageId)?.cancel();
        if (message.personId case final id? when !_authors.containsKey(id)) {
          _resolveAuthorsLater([id]);
        }
        return true;
      case MessageEdited(:final messageId, :final content):
        final root = _root;
        if (root != null && root.id == messageId) {
          _root = root.copyWith(content: content);
          return true;
        }
        final index = _replies.indexWhere((other) => other.id == messageId);
        if (index == -1) return false;
        _replies[index] = _replies[index].copyWith(content: content);
        return true;
      case MessageEmbedsUpdated(:final messageId, :final embeds):
        return _update(
          messageId,
          (message) => message.copyWith(embeds: embeds),
        );
      case MessageDeleted(:final messageId):
        if (_root?.id == messageId) {
          _rootDeleted = true;
          return true;
        }
        final before = _replies.length;
        _replies.removeWhere((other) => other.id == messageId);
        return _replies.length != before;
      case ChannelAccessLost():
        // 채널 화면이 사유를 알리고 위에 열린 스레드까지 걷는다.
        return false;
      case ThreadChanged(:final thread):
        if (thread.channelId != channelId ||
            thread.parentMessageId != parentMessageId) {
          return false;
        }
        _threadRevision++;
        final before = _thread;
        _settle(thread);
        return before != thread;
      case ThreadRejected(:final id, :final channelId, :final parentMessageId):
        if (channelId != this.channelId ||
            parentMessageId != this.parentMessageId) {
          return false;
        }
        _rejectedThreadId = id;
        if (_thread?.id != id) return false;
        _threadRevision++;
        if (_creatingThreadId == id) {
          _creatingThreadId = null;
          _createTimer?.cancel();
          _createTimer = null;
          _socketError = _rejectedMessage;
        }
        _thread = null;
        _threadKnown = true;
        return true;
      case ReactionChanged(:final channelId) || PinChanged(:final channelId)
          when channelId != this.channelId:
        return false;
      case ReactionChanged(:final messageId, :final emoji, :final count):
        // 스레드 화면에는 반응을 다는 곳이 없어 수만 맞춘다. 내 반응 여부는 읽어 온
        // 값 그대로다.
        return _update(
          messageId,
          (message) => withReactionChanged(message, emoji, count: count),
        );
      case PinChanged(:final messageId, :final pinned):
        return _update(
          messageId,
          (message) => message.isPinned == pinned
              ? message
              : message.copyWith(isPinned: pinned),
        );
    }
  }

  /// 서버가 확정한 [thread] 로 바꾼다. 만들고 기다리던 스레드면 기다림을 끝낸다.
  void _settle(ThreadResponse thread) {
    if (_creatingThreadId == thread.id) {
      _creatingThreadId = null;
      _createTimer?.cancel();
      _createTimer = null;
    }
    _thread = thread;
    _threadKnown = true;
  }

  /// 만든 스레드 [threadId] 가 확정되기를 기다린다.
  void _waitForCreated(int threadId) {
    _creatingThreadId = threadId;
    _createTimer?.cancel();
    if (isClosed) return;
    _createTimer = Timer(
      confirmTimeout,
      () => add(_ThreadCreateTimedOut(threadId)),
    );
  }

  /// 부모 메시지나 답글 중 [messageId] 를 [change] 로 바꾼다. 바뀐 게 있으면 true.
  bool _update(
    String messageId,
    MessageResponse Function(MessageResponse message) change,
  ) {
    final root = _root;
    if (root != null && root.id == messageId) {
      _root = change(root);
      return _root != root;
    }
    final index = _replies.indexWhere((other) => other.id == messageId);
    if (index == -1) return false;
    final before = _replies[index];
    _replies[index] = change(before);
    return _replies[index] != before;
  }

  /// 답글을 처음부터 다시 읽어 [_replies] 와 맞춘다.
  ///
  /// 읽은 범위 안의 답글은 서버 것으로 바꾸고(그 사이 지워진 것은 빠진다), 읽는 사이
  /// 소켓으로 먼저 온 더 최근 답글은 그 뒤에 둔다.
  Future<void> _syncReplies() async {
    final fetched = await _embedUpdates.load(() async {
      final fetched = await _messageRepository.fetchReplies(
        channelId,
        parentMessageId,
      );
      await _fetchAuthors(fetched);
      return fetched;
    });

    final fetchedIds = {for (final reply in fetched) reply.id};
    final newest = fetched.firstOrNull;
    final newer = [
      for (final reply in _replies)
        if (!fetchedIds.contains(reply.id) &&
            (newest == null || reply.createdAt.isAfter(newest.createdAt)))
          reply,
    ];
    for (final reply in fetched) {
      _confirmTimers.remove(reply.clientMessageId)?.cancel();
    }
    _replies
      ..clear()
      ..addAll(fetched.reversed)
      ..addAll(newer);
  }

  /// [messages] 작성자 중 이름을 모르는 사람을 한꺼번에 받아 [_authors] 에 넣는다.
  Future<void> _fetchAuthors(Iterable<MessageResponse> messages) async {
    final unknown = {
      for (final message in messages)
        if (message.personId case final id? when !_authors.containsKey(id)) id,
    };
    if (unknown.isEmpty) return;
    for (final user in await _profileRepository.fetchDisplayNames(unknown)) {
      _authors[user.id] = chatAuthorOf(user.id, user.displayName);
    }
  }

  /// 소켓으로 온 답글의 작성자 이름을 기다리지 않고 받아 온다. 그동안은
  /// [unknownChatAuthor] 로 보이고, 받아 오면 [_ThreadAuthorsResolved] 로 바꾼다.
  void _resolveAuthorsLater(Iterable<int> authorIds) {
    final ids = authorIds.where(_resolving.add).toList();
    if (ids.isEmpty) return;
    _profileRepository
        .fetchDisplayNames(ids)
        .then((users) {
          if (isClosed) return;
          add(
            _ThreadAuthorsResolved([
              for (final user in users) chatAuthorOf(user.id, user.displayName),
            ]),
          );
        })
        .catchError((Object e, StackTrace s) {
          Logger.e('작성자 이름 조회 실패', tag: 'Chat', error: e, stackTrace: s);
        })
        .whenComplete(() => _resolving.removeAll(ids));
  }

  void _emit(Emitter<ThreadState> emit, {String? error}) {
    final root = _root;
    final header = _header;
    if (root == null || header == null) return;
    if (_rootDeleted) {
      emit(const ThreadState.failure('원본 메시지가 삭제됐어요.'));
      return;
    }
    final now = DateTime.now();
    final conversation = ThreadConversation(
      thread: MessageThread(
        channelName: header.name,
        channelType: header.type,
        name: _thread?.name,
        isArchived: _thread?.isArchived ?? false,
        rootMessage: chatMessageOf(root, _authorOf(root), now: now),
        replies: [
          for (final reply in _replies)
            chatMessageOf(reply, _authorOf(reply), now: now),
        ],
      ),
    );
    // 같은 사유로 연달아 실패하면 상태가 같아 무시된다. 사유 없는 상태를 먼저 내서
    // 화면이 매번 알리게 한다.
    if (error != null) emit(ThreadState.success(conversation));
    emit(
      ThreadState.success(
        error == null ? conversation : conversation.withError(error),
      ),
    );
  }

  ProfileEntity _authorOf(MessageResponse message) =>
      messageAuthorOf(message, _authors);

  bool _hasReply(String clientMessageId) =>
      _replies.any((reply) => reply.clientMessageId == clientMessageId);

  static const _creatingMessage = '스레드를 만드는 중이에요. 잠시 뒤 다시 해 주세요.';

  static const _rejectedMessage = '스레드를 만들지 못했어요.';

  static String _reasonOf(String fallback, Object error) =>
      failureMessageOf(error) ?? fallback;

  @override
  Future<void> close() async {
    _socket.leaveChannel(channelId);
    for (final timer in _confirmTimers.values) {
      timer.cancel();
    }
    _confirmTimers.clear();
    _createTimer?.cancel();
    await _socketEvents.cancel();
    await _reconnects.cancel();
    return super.close();
  }
}
