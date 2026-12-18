import 'dart:async';

import 'package:cowork_app/feature/notifications/data/push_messages.dart';

/// 테스트가 푸시를 직접 흘려 넣는 [PushMessages].
class FakePushMessages implements PushMessages {
  final foregroundController =
      StreamController<Map<String, dynamic>>.broadcast();
  final openedController = StreamController<Map<String, dynamic>>.broadcast();
  Map<String, dynamic>? initialData;
  var initialCalls = 0;

  @override
  Stream<Map<String, dynamic>> get foreground => foregroundController.stream;

  @override
  Stream<Map<String, dynamic>> get opened => openedController.stream;

  @override
  Future<Map<String, dynamic>?> initial() async {
    initialCalls++;
    return initialData;
  }
}

/// 서버가 보내는 모양 그대로(값은 모두 문자열).
Map<String, dynamic> push({
  String? eventId = 'e1',
  String? accountId = '7',
  String title = '새 메시지',
  String body = '안녕하세요',
}) => {
  'eventId': ?eventId,
  'accountId': ?accountId,
  'title': title,
  'body': body,
};
