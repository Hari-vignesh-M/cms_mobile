import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';

/// Page title + subtitle with action buttons that wrap on small screens.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Phones show the page title in the blue app bar, so only the subtitle
    // and the actions stay here.
    if (MediaQuery.sizeOf(context).width < 700 && leading == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle != null) Text(subtitle!, style: text.bodySmall),
          if (subtitle != null && actions.isNotEmpty) const SizedBox(height: 8),
          if (actions.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      );
    }
    final titleBlock = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: text.headlineMedium?.copyWith(
                  color: AppColorData.primary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: text.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (actions.isEmpty) return titleBlock;
        final actionWrap = Wrap(spacing: 10, runSpacing: 10, children: actions);
        if (c.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 14), actionWrap],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 16),
            actionWrap,
          ],
        );
      },
    );
  }
}
