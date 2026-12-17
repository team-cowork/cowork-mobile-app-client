import 'package:cowork_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/base_scaffold.dart';

/// Figma `App / Login` 화면 퍼블리싱.
///
/// 다크 배경 위에 Cowork 로고 + 타이틀/서브타이틀, DataGSM 로그인 버튼을 노출한다.
///
/// [showDevSignIn] 이면 DataGSM 버튼 위에 개발 계정 id/password 폼을 둔다. 폼은
/// Figma 에 없는 개발용 화면이라 디자인 시스템 입력창·버튼으로만 만든다.
class LoginView extends StatelessWidget {
  const LoginView({
    super.key,
    this.onDataGsmLogin,
    this.showDevSignIn = false,
    this.onDevSignIn,
  });

  /// DataGSM 로그인 버튼 탭 콜백. 실제 인증 연동 시 주입한다.
  final VoidCallback? onDataGsmLogin;

  /// 개발 계정 폼을 보여 줄지. debug 빌드에 자격증명이 있을 때만 켠다.
  final bool showDevSignIn;

  /// 개발 계정 폼의 로그인 콜백. null 이면(로그인 진행 중) 폼을 막는다.
  final void Function(String id, String password)? onDevSignIn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BaseScaffold(
      body: SafeArea(
        child: Center(
          // 폼이 있으면 키보드가 올라올 때 화면이 넘친다.
          child: SingleChildScrollView(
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
                if (showDevSignIn) ...[
                  _DevSignInForm(onSubmit: onDevSignIn),
                  const SizedBox(height: AppSpacing.s24),
                  const _OrDivider(),
                  const SizedBox(height: AppSpacing.s24),
                ],
                _DataGsmLoginButton(onPressed: onDataGsmLogin),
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

/// DataGSM 버튼과 같은 폭.
const double _loginWidth = 256;

/// 개발 계정 id/password 입력. 화면을 떠나면 버려지는 입력이라 Bloc 없이 든다.
class _DevSignInForm extends StatefulWidget {
  const _DevSignInForm({this.onSubmit});

  final void Function(String id, String password)? onSubmit;

  @override
  State<_DevSignInForm> createState() => _DevSignInFormState();
}

class _DevSignInFormState extends State<_DevSignInForm> {
  String _id = '';
  String _password = '';

  bool get _enabled => widget.onSubmit != null;

  bool get _canSubmit =>
      _enabled && _id.trim().isNotEmpty && _password.isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    widget.onSubmit!(_id.trim(), _password);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _loginWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CoworkTextField(
            labelText: '개발 계정',
            hintText: '아이디',
            enabled: _enabled,
            textInputAction: TextInputAction.next,
            onChanged: (value) => setState(() => _id = value),
          ),
          const SizedBox(height: AppSpacing.s12),
          CoworkTextField(
            hintText: '비밀번호',
            enabled: _enabled,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onChanged: (value) => setState(() => _password = value),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.s12),
          CoworkButton(
            label: '개발 계정으로 로그인',
            size: CoworkButtonSize.large,
            enabled: _canSubmit,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final line = Expanded(child: Divider(color: colors.outlineVariant));

    return SizedBox(
      width: _loginWidth,
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: Text(
              '또는',
              style: AppFont.subtextM.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
          line,
        ],
      ),
    );
  }
}

class _DataGsmLoginButton extends StatelessWidget {
  const _DataGsmLoginButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'DataGSM으로 로그인',
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.r14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.r14),
          child: SizedBox(
            width: _loginWidth,
            height: 51,
            child: ExcludeSemantics(
              child: Row(
                // SizedBox 가 폭 256 을 강제해서 MainAxisSize.min 은 먹지 않는다.
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon.dataGsm(),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    'DataGSM으로 로그인',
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
