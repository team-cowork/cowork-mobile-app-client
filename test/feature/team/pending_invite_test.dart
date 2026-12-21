import 'package:cowork_app/feature/team/data/pending_invite.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('받은 코드는 앞뒤 공백을 자르고, 꺼내면 비운다', () async {
    final invite = PendingInvite();
    var notified = 0;
    invite.received.listen((_) => notified++);

    invite.receive('  aB3xK9mZ ');
    await Future<void>.delayed(Duration.zero);

    expect(invite.code, 'aB3xK9mZ');
    expect(notified, 1);
    expect(invite.take(), 'aB3xK9mZ');
    expect(invite.code, isNull);
    expect(invite.take(), isNull);
  });

  test('빈 코드는 받지 않는다', () async {
    final invite = PendingInvite()..receive('aB3xK9mZ');
    var notified = 0;
    invite.received.listen((_) => notified++);

    invite.receive('   ');
    await Future<void>.delayed(Duration.zero);

    expect(invite.code, 'aB3xK9mZ');
    expect(notified, 0);
  });

  test('쓰기 전에 새 링크가 오면 새 코드로 바뀐다', () {
    final invite = PendingInvite()
      ..receive('old')
      ..receive('new');

    expect(invite.take(), 'new');
  });
}
