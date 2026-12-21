import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/shared_account.dart';
import '../shared_account_provider_value.dart';

part 'create_shared_account_request.freezed.dart';
part 'create_shared_account_request.g.dart';

/// `POST /channels/{channelId}/accounts` 요청 본문. 화면에서는
/// [CreateSharedAccountRequest.of] 로 만든다.
@Freezed(fromJson: false, toJson: true)
abstract class CreateSharedAccountRequest with _$CreateSharedAccountRequest {
  @JsonSerializable(includeIfNull: false)
  const factory CreateSharedAccountRequest({
    /// 서비스 종류. (예: GITHUB, CUSTOM)
    required String provider,

    /// CUSTOM 서비스의 이름.
    String? providerLabel,

    /// 로그인 아이디(이메일·사용자 이름).
    String? accountIdentifier,

    /// 비밀번호 또는 API 키. 서버가 암호화해 저장한다.
    String? credential,
  }) = _CreateSharedAccountRequest;

  /// 앱 서비스 [provider] 를 서버 값으로 바꿔 담는다.
  factory CreateSharedAccountRequest.of({
    required SharedAccountProvider provider,
    String? providerLabel,
    String? accountIdentifier,
    String? credential,
  }) => CreateSharedAccountRequest(
    provider: providerValueOf(provider),
    providerLabel: providerLabel,
    accountIdentifier: accountIdentifier,
    credential: credential,
  );
}
