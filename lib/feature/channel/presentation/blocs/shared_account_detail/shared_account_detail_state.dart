part of 'shared_account_detail_bloc.dart';

/// 상세 시트는 목록의 계정을 바로 보이므로 늘 [AsyncSuccess] 다.
typedef SharedAccountDetailState = AsyncState<SharedAccountDetail>;

/// 상세 시트가 그리는 데이터.
final class SharedAccountDetail extends Equatable {
  const SharedAccountDetail(
    this.account, {
    this.revealedCredential,
    this.busy = false,
    this.deleting = false,
    this.deleted = false,
    this.notice,
    this.errorMessage,
  });

  final SharedAccount account;

  /// 보기를 눌러 받은 비밀번호 원문. 가려 두었으면 null.
  final String? revealedCredential;

  /// 비밀번호를 받거나 계정을 지우는 중인지. 그동안 버튼을 잠근다.
  final bool busy;

  /// 계정을 지우는 중인지. 그동안 시트를 닫지 못하게 한다.
  final bool deleting;

  /// 계정을 지웠는지. 시트가 닫힌다.
  final bool deleted;

  /// 직전 동작의 결과. (예: `비밀번호를 복사했어요.`)
  final String? notice;

  /// 직전 동작이 실패한 사유.
  final String? errorMessage;

  /// 값을 바꾼 복사본. [notice]·[errorMessage] 는 직전 동작의 결과라 넘기지 않으면
  /// 지운다. [hide] 가 true 면 보이던 비밀번호를 버린다.
  SharedAccountDetail copyWith({
    SharedAccount? account,
    String? revealedCredential,
    bool hide = false,
    bool? busy,
    bool? deleting,
    bool? deleted,
    String? notice,
    String? errorMessage,
  }) => SharedAccountDetail(
    account ?? this.account,
    revealedCredential: hide
        ? null
        : revealedCredential ?? this.revealedCredential,
    busy: busy ?? this.busy,
    deleting: deleting ?? this.deleting,
    deleted: deleted ?? this.deleted,
    notice: notice,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    account,
    revealedCredential,
    busy,
    deleting,
    deleted,
    notice,
    errorMessage,
  ];
}
