import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/constants/app_constant.dart';

/// Left navigation. Shows the "Meta Lead Management" group with its four
/// sub-menu items; the active item is filled with the primary colour.
class MetaLeadSidebar extends StatefulWidget {
  const MetaLeadSidebar({super.key, required this.location, this.onNavigate});

  final String location;

  /// Called after navigating (used to close the mobile drawer).
  final VoidCallback? onNavigate;

  @override
  State<MetaLeadSidebar> createState() => _MetaLeadSidebarState();
}

class _MetaLeadSidebarState extends State<MetaLeadSidebar> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final groupActive = allMetaLeadMenu.any((m) => m.isActive(widget.location));
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _brand(),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 20, 14, 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 10),
                    child: Text(
                      'MAIN MENU',
                      style: AppTextTheme.style(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ),
                  _GroupHeader(
                    label: 'Meta Lead Management',
                    icon: Icons.campaign_rounded,
                    active: groupActive,
                    expanded: _expanded,
                    onTap: () => setState(() => _expanded = !_expanded),
                  ),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: _expanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.only(top: 6, left: 10),
                      child: Container(
                        padding: const EdgeInsets.only(left: 8),
                        decoration: const BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: AppColorData.border,
                              width: 1.5,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            for (final item in visibleMenu(
                              context,
                              allMetaLeadMenu,
                            ))
                              _SubItem(
                                item: item,
                                active: item.isActive(widget.location),
                                onTap: () {
                                  context.go(item.route);
                                  widget.onNavigate?.call();
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    secondChild: const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _userCard(context),
          ],
        ),
      ),
    );
  }

  Widget _brand() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [AppColorData.primary, AppColorData.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Text(
            'C',
            style: AppTextTheme.style(
              size: 20,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstant.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 18,
                  weight: FontWeight.w800,
                  color: AppColorData.primary,
                ),
              ),
              Text(
                'Management Suite',
                style: AppTextTheme.style(
                  size: 10.5,
                  color: AppColorData.textHint,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _userCard(BuildContext context) => Padding(
    padding: const EdgeInsets.all(14),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColorData.pageBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColorData.primary,
            child: Text(
              context.watch<SessionViewModel>().initials,
              style: AppTextTheme.style(
                size: 12,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.watch<SessionViewModel>().userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 12.5,
                    weight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Administrator',
                  style: AppTextTheme.style(
                    size: 11,
                    color: AppColorData.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.icon,
    required this.active,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColorData.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColorData.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextTheme.style(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AppColorData.primary,
                ),
              ),
            ),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColorData.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  const _SubItem({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final MetaLeadMenuItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? AppColorData.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          hoverColor: AppColorData.primarySoft,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 18,
                  color: active ? Colors.white : AppColorData.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTextTheme.style(
                      size: 12.5,
                      weight: active ? FontWeight.w700 : FontWeight.w600,
                      color: active ? Colors.white : AppColorData.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
