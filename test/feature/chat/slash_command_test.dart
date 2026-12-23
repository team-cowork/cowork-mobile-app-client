import 'package:cowork_app/feature/chat/domain/slash_command.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('추천', () {
    test('/ 만 쓰면 모든 커맨드를 추천한다', () {
      expect(SlashCommand.suggestionsFor('/'), SlashCommand.values);
    });

    test('이름 앞부분이 맞는 커맨드만 추천한다', () {
      expect(SlashCommand.suggestionsFor('/is'), [SlashCommand.issue]);
      expect(SlashCommand.suggestionsFor('/IS'), [SlashCommand.issue]);
      expect(SlashCommand.suggestionsFor('/x'), isEmpty);
    });

    test('/ 로 시작하지 않거나 이름 뒤를 쓰기 시작하면 추천하지 않는다', () {
      expect(SlashCommand.suggestionsFor(''), isEmpty);
      expect(SlashCommand.suggestionsFor('issue'), isEmpty);
      expect(SlashCommand.suggestionsFor('/issue '), isEmpty);
      expect(SlashCommand.suggestionsFor('/issue\n'), isEmpty);
    });
  });

  group('/issue 읽기', () {
    test('첫 줄의 나머지는 제목, 둘째 줄부터는 본문이다', () {
      expect(issueCommandOf('/issue 로그인 버그\n재현 방법\n1. 로그인'), (
        title: '로그인 버그',
        body: '재현 방법\n1. 로그인',
      ));
    });

    test('본문이 없으면 null 이다', () {
      expect(issueCommandOf('/issue 로그인 버그'), (title: '로그인 버그', body: null));
      expect(issueCommandOf('/issue 로그인 버그\n  \n'), (
        title: '로그인 버그',
        body: null,
      ));
    });

    test('제목이 없으면 빈 제목으로 읽는다', () {
      expect(issueCommandOf('/issue'), (title: '', body: null));
      expect(issueCommandOf('/issue   '), (title: '', body: null));
      expect(issueCommandOf('/issue\n본문만'), (title: '', body: '본문만'));
    });

    test('대소문자를 가리지 않고, 줄바꿈이 \\r\\n 이어도 읽는다', () {
      expect(issueCommandOf('/Issue 버그'), (title: '버그', body: null));
      expect(issueCommandOf('/ISSUE 버그\r\n본문'), (title: '버그', body: '본문'));
    });

    test('이름 뒤에 빈칸이 없으면 커맨드가 아니다', () {
      expect(issueCommandOf('/issue제목'), isNull);
    });

    test('/issue 가 아니면 null 이다', () {
      expect(issueCommandOf('안녕'), isNull);
      expect(issueCommandOf('/issues 제목'), isNull);
      expect(issueCommandOf('/help'), isNull);
      expect(issueCommandOf('제목\n/issue 본문'), isNull);
    });
  });
}
