part of 'channel_files_bloc.dart';

/// 파일 공유 채널의 파일 목록 상태. 성공 시 [ChannelFileList] 를 담는다.
typedef ChannelFilesState = AsyncState<ChannelFileList>;

/// 불러온 파일 목록.
///
/// 더 불러오기·삭제 실패는 목록을 에러로 바꾸지 않고 [errorMessage] 로 한 번 알린다.
final class ChannelFileList extends Equatable {
  const ChannelFileList({
    required this.files,
    this.hasMore = false,
    this.loadingMore = false,
    this.deletingIds = const {},
    this.errorMessage,
  });

  /// 최신순.
  final List<ChannelFile> files;

  /// 서버에 더 이전 파일이 남아 있다.
  final bool hasMore;

  /// 이전 파일을 불러오는 중.
  final bool loadingMore;

  /// 지우는 중인 파일 id.
  final Set<String> deletingIds;

  /// 직전 더 불러오기·삭제가 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  @override
  List<Object?> get props => [
    files,
    hasMore,
    loadingMore,
    deletingIds,
    errorMessage,
  ];
}
