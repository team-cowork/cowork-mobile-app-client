import 'package:cowork_app/app/app_router.dart';
import 'package:cowork_app/app/push_message_listener.dart';
import 'package:cowork_app/core/network/chat_socket.dart';
import 'package:cowork_app/core/network/dev_http_overrides.dart';
import 'package:cowork_app/core/utils/logger.dart';
import 'package:cowork_app/feature/auth/data/auth_repository.dart';
import 'package:cowork_app/feature/auth/data/dgsm_oauth_config.dart';
import 'package:cowork_app/feature/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_role_policy_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/channel_unread_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/shared_account_repository.dart';
import 'package:cowork_app/feature/channel/data/repositories/webhook_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/chat_file_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/dm_repository.dart';
import 'package:cowork_app/feature/chat/data/repositories/message_repository.dart';
import 'package:cowork_app/feature/notes/data/repositories/note_attachment_repository.dart';
import 'package:cowork_app/feature/notes/data/repositories/notes_repository.dart';
import 'package:cowork_app/feature/notes/data/repositories/note_template_repository.dart';
import 'package:cowork_app/feature/notifications/data/notification_stream.dart';
import 'package:cowork_app/feature/notifications/data/push_messages.dart';
import 'package:cowork_app/feature/notifications/data/repositories/notification_repository.dart';
import 'package:cowork_app/feature/notifications/data/repositories/push_message_repository.dart';
import 'package:cowork_app/feature/profile/data/repositories/github_repository.dart';
import 'package:cowork_app/feature/issues/data/repositories/github_repo_repository.dart';
import 'package:cowork_app/feature/issues/data/repositories/issue_repository.dart';
import 'package:cowork_app/feature/profile/data/repositories/profile_repository.dart';
import 'package:cowork_app/feature/pulls/data/repositories/pull_request_repository.dart';
import 'package:cowork_app/feature/project/data/repositories/project_repository.dart';
import 'package:cowork_app/feature/search/data/repositories/recent_search_repository.dart';
import 'package:cowork_app/feature/search/data/repositories/search_repository.dart';
import 'package:cowork_app/feature/search/presentation/widgets/clear_recent_search_on_logout.dart';
import 'package:cowork_app/feature/setting/data/preference_repository.dart';
import 'package:cowork_app/feature/setting/data/push_repository.dart';
import 'package:cowork_app/feature/team/data/pending_invite.dart';
import 'package:cowork_app/feature/team/data/repositories/team_github_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_repository.dart';
import 'package:cowork_app/feature/team/data/repositories/team_role_repository.dart';
import 'package:cowork_app/feature/voice/data/repositories/voice_repository.dart';
import 'package:cowork_design_system/design_system.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:livekit_client/livekit_client.dart' show LiveKitClient;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DgsmOAuthConfig.assertConfigured();
  DevHttpOverrides.installIfDebug();
  await _initFirebase();
  await _initLiveKit();
  runApp(const CoworkApp());
}

/// 음성 채널(LiveKit)은 다른 WebRTC 호출보다 먼저 한 번 초기화해야 한다. 실패해도
/// 앱은 띄운다. 그때 LiveKit 은 WebRTC 기본 설정으로 돈다.
Future<void> _initLiveKit() async {
  try {
    await LiveKitClient.initialize();
  } catch (e, s) {
    Logger.e('LiveKit 초기화 실패', error: e, stackTrace: s);
  }
}

/// Firebase 설정 파일(`google-services.json`)은 커밋하지 않는다. 옵션 없이 부르면
/// 네이티브 설정 파일을 읽는데, 파일 없이 빌드한 PC 에서는 실패한다. 그래도 앱은
/// 띄우고 푸시만 못 쓰게 둔다([FirebasePushDevice]).
Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (e, s) {
    Logger.e('Firebase 초기화 실패. 푸시 알림을 쓸 수 없다', error: e, stackTrace: s);
  }
}

class CoworkApp extends StatelessWidget {
  const CoworkApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 인증이 필요한 API 는 [AuthRepository] 가 메모리에 들고 있는 access token 을
    // 써야 한다. 화면마다 새로 만들면 토큰 없는 인스턴스가 생기므로 여기서 한 번만
    // 만들어 내려보낸다.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(
          create: (context) =>
              ProfileRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(create: (_) => GithubRepository()),
        RepositoryProvider(
          create: (context) => TeamRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              TeamRoleRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              ChannelRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => VoiceRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              ProjectRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              NoteTemplateRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => NotesRepository(
            context.read<AuthRepository>(),
            teams: context.read<TeamRepository>(),
            channels: context.read<ChannelRepository>(),
          ),
        ),
        RepositoryProvider(
          create: (context) =>
              ChatFileRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => NoteAttachmentRepository(
            context.read<AuthRepository>(),
            files: context.read<ChatFileRepository>(),
          ),
        ),
        RepositoryProvider(
          create: (context) =>
              MessageRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              ChannelUnreadRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              SharedAccountRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              WebhookRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => DmRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => SearchRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(create: (_) => RecentSearchRepository()),
        // 초대 링크로 받은 코드. 라우터가 받아 두고 홈이 참여 시트로 꺼내 쓴다.
        RepositoryProvider(
          create: (_) => PendingInvite(),
          dispose: (invite) => invite.dispose(),
        ),
        // 채팅 서버 소켓 연결은 앱에 하나만 두고 화면들이 나눠 쓴다.
        RepositoryProvider(
          create: (context) => ChatSocket(context.read<AuthRepository>()),
          dispose: (socket) => socket.dispose(),
        ),
        RepositoryProvider(
          create: (context) =>
              PreferenceRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              ChannelRolePolicyRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => IssueRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              GithubRepoRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              TeamGithubRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) =>
              PullRequestRepository(context.read<AuthRepository>()),
        ),
        RepositoryProvider(
          create: (context) => PushRepository(context.read<AuthRepository>()),
        ),
        // 알림 SSE 는 로그인한 동안 앱 전체에서 하나를 열어 두고 받은 알림을 쌓는다.
        RepositoryProvider(
          create: (context) => NotificationRepository(
            NotificationStream(context.read<AuthRepository>()),
          ),
          dispose: (repository) => repository.dispose(),
        ),
        // 받은 푸시는 로그인한 동안 지금 계정 것만 골라 보여 주고, 누르면 이동한다.
        RepositoryProvider(
          create: (context) => PushMessageRepository(
            const FirebasePushMessages(),
            myAccountId: context.read<ProfileRepository>().fetchMyId,
          ),
          dispose: (repository) => repository.dispose(),
        ),
      ],
      child: BlocProvider(
        create: (context) => AuthBloc(
          repository: context.read<AuthRepository>(),
          profile: context.read<ProfileRepository>(),
        )..add(const AuthEvent.sessionRestored()),
        child: MultiBlocListener(
          listeners: [
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  (previous is Authenticated) != (current is Authenticated),
              listener: (context, state) {
                final notifications = context.read<NotificationRepository>();
                final pushMessages = context.read<PushMessageRepository>();
                if (state is Authenticated) {
                  notifications.start();
                  pushMessages.start();
                } else {
                  notifications.stop();
                  pushMessages.stop();
                }
              },
            ),
            const ClearRecentSearchOnLogout(),
          ],
          child: MaterialApp.router(
            title: 'cowork',
            debugShowCheckedModeBanner: false,
            // 디자인이 다크 전용이라 시스템 설정과 무관하게 다크로 고정한다.
            theme: AppTheme.dark(),
            // 날짜·시간 선택 창 같은 Material 기본 문구를 한국어로 띄운다.
            locale: const Locale('ko'),
            supportedLocales: const [Locale('ko')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: appRouter,
            builder: (context, child) =>
                PushMessageListener(router: appRouter, child: child!),
          ),
        ),
      ),
    );
  }
}
