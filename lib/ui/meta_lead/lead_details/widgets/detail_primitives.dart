import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Icon + label + value row used in the information cards.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
    this.onTap,
    this.color = AppColorData.primary,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppGradients.fill(color),
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(Icons.arrow_outward_rounded, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: AppTextTheme.style(
              size: 11,
              weight: FontWeight.w600,
              color: AppColorData.textHint,
            ),
          ),
          const SizedBox(height: 3),
          valueWidget ??
              Text(
                (value == null || value!.isEmpty) ? '—' : value!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 13,
                  weight: FontWeight.w800,
                  color: onTap != null ? color : AppColorData.textPrimary,
                ),
              ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: content,
    );
  }
}

/// Lays [children] out in 1 or 2 columns depending on the available width.
class InfoGrid extends StatelessWidget {
  const InfoGrid({
    super.key,
    required this.children,
    this.minColumnWidth = 150,
  });

  final List<Widget> children;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= minColumnWidth * 2 ? 2 : 1;
        const gap = 10.0;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: 10,
          children: [for (final ch in children) SizedBox(width: w, child: ch)],
        );
      },
    );
  }
}

/// One entry in a vertical timeline.
class TimelineTile extends StatelessWidget {
  const TimelineTile({
    super.key,
    required this.color,
    required this.child,
    this.icon,
    this.isLast = false,
  });

  final Color color;
  final IconData? icon;
  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 1.6),
                  ),
                  child: Icon(
                    icon ?? Icons.circle,
                    size: icon == null ? 7 : 13,
                    color: color,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: AppColorData.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small grey caption (by whom / when).
class MetaCaption extends StatelessWidget {
  const MetaCaption(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextTheme.style(size: 11, color: AppColorData.textHint),
  );
}
