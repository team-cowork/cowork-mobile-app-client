/// 입력창에서 `/` 로 쓰는 커맨드.
///
/// 서버에 커맨드 목록 API 는 없고, 받는 커맨드(`github.issue.create`)가 정해져 있어
/// 앱이 목록을 들고 있다.
enum SlashCommand {
  /// `/issue 제목`. 둘째 줄부터는 이슈 본문이다.
  issue(
    name: 'issue',
    usage: '/issue 제목',
    description: 'GitHub 이슈를 만들어요. 둘째 줄부터는 본문이에요.',
  );

  const SlashCommand({
    required this.name,
    required this.usage,
    required this.description,
  });

  /// `/` 뒤에 쓰는 이름.
  final String name;

  /// 쓰는 법. 추천 목록에 보인다.
  final String usage;

  final String description;

  /// 입력창에 채울 글. 이름 뒤에 바로 이어 쓰도록 빈칸을 붙인다.
  String get prefill => '/$name ';

  /// 커맨드 이름을 쓰는 중인 [text] 에 맞는 커맨드. `/` 로 시작하고 빈칸이나 줄바꿈이
  /// 아직 없을 때만 고른다.
  static List<SlashCommand> suggestionsFor(String text) {
    if (!text.startsWith('/') || text.contains(RegExp(r'\s'))) return const [];
    final typed = text.substring(1).toLowerCase();
    return [
      for (final command in values)
        if (command.name.startsWith(typed)) command,
    ];
  }
}

/// `/issue` 로 읽은 이슈. [title] 은 비어 있을 수 있다.
typedef IssueCommandInput = ({String title, String? body});

final _issueCommand = RegExp(r'^/issue(?:\s+(.*))?$', caseSensitive: false);

/// [text] 가 `/issue` 커맨드면 제목과 본문을, 아니면 null 을 준다.
///
/// 첫 줄이 `/issue 제목` 이고 둘째 줄부터가 본문이다. 휴대폰 자동 대문자로 `/Issue` 가 되어도
/// 추천처럼 커맨드로 읽는다.
IssueCommandInput? issueCommandOf(String text) {
  final [firstLine, ...rest] = text.trim().split('\n');
  final match = _issueCommand.firstMatch(firstLine.trim());
  if (match == null) return null;
  final body = rest.join('\n').trim();
  return (title: match[1]?.trim() ?? '', body: body.isEmpty ? null : body);
}
