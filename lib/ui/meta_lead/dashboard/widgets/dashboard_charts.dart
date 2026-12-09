import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/meta_lead/lead_dashboard_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

TextStyle _axis() =>
    AppTextTheme.style(size: 10.5, color: AppColorData.textHint);

double _niceMax(num max) {
  if (max <= 4) return 4;
  final step = (max / 4).ceil();
  return (step * 4).toDouble();
}

/// Donut chart of leads by status, with a legend.
class StatusDonutCard extends StatefulWidget {
  const StatusDonutCard({super.key, required this.data});
  final LeadDashboardData data;

  @override
  State<StatusDonutCard> createState() => _StatusDonutCardState();
}

class _StatusDonutCardState extends State<StatusDonutCard> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final statuses = LeadStatus.values.where((s) => d.countOf(s) > 0).toList();

    return SectionCard(
      title: 'Lead Status Distribution',
      accent: const Color(0xFF7C3AED),
      subtitle: 'Share of leads by current status',
      icon: Icons.donut_large_rounded,
      child: d.totalLeads == 0
          ? const SizedBox(
              height: 240,
              child: EmptyState(
                title: 'No leads in this period',
                message: 'Try a wider date range.',
                icon: Icons.donut_large_rounded,
              ),
            )
          : LayoutBuilder(
              builder: (context, c) {
                final stacked = c.maxWidth < 430;
                final donut = SizedBox(
                  height: 210,
                  width: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 68,
                          startDegreeOffset: -90,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, resp) {
                              final i =
                                  resp?.touchedSection?.touchedSectionIndex ??
                                  -1;
                              if (i != _touched) setState(() => _touched = i);
                            },
                          ),
                          sections: [
                            for (var i = 0; i < statuses.length; i++)
                              PieChartSectionData(
                                value: d.countOf(statuses[i]).toDouble(),
                                color: statuses[i].color,
                                radius: i == _touched ? 34 : 28,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${d.totalLeads}',
                            style: AppTextTheme.style(
                              size: 28,
                              weight: FontWeight.w800,
                              color: AppColorData.primary,
                            ),
                          ),
                          Text(
                            'Total leads',
                            style: AppTextTheme.style(
                              size: 11,
                              color: AppColorData.textHint,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
                final legend = Column(
                  children: [
                    for (final s in LeadStatus.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: s.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.label,
                                style: AppTextTheme.style(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: AppColorData.textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              '${d.countOf(s)}',
                              style: AppTextTheme.style(
                                size: 12.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(
                              width: 46,
                              child: Text(
                                '${(d.countOf(s) / d.totalLeads * 100).toStringAsFixed(0)}%',
                                textAlign: TextAlign.right,
                                style: AppTextTheme.style(
                                  size: 11,
                                  color: AppColorData.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
                if (stacked) {
                  return Column(
                    children: [donut, const SizedBox(height: 16), legend],
                  );
                }
                return Row(
                  children: [
                    donut,
                    const SizedBox(width: 24),
                    Expanded(child: legend),
                  ],
                );
              },
            ),
    );
  }
}

/// Line chart of leads generated over the last six months.
class MonthlyLeadsCard extends StatelessWidget {
  const MonthlyLeadsCard({super.key, required this.data});
  final LeadDashboardData data;

  @override
  Widget build(BuildContext context) {
    final points = data.monthly;
    final maxY = _niceMax(points.fold<int>(0, (m, p) => math.max(m, p.count)));
    final total = points.fold<int>(0, (a, p) => a + p.count);

    return SectionCard(
      title: 'Monthly Lead Generation',
      accent: const Color(0xFF0EA5E9),
      subtitle: 'Leads captured in the last 6 months',
      icon: Icons.show_chart_rounded,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColorData.primarySoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$total leads',
          style: AppTextTheme.style(
            size: 11,
            weight: FontWeight.w700,
            color: AppColorData.primary,
          ),
        ),
      ),
      child: SizedBox(
        height: 240,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: maxY,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (_) =>
                  const FlLine(color: AppColorData.divider, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: maxY / 4,
                  getTitlesWidget: (v, meta) =>
                      Text(v.toInt().toString(), style: _axis()),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, meta) {
                    final i = v.toInt();
                    if (i < 0 || i >= points.length || v != i.toDouble()) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        AppFormat.monthShort(points[i].month),
                        style: _axis(),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColorData.primary,
                getTooltipItems: (spots) => [
                  for (final s in spots)
                    LineTooltipItem(
                      '${AppFormat.monthShort(points[s.x.toInt()].month)}: ${s.y.toInt()} leads',
                      AppTextTheme.style(
                        size: 11,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var i = 0; i < points.length; i++)
                    FlSpot(i.toDouble(), points[i].count.toDouble()),
                ],
                isCurved: true,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                barWidth: 3.5,
                gradient: const LinearGradient(
                  colors: [AppColorData.accent, Color(0xFFEC4899)],
                ),
                dotData: FlDotData(
                  getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                    radius: 4.5,
                    color: Colors.white,
                    strokeWidth: 3,
                    strokeColor: AppColorData.accent,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColorData.accent.withValues(alpha: 0.28),
                      AppColorData.accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bar chart of leads per campaign.
class CampaignBarCard extends StatelessWidget {
  const CampaignBarCard({super.key, required this.data});
  final LeadDashboardData data;

  @override
  Widget build(BuildContext context) {
    final items = data.campaigns;
    final maxY = _niceMax(items.fold<int>(0, (m, p) => math.max(m, p.count)));
    Color colorOf(int i) =>
        AppColorData.chartPalette[i % AppColorData.chartPalette.length];

    return SectionCard(
      title: 'Campaign-wise Lead Generation',
      accent: const Color(0xFFEC4899),
      subtitle: 'Which Meta campaigns bring the most leads',
      icon: Icons.bar_chart_rounded,
      child: items.isEmpty
          ? const SizedBox(
              height: 240,
              child: EmptyState(
                title: 'No campaign data',
                message: 'No leads were generated in this period.',
                icon: Icons.bar_chart_rounded,
              ),
            )
          : Column(
              children: [
                SizedBox(
                  height: 210,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: AppColorData.divider,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: maxY / 4,
                            getTitlesWidget: (v, m) =>
                                Text(v.toInt().toString(), style: _axis()),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, m) => Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text('C${v.toInt() + 1}', style: _axis()),
                            ),
                          ),
                        ),
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => AppColorData.primary,
                          getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(
                            '${items[group.x].campaign}\n${rod.toY.toInt()} leads',
                            AppTextTheme.style(
                              size: 11,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < items.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: items[i].count.toDouble(),
                                width: 28,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    colorOf(i).withValues(alpha: 0.65),
                                    colorOf(i),
                                  ],
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
                                  color: AppColorData.pageBg,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < items.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            color: colorOf(i).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'C${i + 1}',
                            style: AppTextTheme.style(
                              size: 9.5,
                              weight: FontWeight.w800,
                              color: colorOf(i),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            items[i].campaign,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.style(
                              size: 12,
                              weight: FontWeight.w600,
                              color: AppColorData.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          '${items[i].count}',
                          style: AppTextTheme.style(
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Conversion rate + funnel of the pipeline.
class ConversionOverviewCard extends StatelessWidget {
  const ConversionOverviewCard({super.key, required this.data});
  final LeadDashboardData data;

  @override
  Widget build(BuildContext context) {
    final funnel = data.funnel;
    final base = funnel.isEmpty ? 0 : funnel.first.count;
    const colors = [
      Color(0xFF2563EB),
      Color(0xFF0891B2),
      Color(0xFF7C3AED),
      Color(0xFF16A34A),
    ];

    return SectionCard(
      title: 'Lead Conversion Overview',
      accent: const Color(0xFF10B981),
      subtitle: 'How leads move through the pipeline',
      icon: Icons.filter_alt_rounded,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _RateBox(
                  label: 'Conversion rate',
                  value: '${data.conversionRate.toStringAsFixed(1)}%',
                  color: AppColorData.success,
                  icon: Icons.trending_up_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RateBox(
                  label: 'Loss rate',
                  value: '${data.lossRate.toStringAsFixed(1)}%',
                  color: AppColorData.danger,
                  icon: Icons.trending_down_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < funnel.length; i++) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    funnel[i].label,
                    style: AppTextTheme.style(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AppColorData.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '${funnel[i].count}',
                  style: AppTextTheme.style(
                    size: 12.5,
                    weight: FontWeight.w700,
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    base == 0
                        ? '0%'
                        : '${(funnel[i].count / base * 100).toStringAsFixed(0)}%',
                    textAlign: TextAlign.right,
                    style: AppTextTheme.style(
                      size: 11,
                      color: AppColorData.textHint,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: base == 0 ? 0 : funnel[i].count / base),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 10,
                  backgroundColor: AppColorData.pageBg,
                  color: colors[i % colors.length],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _RateBox extends StatelessWidget {
  const _RateBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextTheme.style(
                    size: 20,
                    weight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.style(
                    size: 11,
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
}
