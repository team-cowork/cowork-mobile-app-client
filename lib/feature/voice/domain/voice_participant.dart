import 'package:equatable/equatable.dart';

import '../../../shared/domain/enums/chat_avatar_color.dart';
import '../../../shared/domain/profile_entity.dart';

/// 음성 채널에 있는 한 사람.
class VoiceParticipant extends Equatable {
  const VoiceParticipant({
    required this.profile,
    required this.avatarColor,
    this.speaking = false,
    this.muted = false,
    this.isMe = false,
  });

  final ProfileEntity profile;
  final ChatAvatarColor avatarColor;

  /// 지금 말하고 있는지. 들어가기 전에는 알 수 없어 늘 false 다.
  final bool speaking;

  /// 마이크가 꺼져 있는지. 들어가기 전에는 알 수 없어 늘 false 다.
  final bool muted;

  final bool isMe;

  @override
  List<Object?> get props => [profile, avatarColor, speaking, muted, isMe];
}
