import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/auth_repository.dart';
import '../../domain/shared_account.dart';
import '../model/requests/create_shared_account_request.dart';
import '../model/requests/update_shared_account_request.dart';
import '../model/responses/shared_account_response.dart';

/// 비밀번호 복사 응답에 원문이 없을 때.
class MissingCredentialException implements Exception {
  const MissingCredentialException();

  @override
  String toString() => 'MissingCredentialException';
}

/// 계정 공유(ACCOUNT_SHARE) 채널의 공유 계정 저장소. channel 서비스를 부른다.
class SharedAccountRepository {
  SharedAccountRepository(AuthRepository auth)
    : this.withDio(
        // 디버그 로그는 응답 본문을 남기는데, 복사 응답엔 비밀번호 원문이 들어 있다.
        createAuthedDio(ApiService.channel, auth)
          ..interceptors.removeWhere((it) => it is LogInterceptor),
      );

  SharedAccountRepository.withDio(this._dio);

  final Dio _dio;

  /// 채널의 공유 계정을 서버 순서(등록 순) 그대로. 비밀번호는 모두 `••••` 로 온다.
  Future<List<SharedAccount>> fetchAccounts(int channelId) async => [
    for (final json in unwrapListPayload(
      (await _dio.get<String>('/channels/$channelId/accounts')).data ?? '',
    ))
      SharedAccountResponse.fromJson(json).toSharedAccount(),
  ];

  /// 공유 계정 하나. 가린 비밀번호에 끝 몇 자리가 보인다.
  Future<SharedAccount> fetchAccount(int channelId, int accountId) async =>
      _accountOf(
        await _dio.get<String>('/channels/$channelId/accounts/$accountId'),
      );

  Future<SharedAccount> createAccount(
    int channelId,
    CreateSharedAccountRequest request,
  ) async => _accountOf(
    await _dio.post<String>(
      '/channels/$channelId/accounts',
      data: request.toJson(),
    ),
  );

  Future<SharedAccount> updateAccount(
    int channelId,
    int accountId,
    UpdateSharedAccountRequest request,
  ) async => _accountOf(
    await _dio.patch<String>(
      '/channels/$channelId/accounts/$accountId',
      data: request.toJson(),
    ),
  );

  Future<void> deleteAccount(int channelId, int accountId) =>
      _dio.delete<String>('/channels/$channelId/accounts/$accountId');

  /// 비밀번호 원문. 서버는 부를 때마다 누가 복사했는지 기록을 남긴다.
  ///
  /// 원문이 비어 오면 [MissingCredentialException] 을 던진다.
  Future<String> fetchCredential(int channelId, int accountId) async {
    final credential = unwrapPayload(
      (await _dio.post<String>(
            '/channels/$channelId/accounts/$accountId/credential/copy',
          )).data ??
          '',
    )['credential'];
    if (credential is! String || credential.isEmpty) {
      throw const MissingCredentialException();
    }
    return credential;
  }

  SharedAccount _accountOf(Response<String> response) =>
      SharedAccountResponse.fromJson(
        unwrapPayload(response.data ?? ''),
      ).toSharedAccount();
}
