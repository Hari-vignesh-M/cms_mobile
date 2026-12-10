import 'package:flutter/material.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/utils/components/color/app_color.dart';

class MetaLeadMenuItem {
  const MetaLeadMenuItem(
    this.label,
    this.icon,
    this.route, {
    required this.color,
    required this.shortLabel,
    required this.outlineIcon,
    this.description = '',
  });
  final String label;

  /// One-line hint under the label in the phone menu.
  final String description;

  /// Short text for the mobile bottom bar.
  final String shortLabel;
  final IconData icon;
  final IconData outlineIcon;
  final String route;

  /// Section accent (bottom bar indicator, header tint).
  final Color color;

  /// The lead details screen lives under All Leads, so it keeps that item lit.
  bool isActive(String location) =>
      location == route ||
      (route == RouterNames.metaLeads &&
          location.startsWith('${RouterNames.metaLeads}/'));
}

/// Sub-menu of "Meta Lead Management": sidebar on wide screens, bottom bar on mobile.
const List<MetaLeadMenuItem> metaLeadMenu = [
  MetaLeadMenuItem(
    'Dashboard',
    Icons.dashboard_rounded,
    RouterNames.metaLeadDashboard,
    color: AppGradients.dashboard,
    shortLabel: 'Home',
    description: 'Overview and key numbers',
    outlineIcon: Icons.dashboard_outlined,
  ),
  MetaLeadMenuItem(
    'All Leads',
    Icons.people_alt_rounded,
    RouterNames.metaLeads,
    color: AppGradients.leads,
    shortLabel: 'Leads',
    description: 'Search and manage leads',
    outlineIcon: Icons.people_alt_outlined,
  ),
  MetaLeadMenuItem(
    'Demo Schedule',
    Icons.event_available_rounded,
    RouterNames.metaLeadDemoSchedule,
    color: AppGradients.demos,
    shortLabel: 'Demos',
    description: 'Upcoming and past demos',
    outlineIcon: Icons.event_available_outlined,
  ),
  MetaLeadMenuItem(
    'Follow-up History',
    Icons.history_rounded,
    RouterNames.metaLeadFollowUps,
    color: AppGradients.followUps,
    shortLabel: 'Follow-ups',
    description: 'Every follow-up in one place',
    outlineIcon: Icons.history_toggle_off_rounded,
  ),
];
