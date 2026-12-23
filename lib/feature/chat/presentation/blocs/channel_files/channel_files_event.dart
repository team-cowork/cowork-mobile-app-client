part of 'channel_files_bloc.dart';

sealed class ChannelFilesEvent extends Equatable {
  const ChannelFilesEvent();

  /// 최근 파일부터 다시 불러온다.
  const factory ChannelFilesEvent.requested() = ChannelFilesRequested;

  /// 지금 보이는 것보다 이전에 올라온 파일을 불러온다.
  const factory ChannelFilesEvent.moreRequested() = ChannelFilesMoreRequested;

  /// 내가 올린 파일을 지운다. 그 파일이 붙은 메시지의 다른 파일도 같이 지워진다.
  const factory ChannelFilesEvent.deleted(String fileId) = ChannelFileDeleted;

  @override
  List<Object?> get props => [];
}

final class ChannelFilesRequested extends ChannelFilesEvent {
  const ChannelFilesRequested();
}

final class ChannelFilesMoreRequested extends ChannelFilesEvent {
  const ChannelFilesMoreRequested();
}

final class ChannelFileDeleted extends ChannelFilesEvent {
  const ChannelFileDeleted(this.fileId);

  final String fileId;

  @override
  List<Object?> get props => [fileId];
}

/// 소켓으로 파일 목록에 반영할 이벤트가 왔다. 화면이 아니라 Bloc 이 스스로 넣는다.
final class _ChannelFilesSocketEventReceived extends ChannelFilesEvent {
  const _ChannelFilesSocketEventReceived(this.event);

  final MessageSocketEvent event;

  @override
  List<Object?> get props => [event];
}

/// 소켓이 끊김 복구 없이 다시 붙었다. Bloc 이 스스로 넣는다.
final class _ChannelFilesResynced extends ChannelFilesEvent {
  const _ChannelFilesResynced();
}
