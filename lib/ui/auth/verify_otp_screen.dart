import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/auth/widgets/auth_widgets.dart';
import 'package:cms/ui/auth/widgets/otp_input.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';

/// Step 2 of password recovery: enter the 6-digit OTP. Verifies on its own
/// once all digits are in; "Resend OTP" unlocks after a 30 s countdown.
class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key, required this.identifier});

  final String identifier;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 30;

  final _otp = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    _otp.addListener(_onOtpChanged);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    _focus.dispose();
    super.dispose();
  }

  // Typing clears the error and enables / disables Verify.
  void _onOtpChanged() => setState(() {
    if (_otp.text.isNotEmpty) _error = null;
  });

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_secondsLeft <= 1) t.cancel();
      setState(
        () => _secondsLeft = (_secondsLeft - 1).clamp(0, _resendSeconds),
      );
    });
  }

  Future<void> _verify() async {
    if (_otp.text.length != _otpLength) return;
    FocusScope.of(context).unfocus();
    final result = await context.read<AuthViewModel>().verifyOtp(
      widget.identifier,
      _otp.text,
    );
    if (!mounted) return;
    if (result.ok) {
      context.pushReplacement(
        RouterNames.resetPassword,
        extra: PasswordResetArgs(
          identifier: widget.identifier,
          resetToken: result.message,
        ),
      );
    } else if (result.message.isNotEmpty) {
      _otp.clear();
      setState(() => _error = result.message);
      _focus.requestFocus();
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    final result = await context.read<AuthViewModel>().sendOtp(
      widget.identifier,
    );
    if (!mounted) return;
    setState(() => _resending = false);
    if (result.ok) {
      _otp.clear();
      _startCountdown();
      AppToast.success(context, result.message);
    } else if (result.message.isNotEmpty) {
      AppToast.error(context, result.message);
    }
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RouterNames.forgotPassword);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<AuthViewModel, bool>((vm) => vm.isBusy);
    final masked = AuthViewModel.maskIdentifier(widget.identifier);
    final demoOtp = context.read<AuthViewModel>().demoOtpHint;
    return AuthScaffold(
      compactHero: true,
      onBack: busy ? null : _back,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeading(
            title: 'Verify OTP',
            subtitle: 'Enter the 6-digit code we sent to',
          ),
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Text(
                masked,
                style: AppTextTheme.style(
                  size: 13.5,
                  weight: FontWeight.w800,
                  color: AppColorData.textPrimary,
                ),
              ),
              AuthTextLink(label: 'Change', onTap: busy ? null : _back),
            ],
          ),
          const SizedBox(height: 22),
          AuthErrorBanner(message: _error),
          OtpInput(
            controller: _otp,
            focusNode: _focus,
            length: _otpLength,
            enabled: !busy,
            hasError: _error != null,
            onCompleted: (_) => _verify(),
          ),
          if (demoOtp != null) ...[
            const SizedBox(height: 10),
            Text(
              'Demo mode: use OTP $demoOtp',
              textAlign: TextAlign.center,
              style: AppTextTheme.style(size: 12, color: AppColorData.textHint),
            ),
          ],
          const SizedBox(height: 24),
          AuthPrimaryButton(
            label: 'Verify OTP',
            loading: busy && !_resending,
            onPressed: _otp.text.length == _otpLength ? _verify : null,
          ),
          const SizedBox(height: 18),
          Center(child: _resendRow(busy)),
        ],
      ),
    );
  }

  Widget _resendRow(bool busy) {
    final waiting = _secondsLeft > 0;
    final mmss = '00:${_secondsLeft.toString().padLeft(2, '0')}';
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Didn\'t receive the code?',
          style: AppTextTheme.style(
            size: 13,
            color: AppColorData.textSecondary,
          ),
        ),
        if (waiting)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Text(
              'Resend in $mmss',
              style: AppTextTheme.style(
                size: 13.5,
                weight: FontWeight.w700,
                color: AppColorData.textHint,
              ),
            ),
          )
        else if (_resending)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          AuthTextLink(label: 'Resend OTP', onTap: busy ? null : _resend),
      ],
    );
  }
}
