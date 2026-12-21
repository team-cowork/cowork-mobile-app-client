part of 'dm_block_bloc.dart';

typedef DmBlockState = AsyncState<DmBlockData>;

/// DM 상대의 차단 상태.
final class DmBlockData extends Equatable {
  const DmBlockData({
    required this.peerId,
    required this.isBlocked,
    this.saving = false,
    this.errorMessage,
  });

  /// 대화 상대 id. 탈퇴 등으로 찾지 못하면 null 이고, 이때는 차단할 수 없다.
  final int? peerId;

  /// 내가 상대를 차단했는지.
  final bool isBlocked;

  /// 차단·해제 요청이 오가는 중인지.
  final bool saving;

  /// 직전 차단·해제가 실패한 사유. 화면이 한 번 보여 준다.
  final String? errorMessage;

  DmBlockData copyWith({bool? isBlocked, bool saving = false}) => DmBlockData(
    peerId: peerId,
    isBlocked: isBlocked ?? this.isBlocked,
    saving: saving,
  );

  DmBlockData withError(String message) =>
      DmBlockData(peerId: peerId, isBlocked: isBlocked, errorMessage: message);

  @override
  List<Object?> get props => [peerId, isBlocked, saving, errorMessage];
}
