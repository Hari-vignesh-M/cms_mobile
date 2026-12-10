import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/common_widgets/widgets/common_app_bar.dart';
import 'package:cms/routes/router_name.dart';

/// Meta Lead phone header: a [CommonAppBar] wired with this module's menu /
/// back and follow-up buttons. The dashboard variant adds a greeting and the
/// 3D character; other pages show a title with a one-line subtitle.
class MetaLeadMobileHeader extends StatelessWidget {
  const MetaLeadMobileHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isDashboard,
    required this.showBack,
    this.onMenu,
  });

  final String title;
  final String subtitle;
  final bool isDashboard;
  final bool showBack;

  /// Opens the side menu.
  final VoidCallback? onMenu;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return CommonAppBar(
      hero: isDashboard,
      eyebrow: isDashboard
          ? '$_greeting, ${context.watch<SessionViewModel>().userName}'
          : null,
      title: isDashboard ? 'Meta Lead Management' : title,
      subtitle: isDashboard ? null : subtitle,
      art: isDashboard
          // Only the head and shoulders show: the bar clips the rest.
          ? Image.asset(
              'assets/images/header_person.png',
              height: 160,
              fit: BoxFit.fitHeight,
            )
          : null,
      leading: showBack
          ? CommonAppBarButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => context.go(RouterNames.metaLeads),
            )
          : CommonAppBarButton(
              icon: Icons.menu_rounded,
              onTap: onMenu ?? () {},
            ),
      actions: [
        CommonAppBarButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Follow-ups',
          onTap: () => context.go(RouterNames.metaLeadFollowUps),
        ),
      ],
    );
  }
}
