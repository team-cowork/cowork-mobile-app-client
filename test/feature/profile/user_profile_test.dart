import 'dart:convert';
import 'dart:typed_data';

import 'package:cowork_app/feature/profile/data/model/responses/user_response.dart';
import 'package:cowork_app/feature/profile/data/profile_store.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/profile/domain/enums/user_status.dart';
import 'package:cowork_app/feature/profile/domain/profile.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// 받은 요청을 적어 두고 사용자 한 명을 돌려주는 서버.
class _UserServer implements HttpClientAdapter {
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.uri.path}');
    return ResponseBody.fromString(
      jsonEncode({
        'status': 'OK',
        'code': 200,
        'message': 'OK',
        'data': {'id': 2, 'name': '서연', 'profile_image_url': 'https://a/2.png'},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('다른 사용자 프로필 조회', () {
    tearDown(() {
      ProfileStore.instance
        ..currentUserId = null
        ..name = '김준혁';
    });

    test('GET /users/{id} 를 읽고 내 프로필 캐시는 그대로 둔다', () async {
      ProfileStore.instance
        ..currentUserId = 1
        ..name = '나';
      final server = _UserServer();
      final repository = ProfileRepository.withDio(
        Dio(
          BaseOptions(
            baseUrl: 'https://example.test/api/user',
            responseType: ResponseType.plain,
          ),
        )..httpClientAdapter = server,
      );

      final user = await repository.fetchUser(2);

      expect(server.calls, ['GET /api/user/users/2']);
      expect(user.name, '서연');
      expect(ProfileStore.instance.currentUserId, 1);
      expect(ProfileStore.instance.name, '나');
    });
  });

  group('UserProfile.fromUser', () {
    test('값이 있는 필드만 골라 담는다', () {
      const user = UserResponse(
        id: 2,
        name: '서연',
        nickname: 'seoyeon',
        specialty: '백엔드 개발자',
        status: 'online',
        statusMessage: '리뷰 환영',
        description: '서버를 만들어요',
        studentNumber: '2105',
        major: 'SW개발과',
        githubId: 'seoyeon-dev',
        profileImageUrl: 'https://a/2.png',
        roles: ['GENERAL_STUDENT'],
      );

      expect(
        UserProfile.fromUser(user, id: 2),
        const UserProfile(
          id: 2,
          name: '서연',
          avatarUrl: 'https://a/2.png',
          status: UserStatus.online,
          statusMessage: '리뷰 환영',
          description: '서버를 만들어요',
          subtitle: '@seoyeon · 백엔드 개발자',
          metaChips: ['2105', 'SW개발과', 'GitHub @seoyeon-dev'],
        ),
      );
    });

    test('빈 문자열은 없는 값으로 보고, id 가 없으면 요청한 id 를 쓴다', () {
      const user = UserResponse(
        name: '',
        nickname: '별명',
        statusMessage: '',
        description: '',
        profileImageUrl: '',
        githubId: '',
      );

      final profile = UserProfile.fromUser(user, id: 9);

      expect(profile.id, 9);
      expect(profile.name, '별명');
      expect(profile.avatarUrl, isEmpty);
      expect(profile.statusMessage, isEmpty);
      expect(profile.description, isEmpty);
      expect(profile.metaChips, isEmpty);
      expect(profile.status, UserStatus.offline);
    });

    test('고른 상태가 있으면 접속 상태보다 먼저 보인다', () {
      const user = UserResponse(
        id: 2,
        name: '서연',
        status: 'online',
        customStatus: 'DO_NOT_DISTURB',
      );

      expect(UserProfile.fromUser(user, id: 2).status, UserStatus.doNotDisturb);
      expect(UserStatus.doNotDisturb.label, '방해 금지');
    });

    test('고른 상태가 만료되면 접속 상태를 따른다', () {
      const user = UserResponse(
        id: 2,
        name: '서연',
        status: 'online',
        customStatus: 'DO_NOT_DISTURB',
        statusExpiresAt: '2026-12-22T09:00:00Z',
      );
      UserStatus statusAt(DateTime now) =>
          UserProfile.fromUser(user, id: 2, now: now).status;

      expect(
        statusAt(DateTime.utc(2026, 12, 22, 8, 59)),
        UserStatus.doNotDisturb,
      );
      expect(statusAt(DateTime.utc(2026, 12, 22, 9)), UserStatus.online);
    });
  });
}
