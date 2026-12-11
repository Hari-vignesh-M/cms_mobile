import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// The app's single top bar: brand linear-gradient background, a leading and
/// trailing action slot, and either a plain title (+ subtitle) or a "hero"
/// layout (small [eyebrow] line above a large title) with optional [art].
///
/// Pair it with [CommonAppBarBackdrop] when a rounded sheet overlaps the bar,
/// so the gradient continues seamlessly behind the sheet's corners.
class CommonAppBar extends StatelessWidget {
  const CommonAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.leading,
    this.actions = const [],
    this.art,
    this.hero = false,
  });

  final String title;
  final String? subtitle;

  /// Small line above [title] (e.g. a greeting). Used by the hero layout.
  final String? eyebrow;
  final Widget? leading;
  final List<Widget> actions;

  /// Decorative image anchored to the right (clipped to the bar).
  final Widget? art;

  /// Taller bar with a larger title; use for the home screen.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final top = eyebrow ?? (hero ? null : title);
    final main = eyebrow != null || hero ? title : (subtitle ?? '');

    // The bar has a fixed height: cap how far system text size can grow it.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.appBar),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: hero ? 100 : 68,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                if (art != null) Positioned(right: 46, top: 6, child: art!),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: art != null ? 84 : 0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (top != null)
                                Text(
                                  top,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.style(
                                    size: hero ? 15 : 16,
                                    weight: hero
                                        ? FontWeight.w600
                                        : FontWeight.w800,
                                    color: hero
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : Colors.white,
                                  ),
                                ),
                              if (main.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                Text(
                                  main,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.style(
                                    size: hero ? 20 : 10.5,
                                    weight: hero
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: hero
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                              if (hero && subtitle != null) ...[
                                const SizedBox(height: 1),
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.style(
                                    size: 12.5,
                                    weight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      for (final a in actions) a,
                    ],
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

/// Translucent rounded-square icon button for use on top of [CommonAppBar].
class CommonAppBarButton extends StatelessWidget {
  const CommonAppBarButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white.withValues(alpha: 0.18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Paints the app-bar gradient behind a rounded-top [child] so the corners
/// show the bar's colours instead of a flat fill.
class CommonAppBarBackdrop extends StatelessWidget {
  const CommonAppBarBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: AppGradients.appBar),
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: ColoredBox(color: AppColorData.pageBg, child: child),
    ),
  );
}
