import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/ui/meta_lead/home/home_screen.dart';
import 'package:cms/ui/auth/forgot_password_screen.dart';
import 'package:cms/ui/auth/login_screen.dart';
import 'package:cms/ui/auth/reset_password_screen.dart';
import 'package:cms/ui/auth/verify_otp_screen.dart';
import 'package:cms/ui/meta_lead/lead_inbox/lead_inbox_board_screen.dart';
import 'package:cms/ui/meta_lead/follow_ups/follow_ups_screen.dart';
import 'package:cms/ui/meta_lead/lead/lead_detail_screen.dart';
import 'package:cms/ui/meta_lead/lead/lead_form_screen.dart';
import 'package:cms/ui/meta_lead/lead/lead_list_screen.dart';
import 'package:cms/ui/meta_lead/customers/customer_detail_screen.dart';
import 'package:cms/ui/meta_lead/customers/customer_form_screen.dart';
import 'package:cms/ui/meta_lead/customers/customers_screen.dart';
import 'package:cms/ui/meta_lead/dashboard/crm_dashboard_screen.dart';
import 'package:cms/ui/meta_lead/lead_inbox/lead_inbox_screen.dart';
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
    refreshListenable: _SessionRefresh(),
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
            // To go back to the old home, put LeadInboxBoardScreen here.
            pageBuilder: (c, s) => _page(s, const HomeScreen()),
          ),
          GoRoute(
            path: RouterNames.inboxBoard,
            pageBuilder: (c, s) => _page(s, const LeadInboxBoardScreen()),
          ),
          GoRoute(
            path: RouterNames.leadInbox,
            pageBuilder: (c, s) => _page(s, const LeadInboxScreen()),
          ),
          GoRoute(
            path: RouterNames.crmDashboard,
            pageBuilder: (c, s) => _page(s, const CrmDashboardScreen()),
          ),
          GoRoute(
            path: RouterNames.customers,
            pageBuilder: (c, s) => _page(s, const CustomersScreen()),
          ),
          GoRoute(
            path: RouterNames.customerNew,
            pageBuilder: (c, s) =>
                _page(s, const CustomerFormScreen(key: ValueKey('cnew'))),
          ),
          GoRoute(
            path: '${RouterNames.customers}/convert/:leadId',
            pageBuilder: (c, s) => _page(
              s,
              CustomerFormScreen(
                key: ValueKey('convert-${s.pathParameters['leadId']}'),
                leadId: int.tryParse(s.pathParameters['leadId'] ?? ''),
              ),
            ),
          ),
          GoRoute(
            path: '${RouterNames.customers}/:customerId/edit',
            pageBuilder: (c, s) => _page(
              s,
              CustomerFormScreen(
                key: ValueKey('cedit-${s.pathParameters['customerId']}'),
                customerId: int.tryParse(s.pathParameters['customerId'] ?? ''),
              ),
            ),
          ),
          GoRoute(
            path: RouterNames.customerDetails,
            pageBuilder: (c, s) => _page(
              s,
              CustomerDetailScreen(
                key: ValueKey('cust-${s.pathParameters['customerId']}'),
                customerId:
                    int.tryParse(s.pathParameters['customerId'] ?? '') ?? 0,
              ),
            ),
          ),
          GoRoute(
            path: RouterNames.metaLeads,
            pageBuilder: (c, s) => _page(s, const LeadListScreen()),
          ),
          GoRoute(
            path: RouterNames.leadNew,
            pageBuilder: (c, s) => _page(s, const LeadFormScreen()),
          ),
          GoRoute(
            path: '${RouterNames.metaLeads}/:leadId/edit',
            pageBuilder: (c, s) => _page(
              s,
              LeadFormScreen(
                key: ValueKey('edit-${s.pathParameters['leadId']}'),
                leadId: int.tryParse(s.pathParameters['leadId'] ?? ''),
              ),
            ),
          ),
          GoRoute(
            path: RouterNames.metaLeadDetails,
            pageBuilder: (c, s) => _page(
              s,
              LeadDetailScreen(
                key: ValueKey(s.pathParameters['leadId']),
                leadId: int.tryParse(s.pathParameters['leadId'] ?? '') ?? 0,
              ),
            ),
          ),
          GoRoute(
            path: RouterNames.metaLeadFollowUps,
            pageBuilder: (c, s) => _page(s, const FollowUpsScreen()),
          ),
        ],
      ),
    ],
  );
}

/// Re-runs the route guard when the session ends (log out, expired token).
class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh() {
    if (locator.isRegistered<SessionService>()) {
      locator<SessionService>().addListener(notifyListeners);
    }
  }
}
