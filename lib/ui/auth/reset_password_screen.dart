import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/auth/widgets/auth_widgets.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';

/// Step 3 of password recovery: choose a new password (with live rule
/// checks), then a success state that leads back to login.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.args});

  final PasswordResetArgs args;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _confirmFocus = FocusNode();
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Rebuild the rule checklist as the user types.
    _password.addListener(_refresh);
    _confirm.addListener(_refresh);
  }

  void _refresh() => setState(() => _error = null);

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    final result = await context.read<AuthViewModel>().resetPassword(
      identifier: widget.args.identifier,
      resetToken: widget.args.resetToken,
      newPassword: _password.text,
    );
    if (!mounted) return;
    if (result.ok) {
      setState(() => _done = true);
    } else if (result.message.isNotEmpty) {
      setState(() => _error = result.message);
    }
  }

  void _toLogin() => context.go(RouterNames.login);

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthViewModel, bool>((vm) => vm.isBusy);
    return PopScope(
      // After success, back goes to login rather than to the old form.
      canPop: !_done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toLogin();
      },
      child: AuthScaffold(
        compactHero: true,
        onBack: busy
            ? null
            : (_done || !context.canPop() ? _toLogin : () => context.pop()),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _done ? _success() : _form(busy),
        ),
      ),
    );
  }

  Widget _form(bool busy) {
    final pw = _password.text;
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidate,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeading(
              title: 'Set New Password',
              subtitle:
                  'Create a strong password you haven\'t used before for '
                  'this account.',
            ),
            const SizedBox(height: 26),
            AuthErrorBanner(message: _error),
            AuthTextField(
              label: 'New Password',
              hint: 'Enter new password',
              icon: Icons.lock_outline_rounded,
              controller: _password,
              enabled: !busy,
              isPassword: true,
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.newPassword,
              onSubmitted: (_) => _confirmFocus.requestFocus(),
            ),
            const SizedBox(height: 12),
            _Rule(ok: pw.length >= 8, text: 'At least 8 characters'),
            _Rule(
              ok:
                  RegExp(r'[A-Za-z]').hasMatch(pw) &&
                  RegExp(r'\d').hasMatch(pw),
              text: 'Contains letters and numbers',
            ),
            _Rule(
              ok: pw.isNotEmpty && pw == _confirm.text,
              text: 'Both passwords match',
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Confirm Password',
              hint: 'Re-enter new password',
              icon: Icons.lock_reset_rounded,
              controller: _confirm,
              focusNode: _confirmFocus,
              enabled: !busy,
              isPassword: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              validator: (v) {
                if (v == null || v.isEmpty) return 'Confirm your new password';
                return v == _password.text ? null : 'Passwords do not match';
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              label: 'Update Password',
              loading: busy,
              onPressed: pw.isEmpty || _confirm.text.isEmpty ? null : _submit,
            ),
            const SizedBox(height: 14),
            Center(
              child: AuthTextLink(
                label: 'Back to Login',
                icon: Icons.arrow_back_rounded,
                onTap: busy ? null : _toLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _success() {
    return Column(
      key: const ValueKey('done'),
      children: [
        const SizedBox(height: 8),
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColorData.success.withValues(alpha: 0.12),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColorData.success,
            size: 44,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Password Updated',
          textAlign: TextAlign.center,
          style: AppTextTheme.style(
            size: 22,
            weight: FontWeight.w800,
            color: AppColorData.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Your password has been reset. Log in with your new password '
          'to continue.',
          textAlign: TextAlign.center,
          style: AppTextTheme.style(
            size: 13.5,
            color: AppColorData.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: double.infinity,
          child: AuthPrimaryButton(label: 'Back to Login', onPressed: _toLogin),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.ok, required this.text});
  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColorData.success : AppColorData.textHint;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextTheme.style(
                size: 12.5,
                weight: ok ? FontWeight.w700 : FontWeight.w500,
                color: ok ? AppColorData.textPrimary : AppColorData.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
