/// 채널에서 역할 권한 하나를 어떻게 둘지.
///
/// 채널 정책이 그 권한을 허용하거나 거부하지 않으면 역할 기본 권한([inherit])을 따른다.
enum PermissionOverride {
  deny,
  inherit,
  allow;

  /// 정책의 값(허용 true, 거부 false, 없음 null)에 맞는 설정.
  static PermissionOverride of(bool? allowed) => switch (allowed) {
    true => allow,
    false => deny,
    null => inherit,
  };
}
