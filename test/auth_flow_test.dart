import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cms/app.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/routes/router_pages.dart';
import 'package:cms/data/repositories/auth/auth_dummy_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/auth/login_screen.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/auth_view_model/auth_view_model.dart';

Future<void> _tap(WidgetTester tester, String text) async {
  final f = find.text(text).last;
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
}

Future<void> _wait(WidgetTester tester, [int ms = 1200]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('validators', () {
    test('email or phone', () {
      expect(Validators.emailOrPhone('admin@aastratech.com'), isNull);
      expect(Validators.emailOrPhone('98765 43210'), isNull);
      expect(Validators.emailOrPhone('+91 98765 43210'), isNull);
      expect(Validators.emailOrPhone('12345'), isNotNull);
      expect(Validators.emailOrPhone('admin@'), isNotNull);
      expect(Validators.emailOrPhone(''), isNotNull);
    });

    test('new password', () {
      expect(Validators.newPassword('abc12345'), isNull);
      expect(Validators.newPassword('short1'), isNotNull);
      expect(Validators.newPassword('onlyletters'), isNotNull);
    });

    test('masking', () {
      expect(
        AuthViewModel.maskIdentifier('admin@aastratech.com'),
        'ad***@aastratech.com',
      );
      expect(AuthViewModel.maskIdentifier('9876543210'), '******3210');
    });
  });

  group('dummy auth', () {
    final repo = AuthDummyRepository(latency: Duration.zero);

    test('logs in by email or phone, rejects wrong password', () async {
      final a = await repo.login(
        identifier: 'ADMIN@aastratech.com',
        password: 'Admin@123',
      );
      final b = await repo.login(
        identifier: '+91 98765 43210',
        password: 'Admin@123',
      );
      expect(a.id, b.id);
      expect(
        () => repo.login(identifier: a.email, password: 'nope'),
        throwsA(isA<Exception>()),
      );
    });

    test('OTP + reset changes the password', () async {
      await repo.sendOtp('sales@aastratech.com');
      final token = await repo.verifyOtp(
        identifier: 'sales@aastratech.com',
        otp: AuthDummyRepository.demoOtp,
      );
      await repo.resetPassword(
        identifier: 'sales@aastratech.com',
        resetToken: token,
        newPassword: 'NewPass123',
      );
      final u = await repo.login(
        identifier: '9123456780',
        password: 'NewPass123',
      );
      expect(u.id, 'U2');
    });
  });

  // Small phone + large accessibility text: any RenderFlex overflow fails
  // the test via tester.takeException().
  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('full flow on ${size.width.toInt()}px, no overflow', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await setupLocator();
      await locator<SessionService>().signOut();
      await tester.pumpWidget(const MyApp());
      AppRouter.router.go(RouterNames.splash);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      // Splash, then login after 3 s.
      expect(find.text('Customer Management System'), findsOneWidget);
      await _wait(tester, 3500);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Account Login'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Empty submit shows validation.
      await _tap(tester, 'Log in');
      await tester.pump();
      expect(find.text('Enter your email or phone number'), findsOneWidget);

      // Wrong password shows the error banner.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'admin@aastratech.com');
      await tester.enterText(fields.at(1), 'wrong');
      await _tap(tester, 'Log in');
      await _wait(tester);
      expect(
        find.text('Incorrect email / phone number or password.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Forgot password → OTP → reset → back to login.
      await _tap(tester, 'Forgot Password?');
      await _wait(tester, 500);
      expect(find.text('Send OTP'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _tap(tester, 'Send OTP');
      await _wait(tester);
      expect(find.text('Verify OTP'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField).last, '000000');
      await _wait(tester);
      expect(find.textContaining('Invalid OTP'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        AuthDummyRepository.demoOtp,
      );
      await _wait(tester);
      expect(find.text('Set New Password'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final pw = find.byType(TextFormField);
      await tester.enterText(pw.at(0), 'Admin@456');
      await tester.enterText(pw.at(1), 'Admin@456');
      await tester.pump();
      await _tap(tester, 'Update Password');
      await _wait(tester);
      expect(find.text('Password Updated'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _tap(tester, 'Back to Login');
      await _wait(tester, 500);
      expect(find.text('Account Login'), findsOneWidget);

      // Log in with the new password → home.
      final login = find.byType(TextFormField);
      await tester.enterText(login.at(0), '9876543210');
      await tester.enterText(login.at(1), 'Admin@456');
      await _tap(tester, 'Log in');
      await _wait(tester, 2500);
      expect(find.byType(LoginScreen), findsNothing);
      expect(locator<SessionService>().isSignedIn, isTrue);
      expect(tester.takeException(), isNull);

      // Reset the dummy password for the next run.
      await locator<SessionService>().signOut();
      await locator.reset();
    });
  }
}
