import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/session_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Phone menu screen (drawer): back button, profile block, a grouped list of
/// menu rows with tinted icon circles and chevrons, and a pill Logout button.
class MetaLeadMobileMenu extends StatelessWidget {
  const MetaLeadMobileMenu({
    super.key,
    required this.location,
    required this.onClose,
  });

  final String location;
  final VoidCallback onClose;

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to use the app.',
      confirmLabel: 'Log out',
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (ok && context.mounted) {
      // No authentication yet: nothing to clear. Wire this to the auth
      // service when login is added.
      AppToast.show(context, 'Logout will work once login is connected.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- top bar: round back button + title --------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                InkWell(
                  onTap: onClose,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColorData.border),
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Menu',
                  style: AppTextTheme.style(
                    size: 17,
                    weight: FontWeight.w800,
                    color: AppColorData.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          // ---- profile card (highlighted) ----------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppGradients.appBar,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColorData.primary.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Soft decorative circles, like the app bar art.
                  Positioned(
                    right: -26,
                    top: -30,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: InitialsAvatar(name: session.userName, size: 56),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextTheme.style(
                                size: 17,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    session.role,
                                    style: AppTextTheme.style(
                                      size: 11.5,
                                      weight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '@${session.username}',
                              style: AppTextTheme.style(
                                size: 11.5,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // ---- grouped menu ----------------------------------------------
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
              children: [
                Text(
                  'Meta Lead Management',
                  style: AppTextTheme.style(
                    size: 17,
                    weight: FontWeight.w800,
                    color: AppColorData.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6F8),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < metaLeadMenu.length; i++) ...[
                        _MenuRow(
                          item: metaLeadMenu[i],
                          selected: metaLeadMenu[i].isActive(location),
                          onTap: () {
                            onClose();
                            context.go(metaLeadMenu[i].route);
                          },
                        ),
                        if (i != metaLeadMenu.length - 1)
                          const Divider(height: 1, color: AppColorData.border),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // ---- logout ------------------------------------------------------
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Material(
              color: Colors.transparent,
              child: Ink(
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppGradients.fill(AppColorData.danger),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorData.danger.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => _logout(context),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.logout_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: AppTextTheme.style(
                            size: 15,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final MetaLeadMenuItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? AppGradients.fill(item.color) : null,
                color: selected ? null : item.color.withValues(alpha: 0.14),
              ),
              child: Icon(
                item.icon,
                size: 19,
                color: selected ? Colors.white : item.color,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.label,
                style: AppTextTheme.style(
                  size: 14.5,
                  weight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: AppColorData.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: selected ? item.color : AppColorData.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
