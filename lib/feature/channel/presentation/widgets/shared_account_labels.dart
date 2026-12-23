import '../../domain/shared_account.dart';

/// 서비스 이름. 직접 적는 서비스는 고를 때만 `직접 입력` 으로 보인다.
const sharedAccountProviderLabels = {
  SharedAccountProvider.github: 'GitHub',
  SharedAccountProvider.notion: 'Notion',
  SharedAccountProvider.jira: 'Jira',
  SharedAccountProvider.google: 'Google',
  SharedAccountProvider.facebook: 'Facebook',
  SharedAccountProvider.instagram: 'Instagram',
  SharedAccountProvider.npm: 'npm',
  SharedAccountProvider.openai: 'OpenAI',
  SharedAccountProvider.pypi: 'PyPI',
  SharedAccountProvider.vercel: 'Vercel',
  SharedAccountProvider.aws: 'AWS',
  SharedAccountProvider.custom: '직접 입력',
};

/// 화면에 보일 계정 서비스 이름. 서버가 이름을 주지 않으면 앱의 서비스 이름을 쓴다.
String sharedAccountNameOf(SharedAccount account) => account.name.isNotEmpty
    ? account.name
    : sharedAccountProviderLabels[account.provider] ?? '알 수 없는 서비스';
