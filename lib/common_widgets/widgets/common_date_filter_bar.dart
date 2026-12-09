import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Opens the Material range picker themed to the app.
Future<DateTimeRange?> pickDateRange(
  BuildContext context, {
  LeadDateRange? initial,
}) {
  final now = DateTime.now();
  return showDateRangePicker(
    context: context,
    firstDate: DateTime(now.year - 3),
    lastDate: DateTime(now.year + 1),
    initialDateRange: initial == null
        ? null
        : DateTimeRange(start: initial.start, end: initial.end),
    helpText: 'Select date range',
    saveText: 'Apply',
    builder: (ctx, child) => Theme(
      data: Theme.of(ctx).copyWith(
        colorScheme: Theme.of(ctx).colorScheme
            .copyWith(primary: AppColorData.primary),
      ),
      child: child!,
    ),
  );
}

/// Today / This Week / This Month / Custom Range chips.
class DateFilterBar extends StatelessWidget {
  const DateFilterBar({
    super.key,
    required this.range,
    required this.onQuick,
    required this.onCustom,
  });

  final LeadDateRange range;
  final ValueChanged<DateFilterType> onQuick;
  final void Function(DateTime start, DateTime end) onCustom;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final t in DateFilterType.values)
          _Chip(
            label:
                t == DateFilterType.custom &&
                    range.type == DateFilterType.custom
                ? '${AppFormat.date(range.start)} – ${AppFormat.date(range.end)}'
                : t.label,
            icon: t == DateFilterType.custom ? Icons.date_range_rounded : null,
            selected: range.type == t,
            onTap: () async {
              if (t != DateFilterType.custom) {
                onQuick(t);
                return;
              }
              final picked = await pickDateRange(context, initial: range);
              if (picked != null) onCustom(picked.start, picked.end);
            },
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColorData.primary : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColorData.primary : AppColorData.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : AppColorData.textSecondary,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextTheme.style(
                size: 12,
                weight: FontWeight.w600,
                color: selected ? Colors.white : AppColorData.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Read-only styled date/time "field" that opens a picker on tap.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.required = false,
    this.errorText,
    this.onClear,
  });

  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;
  final bool required;
  final String? errorText;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label, required: required),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: errorText,
              prefixIcon: Icon(icon, size: 18),
              suffixIcon: (onClear != null && value != null)
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 16),
                      onPressed: onClear,
                    )
                  : null,
            ),
            child: Text(
              value ?? 'Select',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: value == null
                    ? AppColorData.textHint
                    : AppColorData.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Phone version of [DateFilterBar]: one segmented control (Figma tab bar)
/// with an orange selected pill.
class MobileRangeTabs extends StatelessWidget {
  const MobileRangeTabs({
    super.key,
    required this.range,
    required this.onQuick,
    required this.onCustom,
  });

  final LeadDateRange range;
  final ValueChanged<DateFilterType> onQuick;
  final void Function(DateTime start, DateTime end) onCustom;

  String _label(DateFilterType t) => switch (t) {
    DateFilterType.today => 'Today',
    DateFilterType.thisWeek => 'This Week',
    DateFilterType.thisMonth => 'This Month',
    DateFilterType.custom => 'Custom',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColorData.border),
            boxShadow: const [
              BoxShadow(
                color: AppColorData.shadow,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              for (final t in DateFilterType.values)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      if (t != DateFilterType.custom) {
                        onQuick(t);
                        return;
                      }
                      final picked = await pickDateRange(
                        context,
                        initial: range,
                      );
                      if (picked != null) onCustom(picked.start, picked.end);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: range.type == t
                            ? MobileUi.orange
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        _label(t),
                        maxLines: 1,
                        style: AppTextTheme.style(
                          size: 11,
                          weight: FontWeight.w700,
                          color: range.type == t
                              ? Colors.white
                              : AppColorData.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (range.type == DateFilterType.custom) ...[
          const SizedBox(height: 6),
          Text(
            '${AppFormat.date(range.start)} – ${AppFormat.date(range.end)}',
            style: AppTextTheme.style(size: 10.5, color: AppColorData.textHint),
          ),
        ],
      ],
    );
  }
}
