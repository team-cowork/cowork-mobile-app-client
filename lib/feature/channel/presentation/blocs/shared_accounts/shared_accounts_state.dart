part of 'shared_accounts_bloc.dart';

typedef SharedAccountsState = AsyncState<SharedAccountsData>;

/// 계정 목록과, 화면이 한 번 알릴 새로고침 실패 사유.
final class SharedAccountsData extends Equatable {
  const SharedAccountsData({required this.accounts, this.errorMessage});

  /// 서버 순서(등록 순) 그대로.
  final List<SharedAccount> accounts;

  /// 직전 새로고침이 실패한 사유. 화면이 스낵바로 한 번 알린다.
  final String? errorMessage;

  SharedAccountsData withError(String message) =>
      SharedAccountsData(accounts: accounts, errorMessage: message);

  @override
  List<Object?> get props => [accounts, errorMessage];
}
