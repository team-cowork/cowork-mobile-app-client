import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain/shared_account.dart';
import '../shared_account_provider_value.dart';

part 'shared_account_response.freezed.dart';
part 'shared_account_response.g.dart';

/// `/channels/{channelId}/accounts` 계열 응답의 공유 계정 하나. 화면에서 쓰는 필드만
/// 옮긴다.
///
/// 목록 응답의 [maskedCredential] 은 늘 `••••` 이고, 상세 응답은 끝 2~4자리를 보인다.
@freezed
abstract class SharedAccountResponse with _$SharedAccountResponse {
  const SharedAccountResponse._();

  const factory SharedAccountResponse({
    /// 없으면 fromJson 이 던진다.
    required int id,

    /// 서비스 종류. (예: GITHUB, CUSTOM)
    String? provider,

    /// CUSTOM 서비스에 직접 적은 이름.
    String? providerLabel,

    /// 화면에 보일 서비스 이름. 서버가 [providerLabel] 까지 따져 채운다.
    String? displayName,
    String? loginUrl,
    String? accountIdentifier,

    /// 가린 비밀번호. 저장한 비밀번호가 없으면 null.
    String? maskedCredential,
    @Default(false) bool connectedViaOAuth,
  }) = _SharedAccountResponse;

  factory SharedAccountResponse.fromJson(Map<String, dynamic> json) =>
      _$SharedAccountResponseFromJson(json);

  SharedAccount toSharedAccount() => SharedAccount(
    id: id,
    provider: sharedAccountProviderOf(provider),
    name: displayName ?? providerLabel ?? '',
    providerLabel: providerLabel,
    loginUrl: switch (loginUrl) {
      final url? => Uri.tryParse(url),
      null => null,
    },
    identifier: accountIdentifier,
    maskedCredential: maskedCredential,
    connectedViaOAuth: connectedViaOAuth,
  );
}
