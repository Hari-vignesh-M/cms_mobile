import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// App-wide calendar bottom sheet (same pattern as the IMS date sheet):
///
///  * [CommonCalendarSheet.pickDate]  – choose one date.
///  * [CommonCalendarSheet.pickRange] – choose a start and an end date.
///
/// Swipe left / right (or use the arrows) to change month. Days outside
/// [firstDate]..[lastDate] are disabled. Returns `null` when dismissed.
class CommonCalendarSheet extends StatefulWidget {
  const CommonCalendarSheet._({
    required this.title,
    required this.range,
    required this.firstDate,
    required this.lastDate,
    this.initialDate,
    this.initialRange,
    this.confirmLabel,
  });

  final String title;
  final bool range;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? initialDate;
  final DateTimeRange? initialRange;
  final String? confirmLabel;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Pick a single date.
  static Future<DateTime?> pickDate(
    BuildContext context, {
    String title = 'Select date',
    DateTime? initial,
    DateTime? firstDate,
    DateTime? lastDate,
    String? confirmLabel,
  }) {
    final now = DateTime.now();
    return _open<DateTime>(
      context,
      CommonCalendarSheet._(
        title: title,
        range: false,
        initialDate: initial == null ? null : _day(initial),
        firstDate: _day(firstDate ?? DateTime(now.year - 3)),
        lastDate: _day(lastDate ?? DateTime(now.year + 3, 12, 31)),
        confirmLabel: confirmLabel,
      ),
    );
  }

  /// Pick a date range (inclusive).
  static Future<DateTimeRange?> pickRange(
    BuildContext context, {
    String title = 'Select date range',
    DateTimeRange? initial,
    DateTime? firstDate,
    DateTime? lastDate,
    String? confirmLabel,
  }) {
    final now = DateTime.now();
    return _open<DateTimeRange>(
      context,
      CommonCalendarSheet._(
        title: title,
        range: true,
        initialRange: initial,
        firstDate: _day(firstDate ?? DateTime(now.year - 3)),
        lastDate: _day(lastDate ?? DateTime(now.year + 3, 12, 31)),
        confirmLabel: confirmLabel,
      ),
    );
  }

  static Future<T?> _open<T>(BuildContext context, Widget sheet) {
    FocusManager.instance.primaryFocus?.unfocus();
    return showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => sheet,
    );
  }

  @override
  State<CommonCalendarSheet> createState() => _CommonCalendarSheetState();
}

class _CommonCalendarSheetState extends State<CommonCalendarSheet> {
  DateTime? _selected; // single mode
  DateTime? _start; // range mode
  DateTime? _end;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _start = widget.initialRange == null
        ? null
        : CommonCalendarSheet._day(widget.initialRange!.start);
    _end = widget.initialRange == null
        ? null
        : CommonCalendarSheet._day(widget.initialRange!.end);
    final anchor = _selected ?? _start ?? DateTime.now();
    _visibleMonth = DateTime(anchor.year, anchor.month);
  }

  bool get _canConfirm =>
      widget.range ? (_start != null && _end != null) : _selected != null;

  bool _enabled(DateTime d) =>
      !d.isBefore(widget.firstDate) && !d.isAfter(widget.lastDate);

  void _changeMonth(int delta) => setState(
    () => _visibleMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + delta,
    ),
  );

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v < -200) _changeMonth(1);
    if (v > 200) _changeMonth(-1);
  }

  void _tap(DateTime day) {
    if (!_enabled(day)) return;
    setState(() {
      if (!widget.range) {
        _selected = day;
      } else if (_start == null || _end != null) {
        _start = day; // begin a new range
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
      } else {
        _end = day; // same day as start gives a one-day range
      }
    });
  }

  void _confirm() {
    if (!_canConfirm) return;
    Navigator.of(
      context,
    ).pop(widget.range ? DateTimeRange(start: _start!, end: _end!) : _selected);
  }

  static final _fmt = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: widget.range ? _rangeChips() : _singleChip(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _calendar(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: AppButton(
                label:
                    widget.confirmLabel ??
                    (widget.range ? 'Apply' : 'Confirm date'),
                icon: Icons.check_rounded,
                expand: true,
                onPressed: _canConfirm ? _confirm : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppGradients.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            widget.range ? Icons.date_range_rounded : Icons.event_rounded,
            size: 18,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            widget.title,
            style: AppTextTheme.style(
              size: 17,
              weight: FontWeight.w800,
              color: AppColorData.textPrimary,
            ),
          ),
        ),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          customBorder: const CircleBorder(),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColorData.border),
            ),
            child: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColorData.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _chip(String label, DateTime? value, {required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: active ? AppColorData.primarySoft : AppColorData.pageBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? AppColorData.primary : AppColorData.border,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextTheme.style(
              size: 10,
              weight: FontWeight.w700,
              color: AppColorData.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value == null ? 'Select' : _fmt.format(value),
            style: AppTextTheme.style(
              size: 13,
              weight: FontWeight.w700,
              color: value == null
                  ? AppColorData.textHint
                  : AppColorData.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _singleChip() => SizedBox(
    width: double.infinity,
    child: _chip('Selected date', _selected, active: true),
  );

  Widget _rangeChips() => Row(
    children: [
      Expanded(child: _chip('From', _start, active: _end == null)),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Icon(
          Icons.arrow_forward_rounded,
          size: 18,
          color: AppColorData.textHint,
        ),
      ),
      Expanded(
        child: _chip('To', _end, active: _start != null && _end == null),
      ),
    ],
  );

  Widget _navButton(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColorData.border),
      ),
      child: Icon(icon, size: 18, color: AppColorData.textSecondary),
    ),
  );

  Widget _calendar() {
    final first = DateTime(_visibleMonth.year, _visibleMonth.month);
    final days = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final lead = first.weekday - 1; // Monday-first grid
    final total = lead + days;
    final trail = (7 - total % 7) % 7;
    final prevLast = DateTime(_visibleMonth.year, _visibleMonth.month, 0).day;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_visibleMonth),
                style: AppTextTheme.style(
                  size: 14.5,
                  weight: FontWeight.w800,
                  color: AppColorData.textPrimary,
                ),
              ),
              Row(
                children: [
                  _navButton(
                    Icons.chevron_left_rounded,
                    () => _changeMonth(-1),
                  ),
                  const SizedBox(width: 8),
                  _navButton(
                    Icons.chevron_right_rounded,
                    () => _changeMonth(1),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final l in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
              Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: AppTextTheme.style(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: AppColorData.textHint,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: _onSwipe,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              childAspectRatio: 1.1,
            ),
            itemCount: lead + days + trail,
            itemBuilder: (context, i) {
              if (i < lead) {
                return _faded(prevLast - (lead - i - 1));
              }
              final d = i - lead;
              if (d < days) {
                return _dayCell(
                  DateTime(_visibleMonth.year, _visibleMonth.month, d + 1),
                );
              }
              return _faded(d - days + 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _faded(int day) => Center(
    child: Text(
      '$day',
      style: AppTextTheme.style(size: 13, color: AppColorData.border),
    ),
  );

  bool _same(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _dayCell(DateTime date) {
    final enabled = _enabled(date);
    final today = _same(DateTime.now(), date);
    final isStart = widget.range ? _same(_start, date) : false;
    final isEnd = widget.range ? _same(_end, date) : false;
    final selected = widget.range ? (isStart || isEnd) : _same(_selected, date);
    final inRange =
        widget.range &&
        _start != null &&
        _end != null &&
        date.isAfter(_start!) &&
        date.isBefore(_end!);
    final hasBand =
        widget.range && _start != null && _end != null && _start != _end;

    // Half-width band behind the start / end circle joins it to the range.
    final bandLeft = inRange || (isEnd && hasBand);
    final bandRight = inRange || (isStart && hasBand);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => _tap(date) : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Row(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: bandLeft
                        ? AppColorData.primarySoft
                        : Colors.transparent,
                  ),
                ),
                Expanded(
                  child: ColoredBox(
                    color: bandRight
                        ? AppColorData.primarySoft
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: selected ? AppGradients.primary : null,
              border: !selected && today
                  ? Border.all(color: AppColorData.primary, width: 1.4)
                  : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColorData.primary.withValues(alpha: 0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              '${date.day}',
              style: AppTextTheme.style(
                size: 13,
                weight: selected || today ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? Colors.white
                    : !enabled
                    ? AppColorData.textHint.withValues(alpha: 0.5)
                    : inRange
                    ? AppColorData.primary
                    : AppColorData.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
