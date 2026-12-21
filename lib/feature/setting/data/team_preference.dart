import 'package:equatable/equatable.dart';

/// `GET/PUT /preferences/team/{id}` 의 팀 세부 설정.
///
/// 서버는 PUT 에서 보낸 항목만 바꾸고 생략한 항목은 유지한다. 그래서 화면이 다루지
/// 않는 필드(`default_notification_level`, 에이전트 정책 등)는 들고 있지 않는다.
class TeamPreference extends Equatable {
  const TeamPreference({
    this.tagSpamBlock = false,
    this.nicknameFormatEnforced = false,
    this.nicknameFormatExample,
  });

  factory TeamPreference.fromJson(Map<String, dynamic> json) {
    final example = json['nickname_format_example'];
    return TeamPreference(
      tagSpamBlock: json['tag_spam_block'] == true,
      nicknameFormatEnforced: json['nickname_format_enforced'] == true,
      nicknameFormatExample: example is String && example.trim().isNotEmpty
          ? example
          : null,
    );
  }

  /// 태그 스팸 차단. 켜면 서버가 OWNER·ADMIN 이 아닌 멤버의 과도한 멘션을 거절한다.
  final bool tagSpamBlock;

  /// 닉네임 형식 안내. 서버는 형식을 판정하지 않고, 가입할 때 안내만 한다.
  final bool nicknameFormatEnforced;

  /// 닉네임 형식 안내에 보여 줄 예시. 정한 적 없으면 null.
  final String? nicknameFormatExample;

  /// [clearExample] 이 true 면 [nicknameFormatExample] 을 무시하고 예시를 비운다.
  TeamPreference copyWith({
    bool? tagSpamBlock,
    bool? nicknameFormatEnforced,
    String? nicknameFormatExample,
    bool clearExample = false,
  }) => TeamPreference(
    tagSpamBlock: tagSpamBlock ?? this.tagSpamBlock,
    nicknameFormatEnforced:
        nicknameFormatEnforced ?? this.nicknameFormatEnforced,
    nicknameFormatExample: clearExample
        ? null
        : nicknameFormatExample ?? this.nicknameFormatExample,
  );

  @override
  List<Object?> get props => [
    tagSpamBlock,
    nicknameFormatEnforced,
    nicknameFormatExample,
  ];
}
