import 'package:flutter/material.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_bottom_nav.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_mobile_header.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_sidebar.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// App frame: fixed sidebar on wide screens; on phones a blue app bar with a
/// rounded white sheet and a floating bottom navigation pill.
class MetaLeadShell extends StatelessWidget {
  const MetaLeadShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const double sidebarBreakpoint = 900;
  static const double sidebarWidth = 272;

  String get _pageTitle {
    for (final item in metaLeadMenu) {
      if (item.isActive(location)) {
        return location.startsWith('${item.route}/')
            ? 'Lead Details'
            : item.label;
      }
    }
    return 'Meta Lead Management';
  }

  String get _pageSubtitle {
    if (location.startsWith('${RouterNames.metaLeads}/')) {
      return 'Contact, demos and follow-ups';
    }
    return switch (location) {
      RouterNames.metaLeads => 'Search, filter and manage every lead',
      RouterNames.metaLeadDemoSchedule =>
        'Upcoming and completed product demos',
      RouterNames.metaLeadFollowUps => 'Track every follow-up across leads',
      _ => 'Meta Lead Management',
    };
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= sidebarBreakpoint;

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: sidebarWidth,
              child: MetaLeadSidebar(location: location),
            ),
            const VerticalDivider(width: 1, color: AppColorData.border),
            Expanded(
              child: Column(
                children: [
                  _TopBar(title: _pageTitle),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColorData.pageBg,
      drawer: Drawer(
        width: sidebarWidth,
        backgroundColor: Colors.white,
        child: Builder(
          builder: (ctx) => MetaLeadSidebar(
            location: location,
            onNavigate: () => Navigator.of(ctx).maybePop(),
          ),
        ),
      ),
      body: Column(
        children: [
          MetaLeadMobileHeader(
            title: _pageTitle,
            subtitle: _pageSubtitle,
            isDashboard: location == RouterNames.metaLeadDashboard,
            showBack: location.startsWith('${RouterNames.metaLeads}/'),
          ),
          // Blue behind the rounded top corners gives the "sheet over the
          // app bar" look from the design.
          Expanded(
            child: ColoredBox(
              color: MobileUi.blue,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: ColoredBox(color: AppColorData.pageBg, child: child),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MetaLeadBottomNav(location: location),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColorData.border)),
      ),
      child: Row(
        children: [
          Text(
            'Meta Lead Management',
            style: AppTextTheme.style(size: 12.5, color: AppColorData.textHint),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColorData.textHint,
            ),
          ),
          Text(
            title,
            style: AppTextTheme.style(
              size: 13,
              weight: FontWeight.w700,
              color: AppColorData.primary,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColorData.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 8, color: AppColorData.success),
                const SizedBox(width: 8),
                Text(
                  'Meta Lead Ads connected',
                  style: AppTextTheme.style(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: AppColorData.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
