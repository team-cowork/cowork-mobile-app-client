import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/base_scaffold.dart';
import '../widgets/github_login_button.dart';

/// Figma `App / Login` 화면 퍼블리싱.
///
/// 다크 배경 위에 Cowork 로고 + 타이틀/서브타이틀, GitHub 로그인 버튼을 노출한다.
class LoginView extends StatelessWidget {
  const LoginView({super.key, this.onGithubLogin});

  final VoidCallback? onGithubLogin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BaseScaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Logo(background: colors.primaryContainer),
                const SizedBox(height: AppSpacing.s24),
                Text(
                  'Cowork',
                  style: AppFont.displayM.copyWith(color: AppColors.neutral100),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '팀 협업을 위한 올인원 워크스페이스',
                  style: AppFont.subtextL.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.s32),
                GithubLoginButton(onPressed: onGithubLogin),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.background});

  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.r20),
      ),
      child: AppIcon.logo(),
    );
  }
}
