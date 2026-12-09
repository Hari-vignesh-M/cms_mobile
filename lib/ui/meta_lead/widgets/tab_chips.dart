import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

class TabChipItem {
  const TabChipItem(
    this.label,
    this.count, {
    this.color = AppColorData.primary,
  });
  final String label;
  final int count;
  final Color color;
}

/// Pill tabs with a count badge (Upcoming 8 · Completed 12 …).
class TabChips extends StatelessWidget {
  const TabChips({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<TabChipItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < items.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: selected == i
                    ? AppGradients.fill(items[i].color)
                    : null,
                color: selected == i ? null : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected == i ? items[i].color : AppColorData.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    items[i].label,
                    style: AppTextTheme.style(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: selected == i
                          ? Colors.white
                          : AppColorData.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: selected == i
                          ? Colors.white.withValues(alpha: 0.25)
                          : items[i].color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${items[i].count}',
                      style: AppTextTheme.style(
                        size: 11,
                        weight: FontWeight.w800,
                        color: selected == i ? Colors.white : items[i].color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Search box used above the demo / follow-up lists.
class ListSearchField extends StatelessWidget {
  const ListSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.width = 320,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 700;
    return SizedBox(
      width: phone ? double.infinity : width,
      height: 44,
      child: TextField(
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
