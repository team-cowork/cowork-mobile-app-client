import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/chat/presentation/blocs/dm_block/dm_block_bloc.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'channel_message_test_server.dart';

/// 나(1)와 도윤(2)의 DM 채널 10.
FakeMessageGateway _gateway() =>
    FakeMessageGateway()..memberIds.removeWhere((id) => id == 3);

DmBlockBloc _bloc(FakeMessageGateway gateway) => DmBlockBloc(
  channelId: 10,
  dmRepository: DmRepository.withDio(
    chat: messageDio(gateway, 'chat'),
    channel: messageDio(gateway, 'channel'),
  ),
  channelRepository: ChannelRepository.withDio(messageDio(gateway, 'channel')),
  profileRepository: ProfileRepository.withDio(messageDio(gateway, 'user')),
);

/// 불러오기까지 마친 Bloc. 이후 요청만 보도록 불러오기 기록은 비운다.
Future<DmBlockBloc> _loaded(FakeMessageGateway gateway) async {
  final bloc = _bloc(gateway)..add(const DmBlockEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading<DmBlockData>);
  gateway.calls.clear();
  return bloc;
}

DmBlockData _data(DmBlockBloc bloc) =>
    (bloc.state as AsyncSuccess<DmBlockData>).data;

void main() {
  setUp(() => ProfileStore.instance.currentUserId = 1);
  tearDown(() => ProfileStore.instance.currentUserId = null);

  test('채널 멤버에서 나를 뺀 사람을 상대로 보고 차단 여부를 읽는다', () async {
    final gateway = _gateway()..blockedIds.add(2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(_data(bloc), const DmBlockData(peerId: 2, isBlocked: true));
  });

  test('차단 목록에 없으면 차단하지 않은 상태다', () async {
    final gateway = _gateway()..blockedIds.add(4);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(_data(bloc), const DmBlockData(peerId: 2, isBlocked: false));
  });

  test('상대를 찾지 못하면 상대 없이 성공한다', () async {
    final gateway = _gateway()..memberIds.removeWhere((id) => id == 2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(_data(bloc), const DmBlockData(peerId: null, isBlocked: false));
  });

  test('차단 목록을 못 읽으면 실패 상태에 서버 사유를 담는다', () async {
    final gateway = _gateway()..failing = 'GET /chat/chat/block';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    expect(bloc.state, const DmBlockState.failure('(500) 서버 오류'));
  });

  test('차단하면 서버가 받아들인 뒤 차단 상태가 된다', () async {
    final gateway = _gateway();
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    final states = <DmBlockState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(const DmBlockEvent.changed(blocked: true));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<DmBlockData> && s.data.isBlocked,
    );

    expect(gateway.calls, ['POST /chat/chat/block/2']);
    expect(states.map((s) => (s as AsyncSuccess<DmBlockData>).data), [
      const DmBlockData(peerId: 2, isBlocked: false, saving: true),
      const DmBlockData(peerId: 2, isBlocked: true),
    ]);
  });

  test('차단을 풀면 DELETE 를 보내고 차단하지 않은 상태가 된다', () async {
    final gateway = _gateway()..blockedIds.add(2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const DmBlockEvent.changed(blocked: false));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<DmBlockData> && !s.data.saving,
    );

    expect(gateway.calls, ['DELETE /chat/chat/block/2']);
    expect(_data(bloc).isBlocked, isFalse);
    expect(gateway.blockedIds, isEmpty);
  });

  test('차단이 거절되면 상태를 그대로 두고 서버 사유를 알린다', () async {
    final gateway = _gateway()
      ..rejections['POST /chat/chat/block/2'] = (
        409,
        '차단할 수 있는 사용자는 최대 1000명입니다.',
      );
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const DmBlockEvent.changed(blocked: true));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<DmBlockData> && s.data.errorMessage != null,
    );

    expect(
      _data(bloc),
      const DmBlockData(
        peerId: 2,
        isBlocked: false,
        errorMessage: '(409) 차단할 수 있는 사용자는 최대 1000명입니다.',
      ),
    );
  });

  test('이미 그 상태면 요청을 보내지 않는다', () async {
    final gateway = _gateway()..blockedIds.add(2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const DmBlockEvent.changed(blocked: true));
    await pumpEventQueue();

    expect(gateway.calls, isEmpty);
  });

  test('상대가 없으면 차단 요청을 보내지 않는다', () async {
    final gateway = _gateway()..memberIds.removeWhere((id) => id == 2);
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const DmBlockEvent.changed(blocked: true));
    await pumpEventQueue();

    expect(gateway.calls, isEmpty);
  });

  test('해제가 실패하면 차단 상태를 그대로 두고 사유를 알린다', () async {
    final gateway = _gateway()
      ..blockedIds.add(2)
      ..failing = 'DELETE /chat/chat/block/2';
    final bloc = await _loaded(gateway);
    addTearDown(bloc.close);

    bloc.add(const DmBlockEvent.changed(blocked: false));
    await bloc.stream.firstWhere(
      (s) => s is AsyncSuccess<DmBlockData> && s.data.errorMessage != null,
    );

    expect(
      _data(bloc),
      const DmBlockData(
        peerId: 2,
        isBlocked: true,
        errorMessage: '(500) 서버 오류',
      ),
    );
  });
}
