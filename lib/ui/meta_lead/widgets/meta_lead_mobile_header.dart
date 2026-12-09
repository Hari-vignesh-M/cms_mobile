import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/constants/app_constant.dart';

/// Phone app bar (Figma): royal blue, glass menu/back + bell buttons.
/// The dashboard variant adds a greeting and the 3D character; other pages
/// show a title with a one-line subtitle.
class MetaLeadMobileHeader extends StatelessWidget {
  const MetaLeadMobileHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isDashboard,
    required this.showBack,
  });

  final String title;
  final String subtitle;
  final bool isDashboard;
  final bool showBack;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: MobileUi.blue,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: isDashboard ? 92 : 68,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              if (isDashboard)
                // Only the head and shoulders show: the Stack clips the rest.
                Positioned(
                  right: 46,
                  top: 6,
                  child: Image.asset(
                    'assets/images/header_person.png',
                    height: 160,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                child: Row(
                  children: [
                    showBack
                        ? _GlassButton(
                            onTap: () => context.go(RouterNames.metaLeads),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          )
                        : Builder(
                            builder: (ctx) => InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Scaffold.of(ctx).openDrawer(),
                              child: Image.asset(
                                'assets/images/glass_menu.png',
                                width: 38,
                                height: 38,
                              ),
                            ),
                          ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: isDashboard ? 84 : 0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDashboard
                                  ? '$_greeting, ${AppConstant.currentUser}'
                                  : title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: isDashboard ? 11 : 16,
                                weight: isDashboard
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: isDashboard
                                    ? Colors.white.withValues(alpha: 0.9)
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              isDashboard ? 'Meta Lead Management' : subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: isDashboard ? 16 : 10.5,
                                weight: isDashboard
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isDashboard
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => context.go(RouterNames.metaLeadFollowUps),
                      child: Tooltip(
                        message: 'Follow-ups',
                        child: Image.asset(
                          'assets/images/glass_notification.png',
                          width: 38,
                          height: 38,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    customBorder: const CircleBorder(),
    onTap: onTap,
    child: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.16),
      ),
      child: child,
    ),
  );
}
