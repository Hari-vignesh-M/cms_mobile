import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:cms/common_widgets/widgets/common_app_bar.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/ui/meta_lead/widgets/slide_menu.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_bottom_nav.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_mobile_header.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_mobile_menu.dart';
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
    if (location.startsWith('${RouterNames.customers}/')) {
      if (location == RouterNames.customerNew) return 'New Customer';
      if (location.contains('/convert/')) return 'Convert to Customer';
      return location.endsWith('/edit') ? 'Edit Customer' : 'Customer Details';
    }
    if (location == RouterNames.inboxBoard) return 'Inbox Board';
    if (location == RouterNames.leadNew) return 'New Lead';
    if (location.startsWith('${RouterNames.metaLeads}/') &&
        location.endsWith('/edit')) {
      return 'Edit Lead';
    }
    for (final item in allMetaLeadMenu) {
      if (item.isActive(location)) {
        return location.startsWith('${item.route}/')
            ? 'Lead Details'
            : item.label;
      }
    }
    return 'Meta Lead Management';
  }

  String get _pageSubtitle {
    if (location.startsWith('${RouterNames.customers}/')) {
      return 'Profile, products and discussion';
    }
    if (location.startsWith('${RouterNames.metaLeads}/')) {
      return 'Contact, demos and follow-ups';
    }
    return switch (location) {
      RouterNames.leadInbox => 'New leads from Meta ads',
      RouterNames.inboxBoard => 'Meta ad leads by stage',
      RouterNames.metaLeads => 'Search, filter and manage every lead',
      RouterNames.customers => 'Customers converted from leads',
      RouterNames.metaLeadFollowUps =>
        'Leads and customers due for a follow-up',
      _ => 'Meta Lead Management',
    };
  }

  static DateTime? _lastBack;

  /// Back goes to the home screen first; on home, press twice to leave.
  void _onBack(BuildContext context) {
    if (location != RouterNames.metaLeadDashboard) {
      context.go(RouterNames.metaLeadDashboard);
      return;
    }
    final now = DateTime.now();
    if (_lastBack != null &&
        now.difference(_lastBack!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    AppToast.info(context, 'Press again to close app');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _onBack(context);
    },
    child: _frame(context),
  );

  Widget _frame(BuildContext context) {
    context.read<AccessViewModel>().ensureLoaded();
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

    return _MobileShell(
      location: location,
      title: _pageTitle,
      subtitle: _pageSubtitle,
      child: child,
    );
  }
}

/// Phone frame: gradient app bar over a rounded sheet, floating bottom nav,
/// and the sliding side menu on top.
class _MobileShell extends StatefulWidget {
  const _MobileShell({
    required this.location,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String location;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  State<_MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends State<_MobileShell>
    with SingleTickerProviderStateMixin {
  late final SlideMenuController _menu = SlideMenuController(this);

  @override
  void initState() {
    super.initState();
    // Ask for call-log access up front so call tracking works from the start.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) promptCallLogPermission(context);
    });
  }

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final menuWidth = (MediaQuery.sizeOf(context).width * 0.74).clamp(
      250.0,
      310.0,
    );
    return AnimatedBuilder(
      animation: _menu.animation,
      // Back closes an open menu instead of leaving the screen.
      builder: (context, child) => PopScope(
        canPop: !_menu.isOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _menu.close();
        },
        child: child!,
      ),
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: AppColorData.pageBg,
            body: Column(
              children: [
                MetaLeadMobileHeader(
                  title: widget.title,
                  subtitle: widget.subtitle,
                  isDashboard: location == RouterNames.metaLeadDashboard,
                  showBack:
                      location.startsWith('${RouterNames.metaLeads}/') ||
                      location.startsWith('${RouterNames.customers}/'),
                  backRoute: location.startsWith('${RouterNames.customers}/')
                      ? RouterNames.customers
                      : RouterNames.metaLeads,
                  onMenu: _menu.open,
                ),
                Expanded(
                  child: CommonAppBarBackdrop(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: true,
                      child: widget.child,
                    ),
                  ),
                ),
                // Sits below the page (not over it) so the last list item is
                // never hidden behind the bar.
                if (View.of(context).viewInsets.bottom == 0)
                  ColoredBox(
                    color: AppColorData.pageBg,
                    child: MetaLeadBottomNav(location: location),
                  ),
              ],
            ),
          ),
          SlideMenu(
            controller: _menu,
            width: menuWidth,
            child: MetaLeadMobileMenu(location: location, onClose: _menu.close),
          ),
        ],
      ),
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
