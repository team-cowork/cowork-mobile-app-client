import 'package:equatable/equatable.dart';

/// 메시지에 달린 이모지 반응 하나.
class ChatReaction extends Equatable {
  const ChatReaction({
    required this.emoji,
    required this.count,
    this.mine = false,
  });

  final String emoji;

  /// 이 이모지로 반응한 사람 수.
  final int count;

  /// 내가 이 이모지로 반응했는지.
  final bool mine;

  @override
  List<Object?> get props => [emoji, count, mine];
}
