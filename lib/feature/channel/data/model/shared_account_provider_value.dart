import '../../domain/shared_account.dart';

/// 앱의 [SharedAccountProvider] 와 서버 `provider` 값의 짝.
const _providerValues = {
  SharedAccountProvider.github: 'GITHUB',
  SharedAccountProvider.notion: 'NOTION',
  SharedAccountProvider.jira: 'JIRA',
  SharedAccountProvider.google: 'GOOGLE',
  SharedAccountProvider.facebook: 'FACEBOOK',
  SharedAccountProvider.instagram: 'INSTAGRAM',
  SharedAccountProvider.npm: 'NPM',
  SharedAccountProvider.openai: 'OPENAI',
  SharedAccountProvider.pypi: 'PYPI',
  SharedAccountProvider.vercel: 'VERCEL',
  SharedAccountProvider.aws: 'AWS',
  SharedAccountProvider.custom: 'CUSTOM',
};

/// 요청에 실을 서버 `provider` 값.
String providerValueOf(SharedAccountProvider provider) =>
    _providerValues[provider]!;

/// 서버 `provider` 값을 앱 서비스로. 앱이 모르는 값이면 null.
SharedAccountProvider? sharedAccountProviderOf(String? value) => _providerValues
    .entries
    .where((entry) => entry.value == value)
    .firstOrNull
    ?.key;
