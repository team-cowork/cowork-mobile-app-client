part of 'shared_account_detail_bloc.dart';

sealed class SharedAccountDetailEvent extends Equatable {
  const SharedAccountDetailEvent();

  /// 계정 상세를 다시 읽는다. 화면은 그동안 목록의 값을 보인다.
  const factory SharedAccountDetailEvent.requested() =
      SharedAccountDetailRequested;

  /// 로그인 아이디를 클립보드에 넣는다.
  const factory SharedAccountDetailEvent.identifierCopied() =
      SharedAccountIdentifierCopied;

  /// 비밀번호 원문을 받아 클립보드에 넣는다.
  const factory SharedAccountDetailEvent.credentialCopied() =
      SharedAccountCredentialCopied;

  /// 비밀번호 원문을 받아 화면에 보인다.
  const factory SharedAccountDetailEvent.credentialRevealed() =
      SharedAccountCredentialRevealed;

  /// 보이던 비밀번호 원문을 다시 가린다.
  const factory SharedAccountDetailEvent.credentialHidden() =
      SharedAccountCredentialHidden;

  /// 수정 시트가 고친 계정을 반영한다.
  const factory SharedAccountDetailEvent.edited(SharedAccount account) =
      SharedAccountEdited;

  /// 계정을 지운다.
  const factory SharedAccountDetailEvent.deleteRequested() =
      SharedAccountDeleteRequested;

  @override
  List<Object?> get props => [];
}

final class SharedAccountDetailRequested extends SharedAccountDetailEvent {
  const SharedAccountDetailRequested();
}

final class SharedAccountIdentifierCopied extends SharedAccountDetailEvent {
  const SharedAccountIdentifierCopied();
}

final class SharedAccountCredentialCopied extends SharedAccountDetailEvent {
  const SharedAccountCredentialCopied();
}

final class SharedAccountCredentialRevealed extends SharedAccountDetailEvent {
  const SharedAccountCredentialRevealed();
}

final class SharedAccountCredentialHidden extends SharedAccountDetailEvent {
  const SharedAccountCredentialHidden();
}

final class SharedAccountEdited extends SharedAccountDetailEvent {
  const SharedAccountEdited(this.account);

  final SharedAccount account;

  @override
  List<Object?> get props => [account];
}

final class SharedAccountDeleteRequested extends SharedAccountDetailEvent {
  const SharedAccountDeleteRequested();
}
