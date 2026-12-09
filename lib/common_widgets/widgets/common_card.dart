import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';

/// White rounded card with a soft shadow – the base surface of the module.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color = Colors.white,
    this.borderColor = AppColorData.border,
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: shape,
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: AppColorData.shadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Card with a title row (and optional trailing action) above its content.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.trailing,
    this.subtitle,
    this.padding,
    this.accent,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;

  /// Defaults to 14 on phones and 20 elsewhere.
  final EdgeInsetsGeometry? padding;

  /// Colour of the icon tile (defaults to the brand colour). Give each card
  /// on a screen its own accent so the page is not one flat colour.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phone = MediaQuery.sizeOf(context).width < 700;
    return AppCard(
      padding: padding ?? EdgeInsets.all(phone ? 14 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppGradients.fill(accent ?? AppColorData.primary),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleLarge?.copyWith(
                        color: AppColorData.textPrimary,
                      ),
                    ),
                    if (subtitle case final s?) Text(s, style: text.bodySmall),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          SizedBox(height: phone ? 12 : 16),
          child,
        ],
      ),
    );
  }
}
