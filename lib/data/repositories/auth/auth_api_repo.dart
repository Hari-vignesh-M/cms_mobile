import 'package:cms/data/repositories/auth/auth_repo.dart';
import 'package:cms/services/api/api_client.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Auth against the CMS web API.
///
/// - `POST Login/Login {userIdentifier, password}` returns
///   `{accessToken, refreshToken, user}`; tokens go to [SessionService].
/// - Reset password is three calls: `Login/ForgetPassword` (sends OTP),
///   `Login/VerifyResetPasswordOtp`, `Login/ChangePassword`. The server gives
///   no reset token, so [verifyOtp] returns a placeholder and
///   [resetPassword] re-sends the identifier with the new password.
class AuthApiRepository implements AuthRepository {
  AuthApiRepository({required ApiClient api, required SessionService session})
    : _api = api,
      _session = session;

  final ApiClient _api;
  final SessionService _session;

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    final json = await _api.post(
      'Login/Login',
      body: {'userIdentifier': identifier, 'password': password},
      auth: false,
    );
    final src = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final access = src['accessToken'] as String? ?? '';
    final refresh = src['refreshToken'] as String? ?? '';
    final user = src['user'];
    if (access.isEmpty || user is! Map<String, dynamic>) {
      throw const ServerException('Unexpected response from the server.');
    }
    await _session.setTokens(access, refresh);
    return AppUser.fromApi(user);
  }

  @override
  Future<void> sendOtp(String identifier) async {
    await _api.post(
      'Login/ForgetPassword',
      body: {'UserIdentifier': identifier},
      auth: false,
    );
  }

  @override
  Future<String> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    await _api.post(
      'Login/VerifyResetPasswordOtp',
      body: {'otp': otp, 'userIdentifier': identifier},
      auth: false,
    );
    return 'verified';
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String resetToken,
    required String newPassword,
  }) async {
    await _api.post(
      'Login/ChangePassword',
      body: {
        'userIdentifier': identifier,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      },
      auth: false,
    );
  }
}
