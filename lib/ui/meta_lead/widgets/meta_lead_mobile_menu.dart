import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/widgets/meta_lead_menu.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/constants/app_constant.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';

/// Phone side menu: app brand + close button, the signed-in user's card,
/// the module's pages (label + one-line hint, current page highlighted),
/// and a quiet Log out row with the app version.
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
    if (!ok || !context.mounted) return;
    onClose();
    await context.read<SessionViewModel>().signOut();
    if (!context.mounted) return;
    context.go(RouterNames.login);
    AppToast.success(context, 'You have been logged out.');
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Brand(onClose: onClose),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _ProfileCard(
              name: session.userName,
              role: session.role,
              username: session.username,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 22, 12, 12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 10),
                  child: Text(
                    'SALES  ›  CRM',
                    style: AppTextTheme.style(
                      size: 11,
                      weight: FontWeight.w800,
                      color: AppColorData.textHint,
                    ).copyWith(letterSpacing: 0.9),
                  ),
                ),
                for (final item in visibleMenu(context, allMetaLeadMenu))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _MenuRow(
                      item: item,
                      selected: item.isActive(location),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onClose();
                        context.go(item.route);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColorData.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: _LogoutRow(onTap: () => _logout(context)),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              '${AppConstant.appName} · v${AppConstant.appVersion}',
              textAlign: TextAlign.center,
              style: AppTextTheme.style(size: 11, color: AppColorData.textHint),
            ),
          ),
        ],
      ),
    );
  }
}

/// App logo + name, and a close button.
class _Brand extends StatelessWidget {
  const _Brand({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 10, 0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColorData.border),
            ),
            child: Image.asset(
              'assets/images/APP_LOGO.png',
              fit: BoxFit.contain,
              semanticLabel: AppConstant.appName,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstant.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(size: 15, weight: FontWeight.w800),
                ),
                Text(
                  'Customer Management System',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 11,
                    color: AppColorData.textHint,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close menu',
            onPressed: onClose,
            icon: const Icon(
              Icons.close_rounded,
              color: AppColorData.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.role,
    required this.username,
  });

  final String name;
  final String role;
  final String username;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColorData.primary.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Soft rings, clipped to the card.
            Positioned(
              right: -40,
              top: -50,
              child: _Ring(size: 140, alpha: 0.12),
            ),
            Positioned(
              right: 30,
              bottom: -60,
              child: _Ring(size: 110, alpha: 0.08),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: InitialsAvatar(name: name, size: 50),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 16,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@$username',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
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
                              Flexible(
                                child: Text(
                                  role,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.style(
                                    size: 11.5,
                                    weight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.alpha});
  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: alpha),
        width: 18,
      ),
    ),
  );
}

/// One page in the menu. The current page gets a tinted background, a
/// filled icon and a dot instead of the chevron.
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
    final c = item.color;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: selected ? AppGradients.fill(c) : null,
                    color: selected ? null : c.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    selected ? item.icon : item.outlineIcon,
                    size: 21,
                    color: selected ? Colors.white : c,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 14.5,
                          weight: selected ? FontWeight.w800 : FontWeight.w700,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          item.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 11.5,
                            color: AppColorData.textHint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                selected
                    ? Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                        ),
                      )
                    : const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: AppColorData.textHint,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft red row: clearly destructive but not the loudest thing on screen.
class _LogoutRow extends StatelessWidget {
  const _LogoutRow({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorData.danger.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColorData.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  size: 20,
                  color: AppColorData.danger,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Log out',
                  style: AppTextTheme.style(
                    size: 14.5,
                    weight: FontWeight.w800,
                    color: AppColorData.danger,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColorData.danger,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
