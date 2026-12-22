import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/chat/presentation/blocs/blocked_users/blocked_users_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dm_test_server.dart';

BlockedUsersBloc _bloc(FakeDmGateway gateway) => BlockedUsersBloc(
  dmRepository: dmRepositoryOf(gateway),
  profileRepository: dmProfileRepositoryOf(gateway),
);

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<BlockedUsersBloc> _loaded(FakeDmGateway gateway) async {
  final bloc = _bloc(gateway)..add(const BlockedUsersEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading<BlockedUsersData>);
  gateway.calls.clear();
  return bloc;
}

BlockedUsersData _data(BlockedUsersBloc bloc) =>
    (bloc.state as AsyncSuccess<BlockedUsersData>).data;

List<String> _names(BlockedUsersBloc bloc) => [
  for (final user in _data(bloc).users) user.name,
];

void main() {
  test('차단한 사용자를 이름과 함께 이름순으로 불러온다', () async {
    final gateway = FakeDmGateway()..blockedIds.addAll([4, 2, 3]);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(_names(bloc), ['도윤', '민재', '서연']);
  });

  test('차단한 사용자가 없으면 이름을 묻지 않고 빈 목록이다', () async {
    final gateway = FakeDmGateway();
    final bloc = _bloc(gateway)..add(const BlockedUsersEvent.requested());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s is AsyncSuccess<BlockedUsersData>);

    expect(_data(bloc).users, isEmpty);
    expect(gateway.calls, ['GET /chat/chat/block']);
  });

  test('이름을 못 읽어도 목록은 보여 준다', () async {
    final gateway = FakeDmGateway()
      ..blockedIds.add(2)
      ..failing = 'GET /user/users/batch';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(_names(bloc), ['알 수 없음']);
    expect(_data(bloc).users.single.id, 2);
  });

  test('이름이 같으면 id 순으로 둔다', () async {
    final gateway = FakeDmGateway()
      ..blockedIds.addAll([4, 2, 3])
      ..failing = 'GET /user/users/batch';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect([for (final user in _data(bloc).users) user.id], [2, 3, 4]);
  });

  test('차단 목록을 못 읽으면 실패 상태가 된다', () async {
    final gateway = FakeDmGateway()..failing = 'GET /chat/chat/block';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(bloc.state, const BlockedUsersState.failure('(500) 서버 오류'));
  });

  test('차단을 풀면 서버가 받아들인 뒤 목록에서 뺀다', () async {
    final gateway = FakeDmGateway()..blockedIds.addAll([2, 3]);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const BlockedUsersEvent.unblocked(2));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<BlockedUsersData> && s.data.users.length == 1,
    );

    expect(gateway.calls, ['DELETE /chat/chat/block/2']);
    expect(_names(bloc), ['도윤']);
    expect(_data(bloc).unblocking, isEmpty);
  });

  test('해제가 실패하면 목록에 두고 사유를 알린다', () async {
    final gateway = FakeDmGateway()
      ..blockedIds.add(2)
      ..failing = 'DELETE /chat/chat/block/2';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const BlockedUsersEvent.unblocked(2));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<BlockedUsersData> && s.data.errorMessage != null,
    );

    expect(_names(bloc), ['서연']);
    expect(_data(bloc).errorMessage, '(500) 서버 오류');
    expect(_data(bloc).unblocking, isEmpty);
  });

  test('해제 중인 사람을 다시 눌러도 요청은 한 번이다', () async {
    final gateway = FakeDmGateway()..blockedIds.add(2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc
      ..add(const BlockedUsersEvent.unblocked(2))
      ..add(const BlockedUsersEvent.unblocked(2));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<BlockedUsersData> && s.data.users.isEmpty,
    );
    await pumpEventQueue();

    expect(gateway.calls, ['DELETE /chat/chat/block/2']);
  });
}
