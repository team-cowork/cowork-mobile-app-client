part of 'project_github_repos_bloc.dart';

typedef ProjectGithubReposState = AsyncState<ProjectGithubReposData>;

/// 저장소 연결 화면의 데이터.
class ProjectGithubReposData extends Equatable {
  const ProjectGithubReposData({
    required this.repos,
    required this.channels,
    this.busy = false,
  });

  /// 연결된 저장소. 연결한 순서다.
  final List<ProjectGithubRepoResponse> repos;

  /// 알림 채널 후보. 이 프로젝트에 속한 채널이고, 웹훅 채널이 앞에 온다.
  final List<Channel> channels;

  /// 연결·해제·알림 채널 변경을 보내는 중인지. 그동안 화면의 동작을 잠근다.
  final bool busy;

  ProjectGithubReposData copyWith({
    List<ProjectGithubRepoResponse>? repos,
    bool? busy,
  }) => ProjectGithubReposData(
    repos: repos ?? this.repos,
    channels: channels,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [repos, channels, busy];
}
