import 'package:equatable/equatable.dart';

/// 공유 계정이 쓰이는 서비스. 목록에 없는 서비스는 [custom] 으로 이름을 직접 적는다.
enum SharedAccountProvider {
  github,
  notion,
  jira,
  google,
  facebook,
  instagram,
  npm,
  openai,
  pypi,
  vercel,
  aws,
  custom,
}

/// 계정 공유 채널에 등록된 계정 하나.
///
/// 비밀번호(API 키)는 서버가 암호화해 두고 가린 값만 준다. 원문은 복사할 때만 받는다.
class SharedAccount extends Equatable {
  const SharedAccount({
    required this.id,
    required this.provider,
    required this.name,
    this.providerLabel,
    this.loginUrl,
    this.identifier,
    this.maskedCredential,
    this.connectedViaOAuth = false,
  });

  final int id;

  /// 서비스. 앱이 모르는 서비스면 null 이다.
  final SharedAccountProvider? provider;

  /// 화면에 보일 서비스 이름. 서버가 이름을 주지 않으면 빈 문자열이다.
  final String name;

  /// [SharedAccountProvider.custom] 서비스에 직접 적은 이름.
  final String? providerLabel;

  /// 서비스 로그인 페이지. 직접 적은 서비스면 없다.
  final Uri? loginUrl;

  /// 로그인 아이디(이메일·사용자 이름).
  final String? identifier;

  /// 가린 비밀번호. (예: `••••w0rd`) 비밀번호를 저장하지 않았으면 null 이다.
  final String? maskedCredential;

  /// OAuth 로 연결한 계정인지.
  final bool connectedViaOAuth;

  /// 복사할 비밀번호가 있는지.
  bool get hasCredential => maskedCredential != null;

  @override
  List<Object?> get props => [
    id,
    provider,
    name,
    providerLabel,
    loginUrl,
    identifier,
    maskedCredential,
    connectedViaOAuth,
  ];
}
