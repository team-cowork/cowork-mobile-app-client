part of 'channel_typing_bloc.dart';

/// 채널에서 지금 입력 중인 다른 사람.
final class ChannelTypingState extends Equatable {
  const ChannelTypingState([this.names = const []]);

  /// 입력 중인 사람의 표시 이름. 먼저 입력을 시작한 사람부터. 이름을 받아 오기 전인
  /// 사람은 아직 넣지 않는다.
  final List<String> names;

  @override
  List<Object?> get props => [names];
}
