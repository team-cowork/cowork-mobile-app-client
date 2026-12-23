import 'package:cowork_app/feature/channel/data/model/requests/create_shared_account_request.dart';
import 'package:cowork_app/feature/channel/data/model/requests/update_shared_account_request.dart';
import 'package:cowork_app/feature/channel/data/repositories/shared_account_repository.dart';
import 'package:cowork_app/feature/channel/domain/shared_account.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shared_account_test_server.dart';

void main() {
  test('목록을 서버 순서대로 앱 계정으로 옮긴다', () async {
    final accounts = await sharedAccountRepositoryOf(
      FakeSharedAccountServer(),
    ).fetchAccounts(10);

    expect(accounts, [
      SharedAccount(
        id: 1,
        provider: SharedAccountProvider.github,
        name: 'GitHub',
        loginUrl: Uri.parse('https://github.com/login'),
        identifier: 'team@cowork.dev',
        maskedCredential: '••••',
      ),
      const SharedAccount(
        id: 2,
        provider: SharedAccountProvider.custom,
        name: '사내 Jenkins',
        providerLabel: '사내 Jenkins',
        maskedCredential: '••••',
      ),
    ]);
  });

  test('앱이 모르는 서비스는 서비스 없이, 서버가 준 이름으로 둔다', () async {
    final server = FakeSharedAccountServer(
      accounts: [accountJson(3, 'GITLAB', 'GitLab', masked: null)],
    );

    final account = (await sharedAccountRepositoryOf(
      server,
    ).fetchAccounts(10)).single;

    expect(account.provider, isNull);
    expect(account.name, 'GitLab');
    expect(account.hasCredential, isFalse);
  });

  test('상세는 끝자리가 보이는 가린 비밀번호를 준다', () async {
    final account = await sharedAccountRepositoryOf(
      FakeSharedAccountServer(),
    ).fetchAccount(10, 1);

    expect(account.maskedCredential, '••••w0rd!');
  });

  test('등록은 서버 provider 값으로 보내고 빈 칸은 싣지 않는다', () async {
    final server = FakeSharedAccountServer();

    final account = await sharedAccountRepositoryOf(server).createAccount(
      10,
      CreateSharedAccountRequest.of(
        provider: SharedAccountProvider.openai,
        credential: 'sk-1',
      ),
    );

    expect(server.bodies['POST /channel/channels/10/accounts'], {
      'provider': 'OPENAI',
      'credential': 'sk-1',
    });
    expect(account.id, 100);
    expect(account.provider, SharedAccountProvider.openai);
  });

  test('수정은 보낸 필드만 싣는다', () async {
    final server = FakeSharedAccountServer();

    final account = await sharedAccountRepositoryOf(server).updateAccount(
      10,
      1,
      const UpdateSharedAccountRequest(accountIdentifier: 'new@cowork.dev'),
    );

    expect(server.bodies['PATCH /channel/channels/10/accounts/1'], {
      'accountIdentifier': 'new@cowork.dev',
    });
    expect(account.identifier, 'new@cowork.dev');
  });

  test('삭제는 204 를 받아 끝난다', () async {
    final server = FakeSharedAccountServer();

    await sharedAccountRepositoryOf(server).deleteAccount(10, 1);

    expect(server.calls, ['DELETE /channel/channels/10/accounts/1']);
    expect(server.accounts.map((a) => a['id']), [2]);
  });

  test('비밀번호 원문은 복사 API 로 받는다', () async {
    final server = FakeSharedAccountServer();

    final credential = await sharedAccountRepositoryOf(
      server,
    ).fetchCredential(10, 1);

    expect(credential, 'P@ssw0rd!');
    expect(server.calls, [
      'POST /channel/channels/10/accounts/1/credential/copy',
    ]);
  });

  test('비밀번호가 없으면 서버의 404 를 그대로 던진다', () async {
    expect(
      sharedAccountRepositoryOf(
        FakeSharedAccountServer(),
      ).fetchCredential(10, 2),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          404,
        ),
      ),
    );
  });

  test('복사 응답에 원문이 비어 있으면 MissingCredentialException', () async {
    final server = FakeSharedAccountServer()..credentials[1] = '';

    expect(
      sharedAccountRepositoryOf(server).fetchCredential(10, 1),
      throwsA(isA<MissingCredentialException>()),
    );
  });
}
