part of 'project_github_repos_bloc.dart';

sealed class ProjectGithubReposEvent extends Equatable {
  const ProjectGithubReposEvent();

  /// 연결된 저장소와 알림 채널 후보를 (다시) 읽는다.
  const factory ProjectGithubReposEvent.requested() =
      ProjectGithubReposRequested;

  /// [githubRepoUrl] 저장소를 연결한다.
  const factory ProjectGithubReposEvent.connected(String githubRepoUrl) =
      GithubRepoConnected;

  /// 연결 [repoId] 를 끊는다.
  const factory ProjectGithubReposEvent.disconnected(int repoId) =
      GithubRepoDisconnected;

  /// 연결 [repoId] 의 알림을 [channelId] 로 보낸다. null 이면 알림을 끈다.
  const factory ProjectGithubReposEvent.webhookChannelChanged(
    int repoId,
    int? channelId,
  ) = GithubWebhookChannelChanged;

  @override
  List<Object?> get props => [];
}

final class ProjectGithubReposRequested extends ProjectGithubReposEvent {
  const ProjectGithubReposRequested();
}

final class GithubRepoConnected extends ProjectGithubReposEvent {
  const GithubRepoConnected(this.githubRepoUrl);

  final String githubRepoUrl;

  @override
  List<Object?> get props => [githubRepoUrl];
}

final class GithubRepoDisconnected extends ProjectGithubReposEvent {
  const GithubRepoDisconnected(this.repoId);

  final int repoId;

  @override
  List<Object?> get props => [repoId];
}

final class GithubWebhookChannelChanged extends ProjectGithubReposEvent {
  const GithubWebhookChannelChanged(this.repoId, this.channelId);

  final int repoId;
  final int? channelId;

  @override
  List<Object?> get props => [repoId, channelId];
}
