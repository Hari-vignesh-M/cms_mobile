class RouterNames {
  RouterNames._();

  static const String root = '/';

  // Meta Lead Management
  static const String metaLeadDashboard = '/meta-leads/dashboard';
  static const String metaLeads = '/meta-leads/all-leads';
  static const String metaLeadDetails = '/meta-leads/all-leads/:leadId';
  static const String metaLeadDemoSchedule = '/meta-leads/demo-schedule';
  static const String metaLeadFollowUps = '/meta-leads/follow-ups';

  /// Concrete path for one lead's detail screen.
  static String leadDetailsPath(String leadId) =>
      '/meta-leads/all-leads/$leadId';
}
