import 'package:flutter/foundation.dart';
import 'package:cms/data/repositories/auth/auth_dummy_repo.dart';
import 'package:cms/data/repositories/auth/auth_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Login, forgot password, OTP check and password reset.
///
/// Each call sets [ViewState.busy] while it runs and returns an
/// [ActionResult] whose message the screen shows on failure.
class AuthViewModel extends BaseViewModel {
  AuthViewModel({AuthRepository? repo, SessionService? session})
    : _repo = repo ?? locator<AuthRepository>(),
      _session = session ?? locator<SessionService>();

  final AuthRepository _repo;
  final SessionService _session;

  Future<ActionResult> _run(Future<String> Function() task) async {
    if (isBusy) return const ActionResult.fail('');
    setState(ViewState.busy);
    try {
      final message = await task();
      setState(ViewState.success);
      return ActionResult.ok(message);
    } catch (e) {
      errorMsg = messageOf(e);
      setState(ViewState.error);
      return ActionResult.fail(errorMsg);
    }
  }

  /// OTP to show on screen while the app runs on the offline demo backend
  /// (debug builds only). Null with a real backend.
  String? get demoOtpHint => kDebugMode && _repo is AuthDummyRepository
      ? AuthDummyRepository.demoOtp
      : null;

  /// Signs in and saves the session on the device.
  Future<ActionResult> login(String identifier, String password) =>
      _run(() async {
        final user = await _repo.login(
          identifier: identifier.trim(),
          password: password,
        );
        await _session.signIn(user);
        return 'Welcome back, ${user.name}!';
      });

  Future<ActionResult> sendOtp(String identifier) => _run(() async {
    await _repo.sendOtp(identifier.trim());
    return 'OTP sent to ${maskIdentifier(identifier)}';
  });

  /// On success the result message is the reset token for [resetPassword].
  Future<ActionResult> verifyOtp(String identifier, String otp) =>
      _run(() => _repo.verifyOtp(identifier: identifier.trim(), otp: otp));

  Future<ActionResult> resetPassword({
    required String identifier,
    required String resetToken,
    required String newPassword,
  }) => _run(() async {
    await _repo.resetPassword(
      identifier: identifier.trim(),
      resetToken: resetToken,
      newPassword: newPassword,
    );
    return 'Password updated. Please log in with your new password.';
  });

  /// `ad***@aastratech.com` / `******3210`, for "OTP sent to …" texts.
  static String maskIdentifier(String identifier) {
    final v = identifier.trim();
    if (v.contains('@')) {
      final at = v.indexOf('@');
      final name = v.substring(0, at);
      final keep = name.length <= 2
          ? name.substring(0, 1)
          : name.substring(0, 2);
      return '$keep***${v.substring(at)}';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return v;
    return '${'*' * (digits.length - 4)}${digits.substring(digits.length - 4)}';
  }
}
