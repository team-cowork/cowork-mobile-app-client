import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../../shared/utils/client_message_id.dart';
import '../../../data/model/requests/update_webhook_request.dart';
import '../../../data/repositories/webhook_repository.dart';
import '../../../domain/webhook.dart';

part 'channel_webhooks_event.dart';
part 'channel_webhooks_state.dart';

/// [channelId] 채널의 웹훅 목록과 웹훅 하나하나의 변경을 맡는 Bloc.
///
/// 목록 화면과 상세 화면이 같이 쓴다. 변경은 서버 답을 받은 뒤 그 값으로 바꾼다. 답을
/// 기다리는 동안 그 웹훅을 [ChannelWebhooksData.busy] 에 넣어 조작을 잠근다.
///
/// 만드는 요청은 시트의 `CommandBloc` 이 보내고 결과만 [ChannelWebhookAdded] 로 받는다.
///
/// 서버는 목록 조회부터 `channel_manage` 권한을 확인한다. 목록이 403 이면 이 채널의 웹훅을
/// 관리할 수 없다는 뜻이라 화면 전체 실패로 보여 준다.
class ChannelWebhooksBloc
    extends Bloc<ChannelWebhooksEvent, ChannelWebhooksState> {
  ChannelWebhooksBloc(this._repository, {required this.channelId})
    : super(const ChannelWebhooksState.initial()) {
    on<ChannelWebhooksRequested>(_onLoad);
    on<ChannelWebhookAdded>(_onAdded);
    on<ChannelWebhookRenamed>(_onRenamed);
    on<ChannelWebhookActiveToggled>(_onActiveToggled);
    on<ChannelWebhookSecurityModeToggled>(_onSecurityModeToggled);
    on<ChannelWebhookUrlRotated>(_onUrlRotated);
    on<ChannelWebhookDeleted>(_onDeleted);
  }

  final WebhookRepository _repository;
  final int channelId;

  final _messages = StreamController<String>.broadcast();
  final _secrets = StreamController<WebhookSecret>.broadcast();

  /// 한 번만 알릴 결과 문구. 화면이 SnackBar 로 띄운다.
  Stream<String> get messages => _messages.stream;

  /// 보안 모드를 켜서 새로 받은 비밀키. 화면이 한 번만 보여 주고, 상태에는 남기지 않는다.
  Stream<WebhookSecret> get secrets => _secrets.stream;

  /// 보안 모드 요청의 멱등 키. 응답을 못 받고 같은 모드로 다시 보내면 같은 키를 써서
  /// 서버가 처음 결과(비밀키 포함)를 돌려주게 한다.
  final _securityKeys = <int, ({bool isSecure, String key})>{};

  /// 실행 URL 재발급 요청의 멱등 키. 같은 이유로 성공할 때까지 둔다.
  final _rotateKeys = <int, String>{};

  Future<void> _onLoad(
    ChannelWebhooksRequested event,
    Emitter<ChannelWebhooksState> emit,
  ) async {
    emit(const ChannelWebhooksState.loading());
    try {
      final webhooks = await _repository.fetchWebhooks(channelId);
      emit(
        ChannelWebhooksState.success(ChannelWebhooksData(webhooks: webhooks)),
      );
    } catch (e, s) {
      Logger.e('웹훅 목록 조회 실패', tag: 'Webhook', error: e, stackTrace: s);
      emit(ChannelWebhooksState.failure(failureMessageOf(e)));
    }
  }

  /// 새 웹훅을 목록 끝에 붙인다. 서버 목록도 만든 순서다.
  void _onAdded(ChannelWebhookAdded event, Emitter<ChannelWebhooksState> emit) {
    final data = _data;
    if (data == null) return;
    emit(
      ChannelWebhooksState.success(
        ChannelWebhooksData(
          webhooks: [
            for (final webhook in data.webhooks)
              if (webhook.id != event.webhook.id) webhook,
            event.webhook,
          ],
          busy: data.busy,
        ),
      ),
    );
  }

  Future<void> _onRenamed(
    ChannelWebhookRenamed event,
    Emitter<ChannelWebhooksState> emit,
  ) {
    final name = event.name.trim();
    if (name.isEmpty) return Future.value();
    return _change(
      emit,
      event.webhookId,
      failure: '웹훅 이름을 바꾸지 못했어요.',
      request: () => _repository.updateWebhook(
        channelId,
        event.webhookId,
        UpdateWebhookRequest(name: name),
      ),
    );
  }

  Future<void> _onActiveToggled(
    ChannelWebhookActiveToggled event,
    Emitter<ChannelWebhooksState> emit,
  ) => _change(
    emit,
    event.webhookId,
    failure: event.value ? '웹훅을 켜지 못했어요.' : '웹훅을 끄지 못했어요.',
    request: () => _repository.updateWebhook(
      channelId,
      event.webhookId,
      UpdateWebhookRequest(isActive: event.value),
    ),
  );

  Future<void> _onSecurityModeToggled(
    ChannelWebhookSecurityModeToggled event,
    Emitter<ChannelWebhooksState> emit,
  ) {
    final id = event.webhookId;
    final isSecure = event.value;
    return _change(
      emit,
      id,
      failure: '보안 모드를 바꾸지 못했어요.',
      success: isSecure ? '보안 모드를 켰어요.' : '보안 모드를 껐어요.',
      request: () async {
        // 잠금(busy)을 지난 뒤에 키를 고른다. 요청 중에 들어와 버려지는 이벤트가 보낸
        // 요청의 키를 덮어쓰지 않게 하려는 것이다.
        final previous = _securityKeys[id];
        final key = previous != null && previous.isSecure == isSecure
            ? previous.key
            : newClientMessageId();
        _securityKeys[id] = (isSecure: isSecure, key: key);
        try {
          final issued = await _repository.changeSecurityMode(
            channelId,
            id,
            isSecure: isSecure,
            idempotencyKey: key,
          );
          _securityKeys.remove(id);
          if (issued.secret case final secret? when !_secrets.isClosed) {
            _secrets.add((webhookName: issued.webhook.name, secret: secret));
          }
          return issued.webhook;
        } catch (e) {
          // 쿨다운 뒤의 재시도도 새 키가 필요하다(서버 규칙). WebhookModeCooldown 은
          // DioException 이 아니라 여기서 함께 버려진다.
          if (!keepsIdempotencyKey(e)) _securityKeys.remove(id);
          rethrow;
        }
      },
    );
  }

  Future<void> _onUrlRotated(
    ChannelWebhookUrlRotated event,
    Emitter<ChannelWebhooksState> emit,
  ) {
    final id = event.webhookId;
    return _change(
      emit,
      id,
      failure: '실행 URL을 새로 발급하지 못했어요.',
      success: '실행 URL을 새로 발급했어요. 연결한 서비스의 URL도 바꿔 주세요.',
      request: () async {
        final key = _rotateKeys.putIfAbsent(id, newClientMessageId);
        try {
          final webhook = await _repository.rotateExecutionId(
            channelId,
            id,
            idempotencyKey: key,
          );
          _rotateKeys.remove(id);
          return webhook;
        } catch (e) {
          if (!keepsIdempotencyKey(e)) _rotateKeys.remove(id);
          rethrow;
        }
      },
    );
  }

  Future<void> _onDeleted(
    ChannelWebhookDeleted event,
    Emitter<ChannelWebhooksState> emit,
  ) => _change(
    emit,
    event.webhookId,
    failure: '웹훅을 삭제하지 못했어요.',
    success: '웹훅을 삭제했어요.',
    request: () async {
      try {
        await _repository.deleteWebhook(channelId, event.webhookId);
      } on DioException catch (e) {
        // 다른 곳에서 이미 지웠다. 목록에서 빼면 원하는 결과와 같다.
        if (e.response?.statusCode != 404) rethrow;
      }
      return null;
    },
  );

  /// [id] 웹훅에 [request] 를 보내고, 답으로 온 웹훅으로 바꾼다. 답이 null 이면 목록에서
  /// 뺀다. 이미 요청 중인 웹훅이면 무시한다.
  ///
  /// 기다리는 사이 다른 웹훅이 바뀌었을 수 있어, 답을 받으면 그때의 목록에서 [id] 만 고친다.
  Future<void> _change(
    Emitter<ChannelWebhooksState> emit,
    int id, {
    required String failure,
    required Future<Webhook?> Function() request,
    String? success,
  }) async {
    final before = _data;
    if (before == null ||
        before.webhookOf(id) == null ||
        before.busy.contains(id)) {
      return;
    }
    _emit(emit, before.webhooks, {...before.busy, id});

    Webhook? updated;
    try {
      updated = await request();
    } catch (e, s) {
      Logger.e(failure, tag: 'Webhook', error: e, stackTrace: s);
      _notify(_messageOf(e, failure));
      final after = _data;
      if (after != null) {
        _emit(emit, after.webhooks, {...after.busy}..remove(id));
      }
      return;
    }
    final after = _data;
    if (after == null) return;
    _emit(emit, [
      for (final webhook in after.webhooks)
        if (webhook.id != id) webhook else if (updated != null) updated,
    ], {...after.busy}..remove(id));
    if (success != null) _notify(success);
  }

  ChannelWebhooksData? get _data => switch (state) {
    AsyncSuccess(:final data) => data,
    _ => null,
  };

  void _emit(
    Emitter<ChannelWebhooksState> emit,
    List<Webhook> webhooks,
    Set<int> busy,
  ) => emit(
    ChannelWebhooksState.success(
      ChannelWebhooksData(webhooks: webhooks, busy: busy),
    ),
  );

  /// 기다리는 사이 화면을 떠났으면 스트림도 닫혀 있다.
  void _notify(String message) {
    if (!_messages.isClosed) _messages.add(message);
  }

  static String _messageOf(Object error, String fallback) => switch (error) {
    WebhookModeCooldown(:final retryAfterSeconds?) =>
      '보안 모드는 $retryAfterSeconds초 뒤에 다시 바꿀 수 있어요.',
    WebhookModeCooldown() => '보안 모드는 잠시 뒤에 다시 바꿀 수 있어요.',
    _ => failureMessageOf(error, fallback)!,
  };

  @override
  Future<void> close() async {
    await _messages.close();
    await _secrets.close();
    return super.close();
  }
}
