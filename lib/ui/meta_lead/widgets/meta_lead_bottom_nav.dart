import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Phone bottom navigation (Figma): a floating white pill. Idle tabs are grey
/// outline icons; the selected tab is a teal gradient pill with a white icon + label.
class MetaLeadBottomNav extends StatelessWidget {
  const MetaLeadBottomNav({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 22),
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final item in visibleMenu(context, metaLeadMenu))
                Flexible(
                  flex: item.isActive(location) ? 3 : 2,
                  child: _NavTab(
                    item: item,
                    selected: item.isActive(location),
                    onTap: () => context.go(item.route),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final MetaLeadMenuItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          curve: Curves.easeOutCubic,
          height: 54,
          padding: EdgeInsets.symmetric(horizontal: selected ? 12 : 6),
          decoration: BoxDecoration(
            gradient: selected ? AppGradients.primary : null,
            borderRadius: BorderRadius.circular(27),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: MobileUi.blue.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : const [],
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.icon : item.outlineIcon,
                  size: 26,
                  color: selected ? Colors.white : MobileUi.idleIcon,
                ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.shortLabel,
                        // A fixed-width bar: keep the label from growing past it.
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.1),
                        style: AppTextTheme.style(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
