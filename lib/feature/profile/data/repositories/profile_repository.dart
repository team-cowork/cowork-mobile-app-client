import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../shared/utils/image_content_type.dart';
import '../../../../shared/utils/initial.dart';
import '../../../auth/data/auth_repository.dart';
import '../model/requests/confirm_profile_image_request.dart';
import '../model/requests/presigned_upload_request.dart';
import '../model/requests/update_me_request.dart';
import '../model/requests/update_status_request.dart';
import '../model/responses/presigned_upload_response.dart';
import '../model/responses/user_display_name_response.dart';
import '../model/responses/user_response.dart';
import '../profile_store.dart';

/// `/users/me` 를 다루는 저장소. 내 프로필 조회·수정과 프로필 사진을 맡고, 다른
/// 사용자의 표시 이름 조회(`/users/batch`)와 프로필 조회(`/users/{id}`)도 맡는다.
///
/// 조회·수정·상태 변경이 모두 같은 사용자 표현을 돌려주므로 [UserResponse] 하나로
/// 받는다. 프로필 화면과 편집 화면이 같은 응답에서 서로 다른 필드를 쓰기 때문에,
/// 화면용 변환은 각 도메인 모델의 `fromMe` 팩토리가 맡는다.
class ProfileRepository {
  ProfileRepository(AuthRepository auth)
    : this.withDio(
        createAuthedDio(ApiService.user, auth),
        createDio(ApiService.user),
      );

  ProfileRepository.withDio(this._dio, [Dio? uploader])
    : _uploader = uploader ?? _dio;

  final Dio _dio;

  /// 사진을 스토리지의 presigned URL 로 직접 올릴 때 쓰는 dio.
  ///
  /// [_dio] 를 쓰면 인터셉터가 Authorization 을 붙이는데, presigned 서명에 없는
  /// 헤더가 섞이면 스토리지가 요청을 거부한다. 그래서 인증 없는 dio 로 따로 보낸다.
  final Dio _uploader;

  /// 내 프로필 조회.
  Future<UserResponse> fetchMe() async =>
      _cache(await _get(_dio.get<String>('/users/me')));

  /// 내 계정 id. 로그인 직후 [fetchMe] 가 채워 둔 값을 쓰고, 아직 없으면 한 번 읽는다.
  Future<int> fetchMyId() async {
    final cached = ProfileStore.instance.currentUserId;
    if (cached != null) return cached;
    final id = (await fetchMe()).id;
    if (id == null) throw StateError('내 계정 id 를 알 수 없다');
    return id;
  }

  /// [userId] 사용자의 프로필. 다른 사람 프로필 시트에 쓴다.
  ///
  /// 내 프로필 캐시([ProfileStore])는 건드리지 않는다. 남의 정보로 덮으면 안 된다.
  Future<UserResponse> fetchUser(int userId) =>
      _get(_dio.get<String>('/users/$userId'));

  /// [userIds] 사용자의 표시 이름. 서버 상한([_batchSize])에 맞춰 나눠 읽는다.
  Future<List<UserDisplayNameResponse>> fetchDisplayNames(
    Iterable<int> userIds,
  ) async {
    final ids = userIds.toSet().toList();
    return [
      for (var start = 0; start < ids.length; start += _batchSize)
        ...await _fetchDisplayNameBatch(ids.skip(start).take(_batchSize)),
    ];
  }

  Future<List<UserDisplayNameResponse>> _fetchDisplayNameBatch(
    Iterable<int> ids,
  ) async {
    final users = unwrapPayload(
      (await _dio.get<String>(
            '/users/batch',
            queryParameters: {'ids': ids.join(',')},
          )).data ??
          '',
    )['users'];
    if (users is! List) return const [];
    return [
      for (final json in users.whereType<Map<String, dynamic>>())
        UserDisplayNameResponse.fromJson(json),
    ];
  }

  /// `/users/batch` 가 한 번에 받는 id 수의 서버 상한.
  static const _batchSize = 100;

  /// 내 프로필 수정. 서버가 갱신된 프로필을 그대로 돌려준다.
  ///
  /// 프로필 사진은 여기서 못 바꾼다. 업로드는 [uploadProfileImage] 가 맡는다.
  Future<UserResponse> updateMe(UpdateMeRequest request) async => _cache(
    await _get(_dio.patch<String>('/users/me', data: request.toJson())),
  );

  /// 상태 메시지 변경. `custom_status` 는 필수라 서버가 들고 있던 값을 그대로
  /// 돌려보낸다.
  Future<UserResponse> updateStatus(UpdateStatusRequest request) async =>
      _cache(
        await _get(
          _dio.patch<String>('/users/me/status', data: request.toJson()),
        ),
      );

  /// 프로필 사진 업로드. presigned 발급 → 스토리지 PUT → confirm 3단계다.
  ///
  /// confirm 은 응답 본문이 없다. 새 사진 URL 은 뒤이어 부르는 조회·수정 응답에
  /// 실려 오므로 여기서 프로필을 다시 읽지 않는다.
  Future<void> uploadProfileImage(String path) async {
    // presigned 서명에 들어가므로 발급과 업로드가 같은 값을 써야 한다.
    final contentType = imageContentTypeOf(path);
    final presigned = PresignedUploadResponse.fromJson(
      unwrapPayload(
        (await _dio.post<String>(
              '/users/me/profile-image/presigned',
              data: PresignedUploadRequest(contentType: contentType).toJson(),
            )).data ??
            '',
      ),
    );

    // Uint8List 는 dio 가 변환 없이 그대로 실어 보낸다. 갤러리에서 고른 사진 한
    // 장이라 통째로 읽어도 부담이 없다.
    await _uploader.put<void>(
      presigned.uploadUrl,
      data: await File(path).readAsBytes(),
      options: Options(contentType: contentType),
    );

    await _dio.post<String>(
      '/users/me/profile-image/confirm',
      data: ConfirmProfileImageRequest(objectKey: presigned.objectKey).toJson(),
    );
  }

  /// 프로필 사진 삭제. 이후 조회 응답의 `profile_image_url` 은 비어서 온다.
  Future<void> deleteProfileImage() =>
      _dio.delete<String>('/users/me/profile-image');

  /// 응답 본문에서 envelope 을 벗겨 [UserResponse] 로 옮긴다.
  static Future<UserResponse> _get(Future<Response<String>> request) async =>
      UserResponse.fromJson(unwrapPayload((await request).data ?? ''));

  /// 이전 로그인 사용자의 id 를 지운다. 다음 사용자가 [fetchMe] 를 못 읽었을 때
  /// 이전 사용자의 회의록을 내 것으로 보지 않게 하려는 것이다.
  void forgetMe() => ProfileStore.instance.currentUserId = null;

  /// 회의록 작성자(내 이름·사진·id)를 쓰는 [ProfileStore] 를 최신 응답으로 갱신한다.
  ///
  /// 로그인 직후 [AuthBloc] 이 [fetchMe] 를 한 번 불러 여기서 id 가 채워진다.
  UserResponse _cache(UserResponse me) {
    final store = ProfileStore.instance;
    if (me.id case final int id) store.currentUserId = id;

    final name = me.name;
    if (name != null && name.isNotEmpty) {
      store
        ..name = name
        ..avatarInitial = initialOf(name)
        ..avatarUrl = me.profileImageUrl ?? '';
    }
    return me;
  }
}
