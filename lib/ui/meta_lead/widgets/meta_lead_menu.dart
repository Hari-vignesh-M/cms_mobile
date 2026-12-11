import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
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
    this.accessKey,
  });
  final String label;

  /// One-line hint under the label in the phone menu.
  final String description;

  /// Short text for the mobile bottom bar.
  final String shortLabel;
  final IconData icon;
  final IconData outlineIcon;
  final String route;

  /// Role-access menu name (`GetMyAccess`); hidden when the role cannot read it.
  final String? accessKey;

  /// Section accent (bottom bar indicator, header tint).
  final Color color;

  /// The lead details screen lives under All Leads, so it keeps that item lit.
  bool isActive(String location) =>
      location == route || location.startsWith('$route/');
}

/// Sales > CRM sub-menu, in flow order:
/// Lead Inbox -> Lead -> Customer / Upcoming Follow-ups.
/// Drives the sidebar (wide), the 5-tab bottom bar and the side menu (phone).
/// "Sales Visit" and "Move to Lead" are intentionally not built.
const List<MetaLeadMenuItem> metaLeadMenu = [
  MetaLeadMenuItem(
    'Home',
    Icons.home_rounded,
    RouterNames.metaLeadDashboard,
    color: AppGradients.dashboard,
    shortLabel: 'Home',
    accessKey: 'Lead Inbox',
    description: 'Quick access and today',
    outlineIcon: Icons.home_outlined,
  ),
  MetaLeadMenuItem(
    'Lead Inbox',
    Icons.move_to_inbox_rounded,
    RouterNames.leadInbox,
    color: AppGradients.demos,
    shortLabel: 'Inbox',
    accessKey: 'Lead Inbox',
    description: 'New leads from Meta ads',
    outlineIcon: Icons.move_to_inbox_outlined,
  ),
  MetaLeadMenuItem(
    'Lead',
    Icons.people_alt_rounded,
    RouterNames.metaLeads,
    color: AppGradients.leads,
    shortLabel: 'Leads',
    accessKey: 'Lead',
    description: 'Search and manage leads',
    outlineIcon: Icons.people_alt_outlined,
  ),
  MetaLeadMenuItem(
    'Customer',
    Icons.business_center_rounded,
    RouterNames.customers,
    color: Color(0xFF16A34A),
    shortLabel: 'Customers',
    accessKey: 'Customer',
    description: 'Converted customers',
    outlineIcon: Icons.business_center_outlined,
  ),
  MetaLeadMenuItem(
    'Upcoming Follow-ups',
    Icons.event_repeat_rounded,
    RouterNames.metaLeadFollowUps,
    color: AppGradients.followUps,
    shortLabel: 'Follow-ups',
    accessKey: 'Upcoming Follow-ups',
    description: 'What to do next',
    outlineIcon: Icons.event_repeat_outlined,
  ),
];

/// Reached from the menu / sidebar only (the bottom bar keeps five tabs).
const List<MetaLeadMenuItem> metaLeadMoreMenu = [
  MetaLeadMenuItem(
    'Sales Dashboard',
    Icons.insights_rounded,
    RouterNames.crmDashboard,
    color: Color(0xFF7C3AED),
    shortLabel: 'Insights',
    accessKey: 'Sales Dashboard',
    description: 'Numbers, pipeline and team',
    outlineIcon: Icons.insights_outlined,
  ),
];

const List<MetaLeadMenuItem> allMetaLeadMenu = [
  ...metaLeadMenu,
  ...metaLeadMoreMenu,
];

/// [items] the signed-in role may open (everything until access has loaded).
List<MetaLeadMenuItem> visibleMenu(
  BuildContext context,
  List<MetaLeadMenuItem> items,
) {
  final a = context.watch<AccessViewModel>();
  return [
    for (final i in items)
      if (i.accessKey == null || a.canRead(i.accessKey!)) i,
  ];
}
