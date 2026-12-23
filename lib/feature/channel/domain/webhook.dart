import 'package:equatable/equatable.dart';

/// 외부 서비스가 채널에 메시지를 올리는 웹훅.
///
/// 비밀키는 발급 응답에서 한 번만 오므로 여기 두지 않는다. 화면이 받은 즉시 보여 주고 버린다.
class Webhook extends Equatable {
  const Webhook({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.isActive,
    required this.isSecure,
    required this.url,
  });

  final int id;
  final String name;
  final String? avatarUrl;

  /// 꺼 두면 실행 요청을 받지 않는다.
  final bool isActive;

  /// 켜져 있으면 실행 요청에 `X-Webhook-Secret` 헤더가 있어야 한다.
  final bool isSecure;

  /// 실행 URL. 서명이 들어 있어 아는 사람은 누구나 채널에 메시지를 보낼 수 있다.
  final String url;

  @override
  List<Object?> get props => [id, name, avatarUrl, isActive, isSecure, url];
}
