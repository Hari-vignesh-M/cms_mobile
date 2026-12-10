import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/auth/forgot_password_screen.dart';
import 'package:cms/ui/auth/login_screen.dart';
import 'package:cms/ui/auth/reset_password_screen.dart';
import 'package:cms/ui/auth/verify_otp_screen.dart';
import 'package:cms/ui/meta_lead/dashboard/meta_lead_dashboard_screen.dart';
import 'package:cms/ui/meta_lead/demo_schedule/demo_schedule_screen.dart';
import 'package:cms/ui/meta_lead/follow_up_history/follow_up_history_screen.dart';
import 'package:cms/ui/meta_lead/lead_details/lead_details_screen.dart';
import 'package:cms/ui/meta_lead/leads/all_leads_screen.dart';
import 'package:cms/ui/meta_lead/meta_lead_shell.dart';
import 'package:cms/ui/splash/splash_screen.dart';
import 'package:cms/utils/config/di/locator.dart';

/// App flow: splash (3 s) → login / forgot password → home (dashboard).
class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static CustomTransitionPage<void> _page(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: const Duration(milliseconds: 180),
        transitionsBuilder: (context, animation, secondary, child) =>
            FadeTransition(opacity: animation, child: child),
      );

  /// Signed-out users only reach the splash and auth screens; signed-in
  /// users skip the auth screens.
  static String? _guard(BuildContext context, GoRouterState state) {
    final path = state.matchedLocation;
    if (path == RouterNames.splash) return null;
    final signedIn = locator<SessionService>().isSignedIn;
    final auth = RouterNames.isAuthRoute(path);
    if (!signedIn && !auth) return RouterNames.login;
    if (signedIn && auth) return RouterNames.home;
    return null;
  }

  /// The OTP and reset screens need the id (and token) from the step before.
  static String? _needsResetArgs(BuildContext _, GoRouterState s) =>
      s.extra is PasswordResetArgs ? null : RouterNames.forgotPassword;

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouterNames.splash,
    redirect: _guard,
    routes: [
      GoRoute(path: RouterNames.root, redirect: (_, _) => RouterNames.home),
      GoRoute(
        path: RouterNames.splash,
        pageBuilder: (c, s) => _page(s, const SplashScreen()),
      ),
      GoRoute(
        path: RouterNames.login,
        pageBuilder: (c, s) => _page(s, const LoginScreen()),
      ),
      GoRoute(
        path: RouterNames.forgotPassword,
        builder: (c, s) => ForgotPasswordScreen(
          initialIdentifier: s.extra is PasswordResetArgs
              ? (s.extra! as PasswordResetArgs).identifier
              : '',
        ),
      ),
      GoRoute(
        path: RouterNames.verifyOtp,
        redirect: _needsResetArgs,
        builder: (c, s) => VerifyOtpScreen(
          identifier: (s.extra! as PasswordResetArgs).identifier,
        ),
      ),
      GoRoute(
        path: RouterNames.resetPassword,
        redirect: _needsResetArgs,
        builder: (c, s) =>
            ResetPasswordScreen(args: s.extra! as PasswordResetArgs),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            MetaLeadShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: RouterNames.metaLeadDashboard,
            pageBuilder: (c, s) => _page(s, const MetaLeadDashboardScreen()),
          ),
          GoRoute(
            path: RouterNames.metaLeads,
            pageBuilder: (c, s) => _page(s, const AllLeadsScreen()),
          ),
          GoRoute(
            path: RouterNames.metaLeadDetails,
            pageBuilder: (c, s) => _page(
              s,
              LeadDetailsScreen(
                key: ValueKey(s.pathParameters['leadId']),
                leadId: s.pathParameters['leadId']!,
              ),
            ),
          ),
          GoRoute(
            path: RouterNames.metaLeadDemoSchedule,
            pageBuilder: (c, s) => _page(s, const DemoScheduleScreen()),
          ),
          GoRoute(
            path: RouterNames.metaLeadFollowUps,
            pageBuilder: (c, s) => _page(s, const FollowUpHistoryScreen()),
          ),
        ],
      ),
    ],
  );
}
