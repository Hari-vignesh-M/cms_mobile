import 'package:flutter/material.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_ui.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Stage counters (New · Assigned · Contacted · Converted · Not Interested)
/// that double as stage selectors, plus the conversion rate.
/// [selected] null means "All" (list only).
class InboxStageStrip extends StatelessWidget {
  const InboxStageStrip({
    super.key,
    required this.summary,
    required this.selected,
    required this.onSelected,
    this.showAll = false,
  });

  final InboxSummary summary;
  final InboxStatus? selected;
  final ValueChanged<InboxStatus?> onSelected;

  /// Adds a leading "All" chip (list); the board always has a stage selected.
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          if (showAll)
            _Chip(
              label: 'All',
              count: summary.total,
              color: AppColorData.primary,
              selected: selected == null,
              onTap: () => onSelected(null),
            ),
          for (final s in InboxStatus.values)
            _Chip(
              label: s.label,
              count: summary.countFor(s),
              color: inboxStatusColor(s),
              selected: selected == s,
              onTap: () => onSelected(s),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Semantics(
      button: true,
      selected: selected,
      label: '$label, $count',
      child: Material(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 84),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? color : AppColorData.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: AppTextTheme.style(
                    size: 18,
                    weight: FontWeight.w800,
                    color: selected ? Colors.white : color,
                  ),
                ),
                Text(
                  label,
                  style: AppTextTheme.style(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: selected ? Colors.white : AppColorData.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// One-line "Conversion rate 12.5% · 3 converted of 24" under the strip.
class InboxConversionLine extends StatelessWidget {
  const InboxConversionLine(this.summary, {super.key});
  final InboxSummary summary;

  @override
  Widget build(BuildContext context) {
    final rate = summary.conversionRate;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: Row(
        children: [
          const Icon(
            Icons.trending_up_rounded,
            size: 16,
            color: AppColorData.success,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              rate == null
                  ? 'Conversion rate: not enough leads yet'
                  : 'Conversion rate ${rate.toStringAsFixed(rate % 1 == 0 ? 0 : 1)}% · '
                        '${summary.converted} of ${summary.total} converted',
              style: AppTextTheme.style(
                size: 12,
                color: AppColorData.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
