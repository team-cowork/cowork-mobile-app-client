import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// 기기가 받은 푸시의 data. 테스트에서 Firebase 없이 갈아끼우려고 뺐다.
abstract interface class PushMessages {
  /// 앱이 앞에 떠 있을 때 받은 푸시.
  Stream<Map<String, dynamic>> get foreground;

  /// 백그라운드에서 OS 가 띄운 알림을 눌러 앱이 앞으로 왔다.
  Stream<Map<String, dynamic>> get opened;

  /// 꺼져 있던 앱을 알림을 눌러 켰으면 그 푸시. 아니면 null.
  Future<Map<String, dynamic>?> initial();
}

class FirebasePushMessages implements PushMessages {
  const FirebasePushMessages();

  /// `google-services.json` 없이 빌드하면 Firebase 초기화가 실패한 채로 뜬다.
  /// 그때는 푸시가 오지 않으니 빈 스트림으로 둔다.
  static bool get _configured => Firebase.apps.isNotEmpty;

  @override
  Stream<Map<String, dynamic>> get foreground => _configured
      ? FirebaseMessaging.onMessage.map((message) => message.data)
      : const Stream.empty();

  @override
  Stream<Map<String, dynamic>> get opened => _configured
      ? FirebaseMessaging.onMessageOpenedApp.map((message) => message.data)
      : const Stream.empty();

  @override
  Future<Map<String, dynamic>?> initial() async {
    if (!_configured) return null;
    return (await FirebaseMessaging.instance.getInitialMessage())?.data;
  }
}
