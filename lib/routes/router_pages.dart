import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/dashboard/meta_lead_dashboard_screen.dart';
import 'package:cms/ui/meta_lead/demo_schedule/demo_schedule_screen.dart';
import 'package:cms/ui/meta_lead/follow_up_history/follow_up_history_screen.dart';
import 'package:cms/ui/meta_lead/lead_details/lead_details_screen.dart';
import 'package:cms/ui/meta_lead/leads/all_leads_screen.dart';
import 'package:cms/ui/meta_lead/meta_lead_shell.dart';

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

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouterNames.metaLeadDashboard,
    routes: [
      GoRoute(
        path: RouterNames.root,
        redirect: (_, _) => RouterNames.metaLeadDashboard,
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
