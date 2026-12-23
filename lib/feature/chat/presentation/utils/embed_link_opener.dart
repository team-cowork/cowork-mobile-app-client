import '../../../../core/utils/logger.dart';
import '../../../../shared/utils/external_url.dart';
import '../../domain/chat_embed.dart';

/// 링크 미리보기 카드의 주소를 외부 브라우저로 연다. 잘 열렸으면 null, 아니면 사용자에게
/// 보일 사유를 돌려준다.
Future<String?> openEmbedLink(ChatEmbed embed, UrlOpener open) async {
  try {
    return await open(Uri.parse(embed.url)) ? null : '링크를 열 수 있는 앱이 없어요.';
  } catch (e, s) {
    Logger.e('링크 열기 실패', tag: 'Chat', error: e, stackTrace: s);
    return '링크를 열지 못했어요.';
  }
}
