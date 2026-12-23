import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/chat/presentation/blocs/channel_files/channel_files_bloc.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../channel/chat_test_server.dart';
import 'channel_files_test_server.dart';
import 'channel_message_test_server.dart';

const _list = 'GET /chat/chat/channels/10/files';

ChannelFilesBloc _bloc(FakeFileShareGateway gateway, FakeChatSocket socket) =>
    ChannelFilesBloc(
      channelId: 10,
      fileRepository: chatFileRepositoryOf(gateway),
      profileRepository: ProfileRepository.withDio(messageDio(gateway, 'user')),
      socket: socket,
      now: () => DateTime(2026, 10, 23, 18),
    );

/// 첫 페이지까지 읽은 Bloc. 이후 요청만 보도록 기록은 비운다.
Future<ChannelFilesBloc> _loaded(
  FakeFileShareGateway gateway,
  FakeChatSocket socket,
) async {
  final bloc = _bloc(gateway, socket)..add(const ChannelFilesEvent.requested());
  await bloc.stream.firstWhere((s) => s is! AsyncLoading);
  gateway.calls.clear();
  return bloc;
}

ChannelFileList _data(ChannelFilesBloc bloc) =>
    (bloc.state as AsyncSuccess<ChannelFileList>).data;

List<String> _names(ChannelFilesBloc bloc) => [
  for (final file in _data(bloc).files) file.name,
];

void main() {
  // 내 id 는 앱 전체에 한 번 저장해 두고 쓴다. 테스트마다 서버에서 다시 읽게 비운다.
  tearDown(() => ProfileStore.instance.currentUserId = null);

  test('첫 페이지를 읽고, 내가 올린 파일만 지울 수 있다', () async {
    final gateway = FakeFileShareGateway(
      files: [
        fileJson('m2', '내 파일.pdf', uploaderId: 1, uploaderName: '나'),
        fileJson('m1', '남의 파일.png', mimeType: 'image/png', spoiler: true),
      ],
    );
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);

    final [mine, others] = _data(bloc).files;
    expect(mine.name, '내 파일.pdf');
    expect(mine.uploaderName, '나');
    expect(mine.deletable, isTrue);
    expect(others.deletable, isFalse);
    expect(others.spoiler, isTrue);
    expect(others.mimeType, 'image/png');
    expect(others.size, 2048);
    expect(others.messageId, 'm1');
    expect(others.attachmentIndex, 0);
    expect(_data(bloc).hasMore, isFalse);
  });

  test('목록을 못 읽으면 서버 사유로 실패하고, 다시 요청하면 읽는다', () async {
    final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')])
      ..rejections[_list] = (400, 'FILE_SHARE 채널에서만 파일 목록을 조회할 수 있습니다');
    final bloc = _bloc(gateway, FakeChatSocket())
      ..add(const ChannelFilesEvent.requested());
    addTearDown(bloc.close);
    await bloc.stream.firstWhere((s) => s is AsyncFailure);

    expect(
      (bloc.state as AsyncFailure).message,
      '(400) FILE_SHARE 채널에서만 파일 목록을 조회할 수 있습니다',
    );

    gateway.rejections.clear();
    bloc.add(const ChannelFilesEvent.requested());
    await bloc.stream.firstWhere((s) => s is AsyncSuccess);
    expect(_names(bloc), ['a.pdf']);
  });

  test('내 정보를 못 읽어도 목록은 보이고, 아무것도 지울 수 없게 보인다', () async {
    final gateway = FakeFileShareGateway(
      files: [fileJson('m1', 'a.pdf', uploaderId: 1)],
    )..failing = 'GET /user/users/me';
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);

    expect(_names(bloc), ['a.pdf']);
    expect(_data(bloc).files.single.deletable, isFalse);
  });

  test('이전 파일은 앞 페이지 커서로 이어 읽고, 끝이면 더 읽지 않는다', () async {
    final gateway = FakeFileShareGateway(
      files: [
        fileJson('m3', 'c.pdf'),
        fileJson('m2', 'b.pdf'),
        fileJson('m1', 'a.pdf'),
      ],
    )..pageSize = 2;
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);
    expect(_data(bloc).hasMore, isTrue);

    bloc.add(const ChannelFilesEvent.moreRequested());
    await bloc.stream.firstWhere((s) => !_data(bloc).loadingMore);

    expect(gateway.calls, ['$_list?before=m2%3A0']);
    expect(_names(bloc), ['c.pdf', 'b.pdf', 'a.pdf']);
    expect(_data(bloc).hasMore, isFalse);

    bloc.add(const ChannelFilesEvent.moreRequested());
    await pumpEventQueue();
    expect(gateway.calls, hasLength(1));
  });

  test('이전 파일을 못 읽으면 한 번 알리고, 목록과 커서는 그대로 둔다', () async {
    final gateway = FakeFileShareGateway(
      files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
    )..pageSize = 1;
    final bloc = await _loaded(gateway, FakeChatSocket());
    addTearDown(bloc.close);

    gateway.failing = _list;
    bloc.add(const ChannelFilesEvent.moreRequested());
    await bloc.stream.firstWhere((s) => _data(bloc).errorMessage != null);

    expect(_data(bloc).errorMessage, '(500) 서버 오류');
    expect(_names(bloc), ['b.pdf']);
    expect(_data(bloc).hasMore, isTrue);
    expect(_data(bloc).loadingMore, isFalse);
  });

  group('삭제', () {
    test('지우면 같은 메시지로 올린 파일도 목록에서 빠진다', () async {
      final gateway = FakeFileShareGateway(
        files: [
          fileJson('m2', 'b-1.pdf', attachmentIndex: 1, uploaderId: 1),
          fileJson('m2', 'b-0.pdf', uploaderId: 1),
          fileJson('m1', 'a.pdf'),
        ],
      );
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);

      bloc.add(const ChannelFilesEvent.deleted('m2:0'));
      await bloc.stream.firstWhere((s) => _data(bloc).deletingIds.isEmpty);

      expect(gateway.calls, ['DELETE /chat/chat/channels/10/files/m2%3A0']);
      expect(_names(bloc), ['a.pdf']);
      expect(_data(bloc).errorMessage, isNull);
    });

    test('지우는 동안 다시 눌러도 한 번만 요청한다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m1', 'a.pdf', uploaderId: 1)],
      );
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);
      final gate = Completer<void>();
      gateway.callGates['DELETE /chat/chat/channels/10/files/m1%3A0'] =
          gate.future;

      bloc
        ..add(const ChannelFilesEvent.deleted('m1:0'))
        ..add(const ChannelFilesEvent.deleted('m1:0'));
      await pumpEventQueue();
      expect(_data(bloc).deletingIds, {'m1:0'});

      gate.complete();
      await pumpEventQueue();
      expect(gateway.calls.where((c) => c.startsWith('DELETE')), hasLength(1));
      expect(_names(bloc), isEmpty);
    });

    test('서버가 거절하면 사유를 알리고 목록에 남긴다', () async {
      final gateway =
          FakeFileShareGateway(files: [fileJson('m1', 'a.pdf', uploaderId: 1)])
            ..rejections['DELETE /chat/chat/channels/10/files/m1%3A0'] = (
              409,
              '보관된 채널은 변경할 수 없습니다',
            );
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);

      bloc.add(const ChannelFilesEvent.deleted('m1:0'));
      await bloc.stream.firstWhere((s) => _data(bloc).errorMessage != null);

      expect(_data(bloc).errorMessage, '(409) 보관된 채널은 변경할 수 없습니다');
      expect(_names(bloc), ['a.pdf']);
      expect(_data(bloc).deletingIds, isEmpty);
    });

    test('이미 지워진 파일(404)이면 알리지 않고 목록에서 뺀다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m1', 'a.pdf', uploaderId: 1)],
      );
      final bloc = await _loaded(gateway, FakeChatSocket());
      addTearDown(bloc.close);
      gateway.files = [];

      final states = <ChannelFilesState>[];
      final sub = bloc.stream.listen(states.add);
      addTearDown(sub.cancel);
      bloc.add(const ChannelFilesEvent.deleted('m1:0'));
      await pumpEventQueue();

      expect(_names(bloc), isEmpty);
      expect(
        states.whereType<AsyncSuccess<ChannelFileList>>().map(
          (s) => s.data.errorMessage,
        ),
        everyElement(isNull),
      );
    });
  });

  group('소켓', () {
    test('이 채널에 첨부 메시지가 오면 첫 페이지를 다시 읽어 앞에 붙인다', () async {
      final gateway = FakeFileShareGateway(
        files: [
          fileJson('m2', 'b.pdf'),
          fileJson('m1', 'a.pdf'),
          fileJson('m0', 'z.pdf'),
        ],
      )..pageSize = 2;
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      gateway.files = [fileJson('m3', 'c.pdf'), ...gateway.files];
      socket.push('message', fileMessageJson('m3', 3, ['c.pdf']));
      await pumpEventQueue();

      expect(gateway.calls, [_list]);
      expect(_names(bloc), ['c.pdf', 'b.pdf', 'a.pdf']);
      // 커서는 이미 읽은 마지막 파일 다음 그대로다.
      bloc.add(const ChannelFilesEvent.moreRequested());
      await pumpEventQueue();
      expect(gateway.calls.last, '$_list?before=m1%3A0');
      expect(_names(bloc), ['c.pdf', 'b.pdf', 'a.pdf', 'z.pdf']);
    });

    test('한 페이지보다 많은 새 파일이 올라와도 더 보기로 빠짐없이 읽는다', () async {
      final gateway = FakeFileShareGateway(files: [fileJson('m0', '0.pdf')]);
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      gateway.files = [for (var i = 21; i >= 0; i--) fileJson('m$i', '$i.pdf')];
      socket.push('message', fileMessageJson('m21', 3, ['21.pdf']));
      await pumpEventQueue();
      expect(_data(bloc).hasMore, isTrue);
      bloc.add(const ChannelFilesEvent.moreRequested());
      await pumpEventQueue();

      expect(_names(bloc), [for (var i = 21; i >= 0; i--) '$i.pdf']);
      expect(_data(bloc).hasMore, isFalse);
    });

    test('목록에 없던 파일도 조회 중에 지워지면 늦은 응답으로 나타나지 않는다', () async {
      final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')]);
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      final gate = Completer<void>();
      gateway.callGates[_list] = gate.future;
      gateway.files = [fileJson('m2', 'b.pdf'), ...gateway.files];
      socket.push('message', fileMessageJson('m2', 3, ['b.pdf']));
      await pumpEventQueue();
      socket.push('message:deleted', {'messageId': 'm2'});
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();

      expect(_names(bloc), ['a.pdf']);
    });

    test('첨부 없는 메시지나 다른 채널 메시지는 무시한다', () async {
      final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')]);
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      socket
        ..push('message', messageJson('m5', 2, '안녕하세요'))
        ..push('message', fileMessageJson('m6', 2, ['x.pdf'], channelId: 11));
      await pumpEventQueue();

      expect(gateway.calls, isEmpty);
    });

    test('메시지가 지워지면 그 메시지의 파일을 뺀다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
      );
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      socket.push('message:deleted', {'messageId': 'm2'});
      await pumpEventQueue();

      expect(_names(bloc), ['a.pdf']);
      expect(gateway.calls, isEmpty);
    });

    test('지운 메시지의 파일은 늦게 온 목록 응답으로 되살아나지 않는다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
      );
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      // 새 파일로 다시 읽는 사이 m2 가 지워진다. 응답에는 아직 m2 가 있다.
      final gate = Completer<void>();
      gateway.callGates[_list] = gate.future;
      gateway.files = [fileJson('m3', 'c.pdf'), ...gateway.files];
      socket.push('message', fileMessageJson('m3', 3, ['c.pdf']));
      await pumpEventQueue();
      socket.push('message:deleted', {'messageId': 'm2'});
      await pumpEventQueue();
      gate.complete();
      await pumpEventQueue();

      expect(_names(bloc), ['c.pdf', 'a.pdf']);
    });

    test('복구 없이 다시 연결되면 첫 페이지부터 다시 읽는다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
      );
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      // 끊긴 사이 m2 가 지워지고 m3 이 올라왔다.
      gateway.files = [fileJson('m3', 'c.pdf'), fileJson('m1', 'a.pdf')];
      socket.reconnect();
      await pumpEventQueue();

      expect(gateway.calls, [_list]);
      expect(_names(bloc), ['c.pdf', 'a.pdf']);
    });

    test('첫 페이지를 읽는 사이 올라온 파일은 다 읽은 뒤 다시 읽어 붙인다', () async {
      final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')]);
      final socket = FakeChatSocket();
      final gate = Completer<void>();
      gateway.callGates[_list] = gate.future;
      final bloc = _bloc(gateway, socket)
        ..add(const ChannelFilesEvent.requested());
      addTearDown(bloc.close);
      await pumpEventQueue();

      // 첫 응답은 이미 만들어졌고, 그 뒤 m2 가 저장됐다.
      socket.push('message', fileMessageJson('m2', 3, ['b.pdf']));
      await pumpEventQueue();
      final second = Completer<void>();
      gateway.callGates[_list] = second.future;
      gate.complete();
      await pumpEventQueue();
      expect(_names(bloc), ['a.pdf']);

      gateway.files = [fileJson('m2', 'b.pdf'), ...gateway.files];
      second.complete();
      await pumpEventQueue();

      expect(gateway.calls.where((c) => c == _list), hasLength(2));
      expect(_names(bloc), ['b.pdf', 'a.pdf']);
    });

    test('새 파일이 연달아 와도 첫 페이지 요청은 겹치지 않고 한 번 더 읽는다', () async {
      final gateway = FakeFileShareGateway(files: [fileJson('m1', 'a.pdf')]);
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      final gate = Completer<void>();
      gateway.callGates[_list] = gate.future;
      for (final id in ['m2', 'm3', 'm4']) {
        socket.push('message', fileMessageJson(id, 3, ['$id.pdf']));
      }
      await pumpEventQueue();
      expect(gateway.calls, [_list]);

      gateway.files = [
        fileJson('m4', 'm4.pdf'),
        fileJson('m3', 'm3.pdf'),
        fileJson('m2', 'm2.pdf'),
        ...gateway.files,
      ];
      gateway.callGates.remove(_list);
      gate.complete();
      await pumpEventQueue();

      expect(gateway.calls, [_list, _list]);
      expect(_names(bloc), ['m4.pdf', 'm3.pdf', 'm2.pdf', 'a.pdf']);
    });

    test('이전 파일을 읽는 사이 다시 연결돼 목록을 새로 읽으면 늦은 응답은 버린다', () async {
      final gateway = FakeFileShareGateway(
        files: [fileJson('m2', 'b.pdf'), fileJson('m1', 'a.pdf')],
      )..pageSize = 1;
      final socket = FakeChatSocket();
      final bloc = await _loaded(gateway, socket);
      addTearDown(bloc.close);

      final gate = Completer<void>();
      gateway.cursorGates['before'] = gate.future;
      bloc.add(const ChannelFilesEvent.moreRequested());
      await pumpEventQueue();

      gateway.files = [fileJson('m3', 'c.pdf'), ...gateway.files];
      socket.reconnect();
      await pumpEventQueue();
      expect(_names(bloc), ['c.pdf']);

      gate.complete();
      await pumpEventQueue();

      expect(_names(bloc), ['c.pdf']);
      expect(_data(bloc).hasMore, isTrue);
      expect(_data(bloc).loadingMore, isFalse);
    });

    test('채널 방에 들어가고, 닫으면 나간다', () async {
      final socket = FakeChatSocket();
      final bloc = await _loaded(FakeFileShareGateway(), socket);

      expect(socket.channelCalls, ['join 10']);
      await bloc.close();
      expect(socket.channelCalls, ['join 10', 'leave 10']);
    });
  });
}
