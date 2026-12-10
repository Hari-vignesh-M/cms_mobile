import 'package:cms/data/models/auth/app_user_model.dart';

/// Login and password-reset calls. Swap [AuthDummyRepository] for an
/// API-backed implementation in `locator.dart` when the backend is ready.
///
/// Every method throws an `AppException` with a user-facing message on
/// failure.
abstract class AuthRepository {
  /// [identifier] is an email address or a mobile number.
  Future<AppUser> login({required String identifier, required String password});

  /// Sends a one-time password to the account's email / phone.
  Future<void> sendOtp(String identifier);

  /// Checks the OTP and returns a short-lived token for [resetPassword].
  Future<String> verifyOtp({required String identifier, required String otp});

  Future<void> resetPassword({
    required String identifier,
    required String resetToken,
    required String newPassword,
  });
}
