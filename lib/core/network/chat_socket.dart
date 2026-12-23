import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../feature/auth/data/auth_repository.dart';
import '../../feature/auth/data/dgsm_oauth_config.dart';
import '../utils/logger.dart';

/// 서버가 소켓으로 보낸 이벤트 하나. [data] 는 이벤트 payload(JSON 객체)다.
typedef SocketEvent = ({String name, Map<String, dynamic> data});

/// 소켓을 만든다. 실제로는 [io.io] 이고, 테스트가 가짜 소켓을 넣을 때만 바꾼다.
typedef SocketFactory =
    io.Socket Function(String uri, Map<String, dynamic> options);

/// cowork-chat socket.io 연결 (`/ws/chat`, namespace `/chat`).
///
/// 채팅 메시지 수신도 같은 연결을 쓰게 되므로 앱에 하나만 두고 화면들이 나눠 쓴다.
/// 구독한 방이 하나라도 있으면 연결하고, 다 나가면 끊는다.
///
/// 인증은 handshake 의 `Authorization` 헤더(게이트웨이가 검증)와 socket.io
/// `auth.token`(게이트웨이를 거치지 않을 때 채팅 서버가 직접 검증)에 같은 access
/// token 을 싣는다. 서버는 handshake 에서 인증하므로 `connect` 는 인증에 성공했다는
/// 뜻이고, 실패하면 `connect` 없이 `connect_error` 만 온다. 토큰이 만료돼 `인증 실패`
/// 로 거절되면 한 번 갱신해 다시 붙는다.
///
/// 끊긴 동안(백그라운드 등) 놓친 이벤트는 다시 받지 않는다. 서버의 끊김 복구는
/// 2분까지만 되므로, 복구 없이 다시 붙으면 [reconnected] 로 알린다.
class ChatSocket {
  ChatSocket(
    this._auth, {
    String? origin,
    @visibleForTesting SocketFactory? createSocket,
  }) : _origin = origin ?? socketOriginOf(DgsmOAuthConfig.apiBaseUrl),
       _createSocket = createSocket ?? io.io;

  final AuthRepository _auth;

  final SocketFactory _createSocket;

  /// 게이트웨이 origin. (예: `https://cowork.example.com`)
  final String _origin;

  /// 화면에 넘길 서버 이벤트. 여기 없는 이벤트는 서버가 보내도 받지 않으므로, 새로
  /// 받을 이벤트는 반드시 여기에 더한다. 테스트의 가짜 소켓도 이 목록만 흘린다.
  @visibleForTesting
  static const listenedEvents = [
    'channel:created',
    'channel:updated',
    'channel:deleted',
    'channel:access:revoked',
    'channel:unread:updated',
    'team:access:revoked',
    'project:created',
    'project:updated',
    'project:deleted',
    'message',
    'message:edited',
    'message:deleted',
    'message:embeds:updated',
    'message:reaction:added',
    'message:reaction:removed',
    'message:pinned',
    'message:unpinned',
    'thread:created',
    'thread:updated',
    'thread:rejected',
    'typing',
  ];

  final _events = StreamController<SocketEvent>.broadcast();

  final _reconnected = StreamController<void>.broadcast();

  /// 구독 중인 팀 방. 다시 연결될 때마다 다시 들어간다.
  final _teams = <int>{};

  /// 구독 중인 채널 방과 그 방을 쓰는 화면 수. 팀 방과 같이 다시 연결될 때마다 다시
  /// 들어간다. 같은 채널 화면이 두 번 열려도 하나를 닫았다고 방에서 나가지 않게 센다.
  final _channels = <int, int>{};

  io.Socket? _socket;

  /// 인증 실패로 갱신을 이미 한 번 시도했는지. 연결에 성공하면 다시 false.
  bool _reauthTried = false;

  /// 방을 구독한 뒤 한 번이라도 연결됐는지. 다 나가 연결을 끊으면 다시 false.
  bool _everConnected = false;

  Stream<SocketEvent> get events => _events.stream;

  /// 끊김 복구 없이 다시 연결됐다. 끊긴 동안 놓친 이벤트가 있을 수 있으니, 받는 쪽이
  /// 필요하면 서버에서 다시 읽는다.
  Stream<void> get reconnected => _reconnected.stream;

  /// [teamId] 팀 방의 이벤트를 받는다. 연결돼 있지 않으면 연결부터 한다.
  void joinTeam(int teamId) {
    if (!_teams.add(teamId)) return;
    _join('join:team', {'teamId': teamId});
  }

  /// [teamId] 팀 방에서 나간다. 남은 방이 없으면 연결을 끊는다.
  void leaveTeam(int teamId) {
    if (!_teams.remove(teamId)) return;
    _leave('leave:team', {'teamId': teamId});
  }

  /// [channelId] 채널 방의 메시지 이벤트를 받는다. 연결돼 있지 않으면 연결부터 한다.
  ///
  /// 부른 만큼 [leaveChannel] 을 불러야 방에서 나간다.
  void joinChannel(int channelId) {
    final count = _channels[channelId] ?? 0;
    _channels[channelId] = count + 1;
    if (count == 0) _join('join', {'channelId': channelId});
  }

  /// [channelId] 채널 방을 쓰던 화면 하나가 떠났다. 마지막이면 방에서 나가고, 남은 방이
  /// 없으면 연결을 끊는다.
  void leaveChannel(int channelId) {
    final count = _channels[channelId];
    if (count == null) return;
    if (count > 1) {
      _channels[channelId] = count - 1;
      return;
    }
    _channels.remove(channelId);
    _leave('leave', {'channelId': channelId});
  }

  /// [channelId] 채널의 다른 사람에게 내가 입력 중이라고 알린다.
  ///
  /// 서버는 그 채널 방에 들어가 있을 때만 전하고, 사용자별 호출 한도를 넘으면 에러 없이
  /// 버린다. 키 입력마다 부르지 말고 부르는 쪽이 간격을 둔다. 연결 전이면 보내지 않는다.
  void startTyping(int channelId) =>
      _emitIfConnected('typing:start', {'channelId': channelId});

  /// [channelId] 채널에서 입력을 멈췄다고 알린다. 연결 전이면 보내지 않는다.
  void stopTyping(int channelId) =>
      _emitIfConnected('typing:stop', {'channelId': channelId});

  /// 지금 들어가 있는 채널 방.
  @visibleForTesting
  Iterable<int> get joinedChannelIds => _channels.keys;

  void dispose() {
    _teams.clear();
    _channels.clear();
    _everConnected = false;
    _disconnect();
    _events.close();
    _reconnected.close();
  }

  bool get _hasRooms => _teams.isNotEmpty || _channels.isNotEmpty;

  /// 방에 들어간다. 연결 전이면 연결하고, 연결되면 [_rejoin] 이 들어간다.
  void _join(String event, Map<String, int> payload) {
    final socket = _socket;
    if (socket == null) {
      _connect();
    } else if (socket.connected) {
      socket.emit(event, payload);
    }
  }

  /// 입력 중 알림처럼 놓쳐도 되는 이벤트를 보낸다. 끊긴 동안 쌓아 두었다가 늦게 보내지
  /// 않도록, 연결돼 있지 않으면 버린다.
  void _emitIfConnected(String event, Map<String, int> payload) {
    final socket = _socket;
    if (socket != null && socket.connected) socket.emit(event, payload);
  }

  void _leave(String event, Map<String, int> payload) {
    _socket?.emit(event, payload);
    if (_hasRooms) return;
    _everConnected = false;
    _disconnect();
  }

  /// 끊김 복구가 안 된 새 연결은 방 구독이 비어 있다.
  void _rejoin(io.Socket socket) {
    for (final teamId in _teams) {
      socket.emit('join:team', {'teamId': teamId});
    }
    for (final channelId in _channels.keys) {
      socket.emit('join', {'channelId': channelId});
    }
  }

  void _connect() {
    final token = _auth.accessToken;
    if (token == null) {
      Logger.e('access token 없이 소켓을 열 수 없습니다', tag: 'Socket');
      return;
    }
    // 앞 연결이 남아 있으면 버린다. 덮어쓰기만 하면 연결이 새고 이벤트가 두 번 온다.
    _disconnect();

    final socket = _createSocket(
      '$_origin/chat',
      io.OptionBuilder()
          .setPath('/ws/chat')
          .setTransports(['websocket'])
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .setAuth({'token': token})
          // 토큰을 바꿔 다시 만들 때 예전 헤더를 가진 연결을 재사용하지 않게 한다.
          .enableForceNew()
          .disableAutoConnect()
          .build(),
    );

    socket
      ..onConnect((_) {
        _reauthTried = false;
        Logger.d('소켓 연결 (recovered=${socket.recovered})', tag: 'Socket');
        _rejoin(socket);
        if (_everConnected && !socket.recovered) _reconnected.add(null);
        _everConnected = true;
      })
      ..onDisconnect((reason) => Logger.d('소켓 끊김: $reason', tag: 'Socket'))
      ..onConnectError(_onConnectError)
      ..on('exception', (e) => Logger.e('소켓 예외', tag: 'Socket', error: e))
      ..on('error', (e) => Logger.e('소켓 오류', tag: 'Socket', error: e));
    for (final name in listenedEvents) {
      socket.on(name, (data) {
        final payload = _payloadOf(data);
        // 메시지 내용이 로그에 그대로 남지 않게 이벤트 이름과 채널만 적는다.
        final channel = payload?['channelId'];
        // 입력 중 알림은 입력하는 사람마다 몇 초에 한 번씩 와서 로그를 덮으므로 남기지 않는다.
        if (name != 'typing') {
          Logger.d(
            '소켓 이벤트 $name${channel == null ? '' : ' (채널 $channel)'}',
            tag: 'Socket',
          );
        }
        if (payload != null) _events.add((name: name, data: payload));
      });
    }

    _socket = socket..connect();
  }

  /// 서버 이벤트의 payload 를 꺼낸다. Map 이 아니면 null.
  ///
  /// 서버는 연결 복구(connectionStateRecovery)를 켜 두어 방으로 보내는 이벤트마다
  /// 복구용 offset 을 마지막 인자로 붙인다. 인자가 둘 이상이면 라이브러리가 `data` 를
  /// 인자 List 로 넘기므로 첫 인자를 payload 로 쓴다.
  ///
  /// offset 은 라이브러리가 기억했다가 다시 연결할 때 서버에 보내므로 여기서는 쓰지 않는다.
  /// 복구되면(`recovered`) 서버가 놓친 이벤트를 같은 모양으로 다시 보내 이 경로로 받고,
  /// 복구되지 않으면 [reconnected] 로 다시 읽는다.
  static Map<String, dynamic>? _payloadOf(dynamic data) {
    final payload = data is List && data.isNotEmpty ? data.first : data;
    return payload is Map ? Map<String, dynamic>.from(payload) : null;
  }

  /// 연결하지 못했다. 서버가 인증 실패로 거절했으면 토큰을 갱신해 한 번만 다시 붙는다.
  ///
  /// 서버가 거절한 연결은 라이브러리가 다시 붙지 않는다. 네트워크 문제로 실패한 것은
  /// `인증 실패` 가 아니라 건드리지 않고, 라이브러리가 스스로 다시 붙는다.
  Future<void> _onConnectError(dynamic data) async {
    final message = data is Map ? '${data['message']}' : '$data';
    Logger.e('소켓 연결 실패: $message', tag: 'Socket');
    if (!message.startsWith('인증 실패') || _reauthTried) return;
    _reauthTried = true;

    _disconnect();
    // 갱신을 기다리는 사이 [joinTeam] 이 예전 토큰으로 먼저 연결했을 수 있다.
    // [_connect] 가 그 연결을 버리고 새 토큰으로 다시 만든다.
    if (await _auth.restoreSession() && _hasRooms) _connect();
  }

  void _disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}

/// API 주소(`https://host/api`)에서 소켓이 붙을 origin(`https://host`)만 남긴다.
@visibleForTesting
String socketOriginOf(String apiBaseUrl) {
  final uri = Uri.parse(apiBaseUrl);
  return '${uri.scheme}://${uri.authority}';
}
