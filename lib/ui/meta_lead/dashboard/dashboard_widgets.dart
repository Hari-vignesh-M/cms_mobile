import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Indigo ramp the web uses for the funnel.
const dashIndigo = [
  Color(0xFFA5B4FC),
  Color(0xFF818CF8),
  Color(0xFF6366F1),
  Color(0xFF4F46E5),
  Color(0xFF312E81),
];

/// ₹ in the web's short form: 1.2Cr, 3.4L, 56K.
String rupees(num v) {
  final a = v.abs();
  final s = a >= 1e7
      ? '${_trim(a / 1e7)}Cr'
      : a >= 1e5
      ? '${_trim(a / 1e5)}L'
      : a >= 1e3
      ? '${(a / 1e3).round()}K'
      : '${a.round()}';
  return '${v < 0 ? '-' : ''}₹$s';
}

String _trim(num v) {
  final t = v.toStringAsFixed(1);
  return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
String monthShort(DateTime d) => _months[d.month - 1];
String dayMonth(DateTime d) => '${d.day} ${monthShort(d)}';
String dayMonthYear(DateTime d) => '${d.day} ${monthShort(d)} ${d.year}';

/// White rounded card with an optional title row.
class DashCard extends StatelessWidget {
  const DashCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColorData.divider),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.03),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title!,
                      style: AppTextTheme.style(
                        size: 15,
                        weight: FontWeight.w800,
                        color: AppColorData.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTextTheme.style(
                          size: 12,
                          color: AppColorData.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
          const SizedBox(height: 14),
        ],
        child,
      ],
    ),
  );
}

/// Section heading with an icon, like the web's "Pipeline", "Team"...
class DashSectionHead extends StatelessWidget {
  const DashSectionHead({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.hint,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextTheme.style(
                  size: 17,
                  weight: FontWeight.w800,
                  color: AppColorData.textPrimary,
                ),
              ),
              if (hint != null)
                Text(
                  hint!,
                  style: AppTextTheme.style(
                    size: 12,
                    color: AppColorData.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// "▲ 2.0%" / "▼ 1.5%" pill. [goodWhenUp] flips the colours.
class ChangePill extends StatelessWidget {
  const ChangePill({
    super.key,
    required this.change,
    required this.up,
    this.goodWhenUp = true,
  });

  final String change;
  final bool up;
  final bool goodWhenUp;

  @override
  Widget build(BuildContext context) {
    final flat = RegExp(r'^[-+]?0(\.0+)?%?$').hasMatch(change.trim());
    final good = up == goodWhenUp;
    final c = flat
        ? AppColorData.textHint
        : good
        ? AppColorData.success
        : AppColorData.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!flat)
            Icon(
              up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              size: 12,
              color: c,
            ),
          Text(
            change.replaceFirst('-', ''),
            style: AppTextTheme.style(
              size: 11,
              weight: FontWeight.w700,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small line chart of the last 30 days.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, required this.color});

  final List<num> values;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 34,
    child: CustomPaint(
      painter: _SparkPainter(values, color),
      size: Size.infinite,
    ),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color);
  final List<num> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxV = values.map((e) => e.toDouble()).reduce(math.max);
    final minV = values.map((e) => e.toDouble()).reduce(math.min);
    final span = (maxV - minV) == 0 ? 1.0 : maxV - minV;
    final pts = [
      for (var i = 0; i < values.length; i++)
        Offset(
          i / (values.length - 1) * size.width,
          maxV == minV
              ? size.height - 2
              : size.height - 2 - (values[i] - minV) / span * (size.height - 6),
        ),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.color != color;
}

/// A horizontal row: label, a filled bar, a value and a note. Tappable.
class BarRow extends StatelessWidget {
  const BarRow({
    super.key,
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
    this.note,
    this.onTap,
    this.marker,
    this.colorTo,
  });

  final String label;
  final String value;

  /// 0..1 width of the bar.
  final double fraction;
  final Color color;
  final Color? colorTo;
  final String? note;
  final VoidCallback? onTap;

  /// 0..1 position of a thin "average" marker.
  final double? marker;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColorData.textPrimary,
                  ),
                ),
              ),
              if (note != null) ...[
                Text(
                  note!,
                  style: AppTextTheme.style(
                    size: 11.5,
                    color: AppColorData.textHint,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                value,
                style: AppTextTheme.style(
                  size: 13.5,
                  weight: FontWeight.w800,
                  color: AppColorData.textPrimary,
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColorData.textHint,
                ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, c) => Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColorData.pageBg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  height: 8,
                  width: c.maxWidth * fraction.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color, colorTo ?? color]),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                if (marker != null)
                  Positioned(
                    left: (c.maxWidth * marker!.clamp(0.0, 1.0)) - 1,
                    top: -3,
                    child: Container(
                      width: 2,
                      height: 14,
                      color: AppColorData.textPrimary,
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

/// Vertical bars with labels; tap a bar to select it (shows its value).
class TapBars extends StatefulWidget {
  const TapBars({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    this.format,
    this.describe,
    this.onOpen,
    this.height = 140,
    this.secondary,
    this.secondaryColor,
  });

  final List<num> values;
  final List<String> labels;
  final Color color;

  /// Optional second series drawn beside the first.
  final List<num>? secondary;
  final Color? secondaryColor;
  final String Function(num)? format;

  /// Text for the selected bar, e.g. "4 Dec: 3 visits".
  final String Function(int index)? describe;

  /// Called from the selected bar's "See records" link.
  final void Function(int index)? onOpen;
  final double height;

  @override
  State<TapBars> createState() => _TapBarsState();
}

class _TapBarsState extends State<TapBars> {
  int? _sel;

  @override
  Widget build(BuildContext context) {
    final all = [...widget.values, ...?widget.secondary];
    final maxV = all.isEmpty
        ? 1.0
        : math.max(1.0, all.map((e) => e.toDouble()).reduce(math.max));
    final n = widget.values.length;
    final sel = _sel != null && _sel! < n ? _sel : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: Container(
            key: ValueKey(sel),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: sel == null
                  ? AppColorData.pageBg
                  : AppColorData.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  sel == null
                      ? Icons.touch_app_outlined
                      : Icons.insights_rounded,
                  size: 16,
                  color: AppColorData.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    sel == null
                        ? 'Tap a bar to see its number'
                        : widget.describe?.call(sel) ??
                              '${widget.labels[sel]}: '
                                  '${widget.format?.call(widget.values[sel]) ?? widget.values[sel]}',
                    style: AppTextTheme.style(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
                if (sel != null && widget.onOpen != null)
                  GestureDetector(
                    onTap: () => widget.onOpen!(sel),
                    child: Text(
                      'See records',
                      style: AppTextTheme.style(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: AppColorData.primaryLight,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: widget.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _sel = _sel == i ? null : i),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: n > 20 ? 1 : 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _bar(widget.values[i], maxV, widget.color, i == sel),
                          if (widget.secondary != null) ...[
                            const SizedBox(width: 1),
                            _bar(
                              widget.secondary![i],
                              maxV,
                              widget.secondaryColor ?? AppColorData.accent,
                              i == sel,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Text(
                  // Thin out labels when there are many bars.
                  n <= 12 || i % (n / 8).ceil() == 0 ? widget.labels[i] : '',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: AppTextTheme.style(
                    size: 10,
                    weight: i == sel ? FontWeight.w800 : FontWeight.w500,
                    color: i == sel
                        ? AppColorData.primary
                        : AppColorData.textHint,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _bar(num v, double maxV, Color c, bool selected) => Expanded(
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: math.max(3, v / maxV * (widget.height - 4)),
      decoration: BoxDecoration(
        color: selected ? c : c.withValues(alpha: _sel == null ? 0.85 : 0.35),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    ),
  );
}

/// Muted single-line message inside a card.
class DashEmpty extends StatelessWidget {
  const DashEmpty(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

/// Segmented choice (scope, productivity views).
class DashSegments<T> extends StatelessWidget {
  const DashSegments({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColorData.pageBg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        for (final (v, label) in options)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: v == value ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: v == value
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppTextTheme.style(
                      size: 12.5,
                      weight: v == value ? FontWeight.w800 : FontWeight.w600,
                      color: v == value
                          ? AppColorData.primary
                          : AppColorData.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
