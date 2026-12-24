import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/domain/shared_account.dart';
import 'package:cowork_app/feature/channel/presentation/blocs/shared_account_detail/shared_account_detail_bloc.dart';
import 'package:cowork_app/feature/channel/presentation/blocs/shared_accounts/shared_accounts_bloc.dart';
import 'package:cowork_app/feature/channel/presentation/widgets/shared_account_form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shared_account_test_server.dart';

SharedAccountsData _list(SharedAccountsBloc bloc) =>
    (bloc.state as AsyncSuccess<SharedAccountsData>).data;

SharedAccountDetail _detail(SharedAccountDetailBloc bloc) =>
    (bloc.state as AsyncSuccess<SharedAccountDetail>).data;

Future<SharedAccountsBloc> _loaded(FakeSharedAccountServer server) async {
  final bloc = SharedAccountsBloc(
    channelId: 10,
    repository: sharedAccountRepositoryOf(server),
  )..add(const SharedAccountsEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading<SharedAccountsData>);
  return bloc;
}

const _github = SharedAccount(
  id: 1,
  provider: SharedAccountProvider.github,
  name: 'GitHub',
  identifier: 'team@cowork.dev',
  maskedCredential: '••••',
);

const _jenkins = SharedAccount(
  id: 2,
  provider: SharedAccountProvider.custom,
  name: '사내 Jenkins',
  providerLabel: '사내 Jenkins',
  maskedCredential: '••••',
);

void main() {
  group('공유 계정 목록 Bloc', () {
    test('채널의 계정을 읽는다', () async {
      final bloc = await _loaded(FakeSharedAccountServer());
      addTearDown(bloc.close);

      expect(_list(bloc).accounts.map((a) => a.name), ['GitHub', '사내 Jenkins']);
    });

    test('읽지 못하면 서버 사유와 함께 실패한다', () async {
      final server = FakeSharedAccountServer()
        ..failing = 'GET /channel/channels/10/accounts'
        ..failStatus = 400
        ..failMessage = 'ACCOUNT_SHARE 채널에서만 계정 공유 기능을 사용할 수 있습니다.';
      final bloc = await _loaded(server);
      addTearDown(bloc.close);

      expect(
        bloc.state,
        const AsyncFailure<SharedAccountsData>(
          '(400) ACCOUNT_SHARE 채널에서만 계정 공유 기능을 사용할 수 있습니다.',
        ),
      );
    });

    test('새로고침은 로딩 없이 목록을 바꾸고 끝나면 알린다', () async {
      final server = FakeSharedAccountServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.accounts.removeAt(0);
      final states = <SharedAccountsState>[];
      final sub = bloc.stream.listen(states.add);
      addTearDown(sub.cancel);

      final done = Completer<void>();
      bloc.add(SharedAccountsEvent.refreshed(done: done));
      await done.future;

      expect(states.whereType<AsyncLoading<SharedAccountsData>>(), isEmpty);
      expect(_list(bloc).accounts.map((a) => a.id), [2]);
    });

    test('새로고침이 실패하면 목록을 두고 사유를 싣는다', () async {
      final server = FakeSharedAccountServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.failing = 'GET /channel/channels/10/accounts';

      final done = Completer<void>();
      bloc.add(SharedAccountsEvent.refreshed(done: done));
      await done.future;

      expect(_list(bloc).accounts, hasLength(2));
      expect(_list(bloc).errorMessage, '(500) 서버 오류');
    });

    test('같은 사유로 또 실패해도 다시 알린다', () async {
      final server = FakeSharedAccountServer();
      final bloc = await _loaded(server);
      addTearDown(bloc.close);
      server.failing = 'GET /channel/channels/10/accounts';
      final errors = <String?>[];
      final sub = bloc.stream.listen(
        (s) => errors.add(
          (s as AsyncSuccess<SharedAccountsData>).data.errorMessage,
        ),
      );
      addTearDown(sub.cancel);

      for (var i = 0; i < 2; i++) {
        final done = Completer<void>();
        bloc.add(SharedAccountsEvent.refreshed(done: done));
        await done.future;
      }

      expect(errors, ['(500) 서버 오류', null, '(500) 서버 오류']);
    });

    test('처음 읽기 전의 새로고침은 아무것도 하지 않고 끝난다', () async {
      final server = FakeSharedAccountServer();
      final bloc = SharedAccountsBloc(
        channelId: 10,
        repository: sharedAccountRepositoryOf(server),
      );
      addTearDown(bloc.close);

      final done = Completer<void>();
      bloc.add(SharedAccountsEvent.refreshed(done: done));
      await done.future;

      expect(server.calls, isEmpty);
    });
  });

  group('공유 계정 상세 Bloc', () {
    late FakeSharedAccountServer server;
    late List<String> copied;

    SharedAccountDetailBloc detailOf(SharedAccount account) {
      final bloc = SharedAccountDetailBloc(
        channelId: 10,
        account: account,
        repository: sharedAccountRepositoryOf(server),
        copyText: (text) async => copied.add(text),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    Future<SharedAccountDetail> settle(
      SharedAccountDetailBloc bloc,
      SharedAccountDetailEvent event,
    ) async {
      bloc.add(event);
      await bloc.stream.firstWhere(
        (s) => !(s as AsyncSuccess<SharedAccountDetail>).data.busy,
      );
      return _detail(bloc);
    }

    setUp(() {
      server = FakeSharedAccountServer();
      copied = [];
    });

    test('목록의 계정을 바로 보이고, 상세를 읽어 가린 비밀번호를 채운다', () async {
      final bloc = detailOf(_github);
      expect(_detail(bloc).account.maskedCredential, '••••');

      final data = await settle(
        bloc,
        const SharedAccountDetailEvent.requested(),
      );

      expect(data.account.maskedCredential, '••••w0rd!');
    });

    test('상세를 못 읽으면 목록 값을 두고 사유를 보인다', () async {
      server.failing = 'GET /channel/channels/10/accounts/1';
      final data = await settle(
        detailOf(_github),
        const SharedAccountDetailEvent.requested(),
      );

      expect(data.account, _github);
      expect(data.errorMessage, '(500) 서버 오류');
    });

    test('아이디는 서버를 부르지 않고 복사한다', () async {
      final bloc = detailOf(_github);
      bloc.add(const SharedAccountDetailEvent.identifierCopied());
      await bloc.stream.first;

      expect(copied, ['team@cowork.dev']);
      expect(_detail(bloc).notice, '아이디를 복사했어요.');
      expect(server.calls, isEmpty);
    });

    test('비밀번호는 복사 API 로 원문을 받아 복사하고 화면엔 보이지 않는다', () async {
      final data = await settle(
        detailOf(_github),
        const SharedAccountDetailEvent.credentialCopied(),
      );

      expect(copied, ['P@ssw0rd!']);
      expect(data.revealedCredential, isNull);
      expect(data.notice, '비밀번호를 복사했어요.');
      expect(server.calls, [
        'POST /channel/channels/10/accounts/1/credential/copy',
      ]);
    });

    test('복사에 실패하면 클립보드를 건드리지 않고 사유를 보인다', () async {
      final data = await settle(
        detailOf(_jenkins),
        const SharedAccountDetailEvent.credentialCopied(),
      );

      expect(copied, isEmpty);
      expect(data.errorMessage, '(404) 저장된 credential이 없습니다.');
    });

    test('보기를 누르면 원문을 보이고, 가리면 버린다', () async {
      final bloc = detailOf(_github);
      final revealed = await settle(
        bloc,
        const SharedAccountDetailEvent.credentialRevealed(),
      );
      expect(revealed.revealedCredential, 'P@ssw0rd!');
      expect(copied, isEmpty);

      bloc.add(const SharedAccountDetailEvent.credentialHidden());
      await bloc.stream.first;
      expect(_detail(bloc).revealedCredential, isNull);
    });

    test('받는 중에 또 누르면 한 번만 부른다', () async {
      final bloc = detailOf(_github)
        ..add(const SharedAccountDetailEvent.credentialCopied())
        ..add(const SharedAccountDetailEvent.credentialRevealed());
      await bloc.stream.firstWhere(
        (s) => (s as AsyncSuccess<SharedAccountDetail>).data.notice != null,
      );
      await pumpEventQueue();

      expect(server.calls, hasLength(1));
      expect(_detail(bloc).revealedCredential, isNull);
    });

    test('고친 계정을 반영하고 보던 원문은 버린다', () async {
      final bloc = detailOf(_github);
      await settle(bloc, const SharedAccountDetailEvent.credentialRevealed());
      const edited = SharedAccount(
        id: 1,
        provider: SharedAccountProvider.github,
        name: 'GitHub',
        identifier: 'new@cowork.dev',
      );

      bloc.add(const SharedAccountDetailEvent.edited(edited));
      await bloc.stream.first;

      expect(_detail(bloc).account, edited);
      expect(_detail(bloc).revealedCredential, isNull);
    });

    for (final status in [403, 404]) {
      test('원문을 보는 중 $status 로 거절되면 원문을 버린다', () async {
        final bloc = detailOf(_github);
        await settle(bloc, const SharedAccountDetailEvent.credentialRevealed());
        server
          ..failing = 'POST /channel/channels/10/accounts/1/credential/copy'
          ..failStatus = status;

        final denied = await settle(
          bloc,
          const SharedAccountDetailEvent.credentialCopied(),
        );

        expect(denied.errorMessage, isNotNull);
        expect(denied.revealedCredential, isNull);
      });
    }

    test('원문을 보는 중 일시적으로 실패하면 원문은 둔다', () async {
      final bloc = detailOf(_github);
      await settle(bloc, const SharedAccountDetailEvent.credentialRevealed());
      server.failing = 'POST /channel/channels/10/accounts/1/credential/copy';

      final failed = await settle(
        bloc,
        const SharedAccountDetailEvent.credentialCopied(),
      );

      expect(failed.errorMessage, isNotNull);
      expect(failed.revealedCredential, 'P@ssw0rd!');
    });

    test('고치기 전에 보낸 조회가 늦게 와도 고친 값을 덮지 않는다', () async {
      final gate = Completer<void>();
      server.gates['GET /channel/channels/10/accounts/1'] = gate.future;
      final bloc = detailOf(_github)
        ..add(const SharedAccountDetailEvent.requested());
      await pumpEventQueue();
      const edited = SharedAccount(
        id: 1,
        provider: SharedAccountProvider.github,
        name: 'GitHub',
        identifier: 'new@cowork.dev',
      );
      bloc.add(const SharedAccountDetailEvent.edited(edited));
      await pumpEventQueue();

      gate.complete();
      await pumpEventQueue();

      expect(_detail(bloc).account, edited);
    });

    test('삭제하면 지웠다고 표시한다', () async {
      final data = await settle(
        detailOf(_github),
        const SharedAccountDetailEvent.deleteRequested(),
      );

      expect(data.deleted, isTrue);
      expect(server.accounts.map((a) => a['id']), [2]);
    });

    test('삭제 권한이 없으면 서버 사유를 보이고 지우지 않는다', () async {
      server
        ..failing = 'DELETE /channel/channels/10/accounts/1'
        ..failStatus = 403
        ..failMessage = '요청을 수행할 권한이 없습니다.';
      final data = await settle(
        detailOf(_github),
        const SharedAccountDetailEvent.deleteRequested(),
      );

      expect(data.deleted, isFalse);
      expect(data.errorMessage, '(403) 요청을 수행할 권한이 없습니다.');
    });
  });

  group('등록·수정 요청', () {
    test('등록은 앞뒤 공백을 떼고, 직접 입력 서비스만 이름을 싣는다', () {
      final github = SharedAccountFormSheet.createRequestOf((
        provider: SharedAccountProvider.github,
        label: '무시됨',
        identifier: '  team@cowork.dev ',
        credential: ' pw ',
      ));
      expect(github.toJson(), {
        'provider': 'GITHUB',
        'accountIdentifier': 'team@cowork.dev',
        'credential': ' pw ',
      });

      final custom = SharedAccountFormSheet.createRequestOf((
        provider: SharedAccountProvider.custom,
        label: ' 사내 Jenkins ',
        identifier: '',
        credential: '',
      ));
      expect(custom.toJson(), {
        'provider': 'CUSTOM',
        'providerLabel': '사내 Jenkins',
      });
    });

    test('수정은 바뀐 값만 싣고, 비밀번호는 적었을 때만 바꾼다', () {
      final same = SharedAccountFormSheet.updateRequestOf(_jenkins, (
        provider: SharedAccountProvider.custom,
        label: '사내 Jenkins',
        identifier: '',
        credential: '',
      ));
      expect(same.toJson(), isEmpty);

      final changed = SharedAccountFormSheet.updateRequestOf(_jenkins, (
        provider: SharedAccountProvider.custom,
        label: 'Jenkins',
        identifier: 'ci',
        credential: 'new',
      ));
      expect(changed.toJson(), {
        'accountIdentifier': 'ci',
        'credential': 'new',
        'providerLabel': 'Jenkins',
      });
    });

    test('아이디를 비우면 기존 아이디를 그대로 둔다', () {
      final request = SharedAccountFormSheet.updateRequestOf(_github, (
        provider: SharedAccountProvider.github,
        label: '',
        identifier: '  ',
        credential: '',
      ));
      expect(request.toJson(), isEmpty);
    });

    test('직접 입력이 아닌 서비스는 이름을 바꾸지 않는다', () {
      final request = SharedAccountFormSheet.updateRequestOf(_github, (
        provider: SharedAccountProvider.github,
        label: 'Other',
        identifier: 'team@cowork.dev',
        credential: '',
      ));
      expect(request.toJson(), isEmpty);
    });
  });
}
