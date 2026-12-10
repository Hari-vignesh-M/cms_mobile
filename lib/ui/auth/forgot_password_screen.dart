import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/auth/widgets/auth_widgets.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';

/// Step 1 of password recovery: ask for the registered email / phone and
/// send an OTP. "Send OTP" stays disabled until something is typed.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialIdentifier = ''});

  final String initialIdentifier;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.initialIdentifier);
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RouterNames.login);
    }
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    final id = _id.text.trim();
    final result = await context.read<AuthViewModel>().sendOtp(id);
    if (!mounted) return;
    if (result.ok) {
      AppToast.success(context, result.message);
      context.push(
        RouterNames.verifyOtp,
        extra: PasswordResetArgs(identifier: id),
      );
    } else if (result.message.isNotEmpty) {
      setState(() => _error = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthViewModel, bool>((vm) => vm.isBusy);
    return AuthScaffold(
      compactHero: true,
      onBack: busy ? null : _backToLogin,
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHeading(
              title: 'Forgot Password?',
              subtitle:
                  'Enter your registered email or phone number and we\'ll '
                  'send you a one-time password (OTP) to reset it.',
            ),
            const SizedBox(height: 26),
            AuthErrorBanner(message: _error),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _id,
              builder: (context, value, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextField(
                    label: 'Email / Phone no',
                    hint: 'Email address or phone number',
                    icon: Icons.person_outline_rounded,
                    controller: _id,
                    enabled: !busy,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.send,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.emailOrPhone,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _send(),
                  ),
                  const SizedBox(height: 22),
                  AuthPrimaryButton(
                    label: 'Send OTP',
                    loading: busy,
                    onPressed: value.text.trim().isEmpty ? null : _send,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: AuthTextLink(
                label: 'Back to Login',
                icon: Icons.arrow_back_rounded,
                onTap: busy ? null : _backToLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
