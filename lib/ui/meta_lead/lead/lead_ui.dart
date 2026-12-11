import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Hot / Warm / Cold colouring (falls back to neutral for other stages).
Color leadStageColor(String? stage) => switch ((stage ?? '').toLowerCase()) {
  'hot' => AppColorData.danger,
  'warm' => AppColorData.warning,
  'cold' => AppColorData.info,
  _ => AppColorData.textSecondary,
};

class LeadStageBadge extends StatelessWidget {
  const LeadStageBadge(this.stage, {super.key});
  final String? stage;

  @override
  Widget build(BuildContext context) => StatusBadge(
    label: stage ?? 'No stage',
    color: leadStageColor(stage),
    dense: true,
  );
}

/// "Today" / "Tomorrow" / "25 Nov 2026" / "Overdue · 25 Nov".
({String text, Color color}) followUpChip(DateTime? date, {DateTime? now}) {
  if (date == null) {
    return (text: 'No follow-up', color: AppColorData.textHint);
  }
  final today = AppFormat.dayStart(now ?? DateTime.now());
  final day = AppFormat.dayStart(date);
  final diff = day.difference(today).inDays;
  if (diff < 0) {
    return (
      text: 'Overdue · ${AppFormat.date(date)}',
      color: AppColorData.danger,
    );
  }
  if (diff == 0) return (text: 'Today', color: AppColorData.warning);
  if (diff == 1) return (text: 'Tomorrow', color: AppColorData.info);
  return (text: AppFormat.date(date), color: AppColorData.success);
}

/// Label above a value, used by the detail screen.
class LeadInfoRow extends StatelessWidget {
  const LeadInfoRow(this.label, this.value, {super.key});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: AppTextTheme.style(
                size: 12.5,
                color: AppColorData.textHint,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value!,
              style: AppTextTheme.style(
                size: 13.5,
                weight: FontWeight.w600,
                color: AppColorData.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
