import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/chat_socket.dart';
import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../profile/data/repositories/profile_repository.dart';
import '../../../data/model/chat_message_mapping.dart';
import '../../../data/model/message_socket_event.dart';
import '../../../data/model/responses/channel_file_page_response.dart';
import '../../../data/model/responses/channel_file_response.dart';
import '../../../data/repositories/chat_file_repository.dart';
import '../../../domain/channel_file.dart';

part 'channel_files_event.dart';
part 'channel_files_state.dart';

/// 파일 공유 채널의 파일 목록을 관리하는 Bloc.
///
/// 파일은 서버가 최신순으로 한 페이지씩 준다. 파일을 올리는 일은 채널 대화 Bloc 이
/// 메시지 첨부로 하고, 여기서는 소켓으로 첨부 메시지가 오면 첫 페이지를 다시 읽어 앞에
/// 붙이고, 메시지가 지워지면 그 메시지의 파일을 뺀다.
class ChannelFilesBloc extends Bloc<ChannelFilesEvent, ChannelFilesState> {
  ChannelFilesBloc({
    required this.channelId,
    required ChatFileRepository fileRepository,
    required ProfileRepository profileRepository,
    required ChatSocket socket,
    DateTime Function() now = DateTime.now,
  }) : _fileRepository = fileRepository,
       _profileRepository = profileRepository,
       _socket = socket,
       _now = now,
       super(const ChannelFilesState.initial()) {
    on<ChannelFilesRequested>(_onLoad);
    on<ChannelFilesMoreRequested>(_onLoadMore);
    on<ChannelFileDeleted>(_onDelete);
    on<_ChannelFilesSocketEventReceived>(_onSocketEvent);
    on<_ChannelFilesResynced>(_onResynced);

    _socketEvents = _socket.events
        .map(MessageSocketEvent.from)
        .where((event) => event != null)
        .listen((event) => add(_ChannelFilesSocketEventReceived(event!)));
    _reconnects = _socket.reconnected.listen(
      (_) => add(const _ChannelFilesResynced()),
    );
    // 채널 화면의 대화 Bloc 도 같은 방에 들어가지만, 그쪽에 기대지 않는다. 소켓은
    // 방마다 들어간 수를 세므로 두 번 들어가도 된다.
    _socket.joinChannel(channelId);
  }

  final int channelId;
  final ChatFileRepository _fileRepository;
  final ProfileRepository _profileRepository;
  final ChatSocket _socket;
  final DateTime Function() _now;

  late final StreamSubscription<MessageSocketEvent?> _socketEvents;
  late final StreamSubscription<void> _reconnects;

  /// 불러온 파일. 최신순.
  final _files = <ChannelFileResponse>[];

  /// 다음 페이지를 읽을 커서. null 이면 더 이전 파일이 없다.
  String? _cursor;

  /// 첫 페이지를 읽었는지. 읽기 전에는 소켓 이벤트로 목록을 고치지 않는다.
  bool _loaded = false;
  bool _loadingMore = false;

  /// 목록을 통째로 바꿀 때마다 늘린다. 그 전에 보낸 더 불러오기 응답은 버린다.
  int _generation = 0;

  /// 첫 페이지를 읽는 사이 첨부 메시지가 왔거나 다시 연결됐다. 그 응답에 빠졌을 수
  /// 있어 다 읽은 뒤 첫 페이지를 한 번 더 읽는다.
  bool _staleWhileLoading = false;

  /// 새 파일을 보려고 첫 페이지를 읽는 중. 그동안 또 오면 끝난 뒤 한 번만 더 읽는다.
  bool _refreshing = false;
  bool _refreshAgain = false;

  /// 지우는 중인 파일 id.
  final _deleting = <String>{};

  /// 지운 메시지. 지우기 전에 보낸 목록 요청의 응답이 늦게 와도 되살리지 않는다.
  final _removedMessages = <String>{};

  /// 내 계정 id. 내가 올린 파일만 지울 수 있게 보인다. 못 읽으면 null 이라 아무것도
  /// 지울 수 없게 보인다.
  int? _myId;

  Future<void> _onLoad(
    ChannelFilesRequested event,
    Emitter<ChannelFilesState> emit,
  ) async {
    emit(const ChannelFilesState.loading());
    _loaded = false;
    _staleWhileLoading = false;
    try {
      _myId ??= await _loadMyId();
      _replace(await _fileRepository.fetchFiles(channelId));
      _emit(emit);
    } catch (e, s) {
      Logger.e('채널 파일 목록 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      emit(ChannelFilesState.failure(failureMessageOf(e)));
      return;
    }
    if (_staleWhileLoading) {
      _staleWhileLoading = false;
      await _refreshLatest(emit);
    }
  }

  Future<void> _onLoadMore(
    ChannelFilesMoreRequested event,
    Emitter<ChannelFilesState> emit,
  ) async {
    final cursor = _cursor;
    if (!_loaded || _loadingMore || cursor == null) return;
    final generation = _generation;
    _loadingMore = true;
    _emit(emit);
    try {
      final page = await _fileRepository.fetchFiles(channelId, before: cursor);
      // 기다리는 사이 목록을 통째로 다시 읽었으면 이 응답은 맞지 않는 커서로 읽은 것이다.
      if (generation != _generation) return;
      _addAll(page.files);
      _cursor = page.nextCursor;
      _loadingMore = false;
      _emit(emit);
    } catch (e, s) {
      Logger.e('이전 채널 파일 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      if (generation != _generation) return;
      _loadingMore = false;
      _emit(emit, error: failureMessageOf(e, '이전 파일을 불러오지 못했어요.'));
    }
  }

  Future<void> _onDelete(
    ChannelFileDeleted event,
    Emitter<ChannelFilesState> emit,
  ) async {
    final file = _files
        .where((file) => file.fileId == event.fileId)
        .firstOrNull;
    if (file == null || !_deleting.add(file.fileId)) return;
    _emit(emit);
    try {
      await _fileRepository.deleteFile(channelId, file.fileId);
    } catch (e, s) {
      // 404 면 누가 먼저 지웠다. 목록에서만 빼면 된다.
      if (e is! DioException || e.response?.statusCode != 404) {
        Logger.e('채널 파일 삭제 실패', tag: 'Chat', error: e, stackTrace: s);
        _deleting.remove(file.fileId);
        _emit(emit, error: failureMessageOf(e, '파일을 지우지 못했어요.'));
        return;
      }
    }
    _deleting.remove(file.fileId);
    _removeMessage(file.messageId);
    _emit(emit);
  }

  Future<void> _onSocketEvent(
    _ChannelFilesSocketEventReceived event,
    Emitter<ChannelFilesState> emit,
  ) async {
    switch (event.event) {
      case MessageReceived(:final message)
          when message.channelId == channelId && message.attachments.isNotEmpty:
        if (!_loaded) {
          _staleWhileLoading = true;
          return;
        }
        await _refreshLatest(emit);
      case MessageDeleted(:final messageId):
        // 목록에 없어도 기록한다. 조회 중이면 지워지기 전의 응답이 늦게 올 수 있다.
        final shown = _files.any((file) => file.messageId == messageId);
        _removeMessage(messageId);
        if (_loaded && shown) _emit(emit);
      default:
        break;
    }
  }

  /// 끊긴 동안 올라오거나 지워진 파일은 이벤트로 오지 않아 첫 페이지부터 다시 읽는다.
  Future<void> _onResynced(
    _ChannelFilesResynced event,
    Emitter<ChannelFilesState> emit,
  ) async {
    if (!_loaded) {
      _staleWhileLoading = true;
      return;
    }
    try {
      _replace(await _fileRepository.fetchFiles(channelId));
      _emit(emit);
    } catch (e, s) {
      Logger.e('채널 파일 다시 읽기 실패', tag: 'Chat', error: e, stackTrace: s);
    }
  }

  /// 소켓 메시지에는 목록의 파일 id 가 없어 첫 페이지를 다시 읽어 앞에 붙인다. 읽는
  /// 중에 또 불리면 요청을 겹치지 않고 끝난 뒤 한 번만 더 읽는다.
  Future<void> _refreshLatest(Emitter<ChannelFilesState> emit) async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _refreshAgain = false;
        final generation = _generation;
        final page = await _fileRepository.fetchFiles(channelId);
        // 기다리는 사이 목록을 통째로 다시 읽었으면 그쪽이 더 새롭다.
        if (generation != _generation) continue;
        final known = {for (final file in _files) file.fileId};
        if (page.nextCursor != null &&
            !page.files.any((file) => known.contains(file.fileId))) {
          // 한 페이지가 모두 새 파일이면 보던 목록과의 사이에 빠진 파일이 있을 수 있다.
          // 커서까지 새로 잡아 더 보기로 이어 읽게 한다.
          _replace(page);
        } else {
          _prepend(page.files);
        }
        _emit(emit);
      } while (_refreshAgain && !isClosed);
    } catch (e, s) {
      Logger.e('새 채널 파일 조회 실패', tag: 'Chat', error: e, stackTrace: s);
    } finally {
      _refreshing = false;
    }
  }

  Future<int?> _loadMyId() async {
    try {
      return await _profileRepository.fetchMyId();
    } catch (e, s) {
      // 내 id 를 몰라도 목록은 보여 준다. 지우기 버튼만 숨는다.
      Logger.e('내 정보 조회 실패', tag: 'Chat', error: e, stackTrace: s);
      return null;
    }
  }

  void _replace(ChannelFilePageResponse page) {
    _generation++;
    _loaded = true;
    _loadingMore = false;
    _files.clear();
    _addAll(page.files);
    _cursor = page.nextCursor;
  }

  /// 이미 있는 파일은 빼고 뒤에 붙인다.
  void _addAll(List<ChannelFileResponse> files) {
    final known = {for (final file in _files) file.fileId};
    _files.addAll(files.where((file) => _isNew(file, known)));
  }

  /// 최근 파일 한 페이지를 앞에 붙인다. 이미 불러온 파일과 겹치는 것은 빼고, 커서는
  /// 그대로 둔다. 커서는 이미 불러온 마지막 파일 다음을 가리키기 때문이다.
  void _prepend(List<ChannelFileResponse> files) {
    final known = {for (final file in _files) file.fileId};
    _files.insertAll(0, files.where((file) => _isNew(file, known)));
  }

  bool _isNew(ChannelFileResponse file, Set<String> known) =>
      !known.contains(file.fileId) &&
      !_removedMessages.contains(file.messageId);

  void _removeMessage(String messageId) {
    _removedMessages.add(messageId);
    _files.removeWhere((file) => file.messageId == messageId);
  }

  void _emit(Emitter<ChannelFilesState> emit, {String? error}) {
    final list = _listOf();
    // 같은 사유로 연달아 실패하면 상태가 같아 무시된다. 사유 없는 상태를 먼저 내서
    // 화면이 매번 알리게 한다.
    if (error != null) emit(ChannelFilesState.success(list));
    emit(
      ChannelFilesState.success(
        error == null
            ? list
            : ChannelFileList(
                files: list.files,
                hasMore: list.hasMore,
                loadingMore: list.loadingMore,
                deletingIds: list.deletingIds,
                errorMessage: error,
              ),
      ),
    );
  }

  ChannelFileList _listOf() {
    final now = _now();
    return ChannelFileList(
      files: [
        for (final file in _files)
          ChannelFile(
            id: file.fileId,
            messageId: file.messageId,
            attachmentIndex: file.attachmentIndex,
            name: file.fileName,
            size: file.fileSize,
            mimeType: file.mimeType,
            uploaderName: file.uploaderName,
            uploadedAt: chatTimestampOf(file.uploadedAt, now: now),
            spoiler: file.spoiler,
            deletable: _myId != null && file.uploaderId == _myId,
          ),
      ],
      hasMore: _cursor != null,
      loadingMore: _loadingMore,
      deletingIds: Set.unmodifiable(_deleting),
    );
  }

  @override
  Future<void> close() async {
    _socket.leaveChannel(channelId);
    await _socketEvents.cancel();
    await _reconnects.cancel();
    return super.close();
  }
}
