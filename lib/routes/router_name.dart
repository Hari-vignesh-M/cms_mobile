class RouterNames {
  RouterNames._();

  static const String root = '/';

  // Launch + authentication
  static const String splash = '/splash';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/forgot-password/verify-otp';
  static const String resetPassword = '/forgot-password/reset';

  /// Screens a signed-out user may open.
  static bool isAuthRoute(String path) =>
      path == login || path.startsWith(forgotPassword);

  // Meta Lead Management
  static const String metaLeadDashboard = '/meta-leads/dashboard';
  static const String metaLeads = '/meta-leads/all-leads';
  static const String metaLeadDetails = '/meta-leads/all-leads/:leadId';
  static const String metaLeadDemoSchedule = '/meta-leads/demo-schedule';
  static const String metaLeadFollowUps = '/meta-leads/follow-ups';

  /// Concrete path for one lead's detail screen.
  static String leadDetailsPath(String leadId) =>
      '/meta-leads/all-leads/$leadId';

  /// Home screen after login.
  static const String home = metaLeadDashboard;
}

/// Carried between the forgot-password screens via `GoRouter` `extra`.
class PasswordResetArgs {
  const PasswordResetArgs({required this.identifier, this.resetToken = ''});

  final String identifier;
  final String resetToken;
}
