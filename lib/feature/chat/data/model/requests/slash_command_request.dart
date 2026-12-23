import 'package:freezed_annotation/freezed_annotation.dart';

part 'slash_command_request.freezed.dart';
part 'slash_command_request.g.dart';

/// `POST /chat/channels/{channelId}/slash-commands` 요청 본문.
///
/// 서버는 커맨드를 큐에 넣고 `queued` 만 돌려준다. 결과는 채널의 SYSTEM 메시지로
/// 소켓 `message` 이벤트에 온다.
@Freezed(fromJson: false, toJson: true)
abstract class SlashCommandRequest with _$SlashCommandRequest {
  @JsonSerializable(explicitToJson: true, createFactory: false)
  const factory SlashCommandRequest({
    /// 지금 서버가 받는 커맨드는 `github.issue.create` 하나다.
    required String command,
    required GithubIssueCommandPayload payload,
  }) = _SlashCommandRequest;

  /// 프로젝트 [projectId] 에 연결된 저장소에 이슈를 만든다.
  factory SlashCommandRequest.githubIssue({
    required int projectId,
    required String title,
    String? body,
  }) => SlashCommandRequest(
    command: 'github.issue.create',
    payload: GithubIssueCommandPayload(
      projectId: projectId,
      title: title,
      body: body,
    ),
  );
}

/// `github.issue.create` 의 payload.
@Freezed(fromJson: false, toJson: true)
abstract class GithubIssueCommandPayload with _$GithubIssueCommandPayload {
  @JsonSerializable(includeIfNull: false, createFactory: false)
  const factory GithubIssueCommandPayload({
    required int projectId,
    required String title,
    String? body,
  }) = _GithubIssueCommandPayload;
}
