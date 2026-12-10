import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/auth/widgets/auth_widgets.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';

/// "Account Login": email / phone + password, show-hide password,
/// Forgot Password, inline error for wrong credentials.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _clearError(String _) {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthViewModel>();
    final result = await auth.login(_id.text, _password.text);
    if (!mounted) return;
    if (result.ok) {
      TextInput.finishAutofillContext();
      context.read<SessionViewModel>().refresh();
      context.go(RouterNames.home);
      AppToast.success(context, result.message);
    } else if (result.message.isNotEmpty) {
      setState(() => _error = result.message);
    }
  }

  void _forgot() {
    // Carry a valid id over so the user doesn't retype it.
    final id = _id.text.trim();
    final valid = Validators.emailOrPhone(id) == null;
    context.push(
      RouterNames.forgotPassword,
      extra: valid ? PasswordResetArgs(identifier: id) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthViewModel, bool>((vm) => vm.isBusy);
    return AuthScaffold(
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidate,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHeading(
                title: 'Account Login',
                subtitle: 'Welcome back — sign in to your workspace.',
              ),
              const SizedBox(height: 26),
              AuthErrorBanner(message: _error),
              AuthTextField(
                label: 'Email / Phone no',
                hint: 'Email address or phone number',
                icon: Icons.person_outline_rounded,
                controller: _id,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                validator: Validators.emailOrPhone,
                onChanged: _clearError,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: 'Password',
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                controller: _password,
                focusNode: _passwordFocus,
                enabled: !busy,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter your password' : null,
                onChanged: _clearError,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: AuthTextLink(
                  label: 'Forgot Password?',
                  onTap: busy ? null : _forgot,
                ),
              ),
              const SizedBox(height: 18),
              AuthPrimaryButton(
                label: 'Log in',
                loading: busy,
                onPressed: _submit,
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: AppColorData.textHint,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Trouble signing in? Contact your administrator.',
                      textAlign: TextAlign.center,
                      style: AppTextTheme.style(
                        size: 12,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
