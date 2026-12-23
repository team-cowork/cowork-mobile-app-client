import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_shared_account_request.freezed.dart';
part 'update_shared_account_request.g.dart';

/// `PATCH /channels/{channelId}/accounts/{accountId}` 요청 본문.
///
/// 서버는 보낸 필드만 바꾼다. 안 보낸(null) 필드는 본문에서 빼서 기존 값을 유지한다.
/// 서비스 종류는 바꿀 수 없다.
@Freezed(fromJson: false, toJson: true)
abstract class UpdateSharedAccountRequest with _$UpdateSharedAccountRequest {
  @JsonSerializable(includeIfNull: false)
  const factory UpdateSharedAccountRequest({
    String? accountIdentifier,

    /// 새 비밀번호 또는 API 키.
    String? credential,

    /// CUSTOM 서비스의 새 이름.
    String? providerLabel,
  }) = _UpdateSharedAccountRequest;
}
