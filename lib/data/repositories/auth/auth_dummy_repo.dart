import 'package:cms/data/repositories/auth/auth_repo.dart';
import 'package:cms/data/models/auth/app_user_model.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Offline stand-in for the auth API, with demo accounts.
///
/// Demo accounts (log in with the email or the mobile number):
///   admin@aastratech.com / 9876543210  — password `Admin@123`
///   sales@aastratech.com / 9123456780  — password `Sales@123`
/// Every OTP is [demoOtp]. Password changes last until the app restarts.
class AuthDummyRepository implements AuthRepository {
  AuthDummyRepository({this.latency = const Duration(milliseconds: 900)});

  final Duration latency;

  static const String demoOtp = '123456';

  final List<_Account> _accounts = [
    _Account(
      const AppUser(
        id: 'U1',
        name: 'CMS Admin',
        role: 'Administrator',
        username: 'cmsadmin',
        email: 'admin@aastratech.com',
        phone: '9876543210',
      ),
      'Admin@123',
    ),
    _Account(
      const AppUser(
        id: 'U2',
        name: 'Priya Raman',
        role: 'Sales Executive',
        username: 'priya.raman',
        email: 'sales@aastratech.com',
        phone: '9123456780',
      ),
      'Sales@123',
    ),
  ];

  final Map<String, String> _resetTokens = {};

  /// Last 10 digits of a phone number, or the lower-cased email.
  static String normalise(String identifier) {
    final v = identifier.trim();
    if (v.contains('@')) return v.toLowerCase();
    final digits = v.replaceAll(RegExp(r'\D'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  _Account? _find(String identifier) {
    final key = normalise(identifier);
    for (final a in _accounts) {
      if (a.user.email.toLowerCase() == key || a.user.phone == key) return a;
    }
    return null;
  }

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final account = _find(identifier);
    if (account == null || account.password != password) {
      throw const UnauthorizedException(
        'Incorrect email / phone number or password.',
      );
    }
    return account.user;
  }

  @override
  Future<void> sendOtp(String identifier) async {
    await Future<void>.delayed(latency);
    if (_find(identifier) == null) {
      throw const NotFoundException(
        'No account is registered with this email or phone number.',
      );
    }
  }

  @override
  Future<String> verifyOtp({
    required String identifier,
    required String otp,
  }) async {
    await Future<void>.delayed(latency);
    if (otp != demoOtp) {
      throw const ValidationException('Invalid OTP. Please check and retry.');
    }
    final token = 'reset-${DateTime.now().microsecondsSinceEpoch}';
    _resetTokens[normalise(identifier)] = token;
    return token;
  }

  @override
  Future<void> resetPassword({
    required String identifier,
    required String resetToken,
    required String newPassword,
  }) async {
    await Future<void>.delayed(latency);
    final key = normalise(identifier);
    final account = _find(identifier);
    if (account == null || _resetTokens[key] != resetToken) {
      throw const ValidationException(
        'This reset link has expired. Please request a new OTP.',
      );
    }
    account.password = newPassword;
    _resetTokens.remove(key);
  }
}

class _Account {
  _Account(this.user, this.password);
  final AppUser user;
  String password;
}
