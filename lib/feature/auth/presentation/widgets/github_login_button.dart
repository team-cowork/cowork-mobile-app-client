import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

class GithubLoginButton extends StatelessWidget {
  const GithubLoginButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'GitHub로 로그인',
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.r14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.r14),
          child: SizedBox(
            width: 256,
            height: 51,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon.github(),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    'GitHub로 로그인',
                    style: AppFont.labelS.copyWith(color: AppColors.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
