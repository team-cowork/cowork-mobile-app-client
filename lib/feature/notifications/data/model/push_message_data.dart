import 'package:equatable/equatable.dart';

/// FCM 으로 받은 푸시의 data 부분.
///
/// 키는 cowork-notification `internal/infra/fcm/sender.go` 의 `DataKey*` 와 맞춘다.
/// 서버는 값을 모두 문자열로 보낸다. 빠졌거나 형식이 틀린 값은 null 이다.
class PushMessageData extends Equatable {
  const PushMessageData({
    required this.eventId,
    required this.accountId,
    required this.title,
    required this.body,
  });

  factory PushMessageData.fromData(Map<String, dynamic> data) {
    String? text(String key) {
      final value = data[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    return PushMessageData(
      eventId: text('eventId'),
      accountId: int.tryParse(text('accountId') ?? ''),
      title: text('title'),
      body: text('body'),
    );
  }

  /// 알림을 만든 이벤트 id. 같은 이벤트가 다시 와도 같다.
  final String? eventId;

  /// 이 푸시를 받을 계정 id. 기기의 계정이 바뀐 직후엔 이전 계정 것이 올 수 있다.
  final int? accountId;

  final String? title;
  final String? body;

  @override
  List<Object?> get props => [eventId, accountId, title, body];
}
