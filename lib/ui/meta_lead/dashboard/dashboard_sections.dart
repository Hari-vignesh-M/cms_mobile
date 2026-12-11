import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_calendar_sheet.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_sheets.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_widgets.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_dashboard_view_model/crm_dashboard_viewmodel.dart';

/// Big number with a caption, top-right of a card. Tappable when [onTap].
class HeadStat extends StatelessWidget {
  const HeadStat({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
  });
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            value,
            style: AppTextTheme.style(
              size: 20,
              weight: FontWeight.w800,
              color: onTap == null
                  ? AppColorData.textPrimary
                  : AppColorData.primaryLight,
            ),
          ),
          Text(
            label,
            style: AppTextTheme.style(size: 11, color: AppColorData.textHint),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------- team

enum _TeamView { sales, demo, status }

/// Team performance: period and scope, three views, person drill-downs.
class DashTeam extends StatefulWidget {
  const DashTeam({super.key, required this.vm, required this.periodLabel});
  final CrmDashboardViewModel vm;
  final String periodLabel;

  @override
  State<DashTeam> createState() => _DashTeamState();
}

class _DashTeamState extends State<DashTeam> {
  _TeamView _view = _TeamView.sales;
  TeamMetric _sort = TeamMetric.visits;

  CrmDashboardViewModel get vm => widget.vm;

  Future<void> _pickRange(TeamRange r) async {
    if (r != TeamRange.custom) {
      await vm.setRange(r);
      return;
    }
    final now = DateTime.now();
    final picked = await CommonCalendarSheet.pickRange(
      context,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
    );
    if (picked != null) {
      await vm.setRange(r, from: picked.start, to: picked.end);
    }
  }

  void _drillAll(String metric, String label) => showDrillSheet(
    context,
    title: '$label · everyone',
    query: vm.teamQuery(metric),
  );

  @override
  Widget build(BuildContext context) {
    final t = vm.team;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashSectionHead(
          icon: Icons.groups_rounded,
          color: Color(0xFF0EA5E9),
          title: 'Team performance',
          hint:
              'Tap any person, number or day to see the leads and customers '
              'behind it',
        ),
        DashCard(
          title: 'Sales person productivity',
          subtitle: widget.periodLabel,
          trailing: vm.teamLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final r in TeamRange.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(r.label),
                          avatar: r == TeamRange.custom
                              ? const Icon(Icons.date_range_rounded, size: 16)
                              : null,
                          selected: vm.range == r,
                          showCheckmark: false,
                          onSelected: (_) => _pickRange(r),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              DashSegments<_TeamView>(
                options: const [
                  (_TeamView.sales, 'Productivity'),
                  (_TeamView.demo, 'Demo vs Onboarded'),
                  (_TeamView.status, 'Sales status'),
                ],
                value: _view,
                onChanged: (v) => setState(() => _view = v),
              ),
              const SizedBox(height: 12),
              if (t == null)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              else
                switch (_view) {
                  _TeamView.sales => _sales(t),
                  _TeamView.demo => _demo(t),
                  _TeamView.status => _status(t),
                },
            ],
          ),
        ),
      ],
    );
  }

  Widget _sales(TeamData t) {
    final people = [...t.members]
      ..sort((a, b) => b.metric(_sort).compareTo(a.metric(_sort)));
    int total(TeamMetric m) => t.members.fold(0, (a, p) => a + p.metric(m));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: DashSegments<TeamScope>(
                options: [for (final s in TeamScope.values) (s, s.label)],
                value: vm.scope,
                onChanged: vm.setScope,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<TeamMetric>(
              tooltip: 'Sort by',
              initialValue: _sort,
              onSelected: (m) => setState(() => _sort = m),
              itemBuilder: (_) => [
                for (final m in TeamMetric.values)
                  PopupMenuItem(value: m, child: Text(m.label)),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColorData.border),
                ),
                child: const Icon(Icons.sort_rounded, size: 18),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (t.failed.isNotEmpty && t.members.isEmpty)
          DashEmpty('Could not load: ${t.failed.join(', ')}')
        else if (people.isEmpty)
          const DashEmpty('No salesperson activity for the selected period')
        else ...[
          for (final p in people)
            _PersonRow(
              person: p,
              highlight: _sort,
              onTap: () => showPersonSheet(
                context,
                person: p,
                team: t.members,
                periodLabel: widget.periodLabel,
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColorData.pageBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Team total',
                  style: AppTextTheme.style(
                    size: 13,
                    weight: FontWeight.w800,
                    color: AppColorData.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in TeamMetric.values)
                      _MetricChip(
                        label: m.label,
                        value: total(m),
                        onTap: m.drill != null && total(m) > 0
                            ? () => _drillAll(m.drill!, m.label)
                            : null,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _demo(TeamData t) {
    final d = t.demo;
    if (d == null) return const DashEmpty('Could not load the demo trend.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _legend(const Color(0xFF6366F1), 'Demos · ${d.demos}'),
            const SizedBox(width: 14),
            _legend(AppColorData.accent, 'Onboarded · ${d.onboarded}'),
          ],
        ),
        const SizedBox(height: 10),
        if (d.days.isEmpty)
          const DashEmpty('No demos in this period.')
        else
          TapBars(
            values: [for (final x in d.days) x.demos],
            secondary: [for (final x in d.days) x.onboarded],
            labels: [for (final x in d.days) '${x.date.day}'],
            color: const Color(0xFF6366F1),
            secondaryColor: AppColorData.accent,
            describe: (i) =>
                '${dayMonth(d.days[i].date)}: ${d.days[i].demos} demos · '
                '${d.days[i].onboarded} onboarded',
            onOpen: (i) => showDrillSheet(
              context,
              title: 'Demos on ${dayMonth(d.days[i].date)}',
              query: vm.teamQuery('demonstrated', date: d.days[i].date),
            ),
          ),
      ],
    );
  }

  Widget _status(TeamData t) {
    final s = t.status;
    if (s == null) return const DashEmpty('Could not load the sales status.');
    final tiles = <(String?, String, int, String)>[
      (
        'visited',
        'Visited',
        s.visited,
        '${s.freshVisit} fresh · ${s.revisit} revisit',
      ),
      ('demonstrated', 'Demonstrated', s.demonstrated, ''),
      ('trialStarted', 'Trial started', s.trialStarted, ''),
      ('agreementSigned', 'Agreement signed', s.agreementSigned, ''),
      ('live', 'Live', s.live, ''),
      (null, 'Communications', s.communications, 'logged'),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, (metric, label, v, sub)) in tiles.indexed)
              SizedBox(
                width: w,
                child: Material(
                  color: AppColorData.pageBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: metric != null && v > 0
                        ? () => _drillAll(metric, label)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: dashIndigo[i.clamp(0, 4)],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextTheme.style(
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: AppColorData.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$v',
                            style: AppTextTheme.style(
                              size: 22,
                              weight: FontWeight.w800,
                              color: AppColorData.textPrimary,
                            ),
                          ),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.style(
                              size: 11,
                              color: AppColorData.textHint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _legend(Color c, String text) => Flexible(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: AppTextTheme.style(
              size: 12,
              weight: FontWeight.w600,
              color: AppColorData.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.highlight,
    required this.onTap,
  });

  final TeamMember person;
  final TeamMetric highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = person;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColorData.divider),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InitialsAvatar(name: p.name, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.style(
                              size: 14,
                              weight: FontWeight.w800,
                              color: AppColorData.textPrimary,
                            ),
                          ),
                          Text(
                            '${p.freshVisit} fresh / ${p.revisitVisit} revisit'
                            ' · Visit → Demo ${p.visitToDemo}%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.style(
                              size: 11.5,
                              color: AppColorData.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColorData.textHint,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in TeamMetric.values)
                      _MetricChip(
                        label: m.label,
                        value: p.metric(m),
                        strong: m == highlight,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    this.strong = false,
    this.onTap,
  });

  final String label;
  final int value;
  final bool strong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: strong ? AppColorData.primarySoft : AppColorData.pageBg,
    borderRadius: BorderRadius.circular(8),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$value ',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              TextSpan(text: label),
            ],
          ),
          style: AppTextTheme.style(
            size: 11.5,
            weight: FontWeight.w500,
            color: value == 0
                ? AppColorData.textHint
                : (strong || onTap != null)
                ? AppColorData.primary
                : AppColorData.textPrimary,
          ),
        ),
      ),
    ),
  );
}

// ------------------------------------------------------------------- revenue

/// Revenue by month and product, plus collections.
class DashRevenue extends StatelessWidget {
  const DashRevenue({super.key, required this.data});
  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final months = data.revenue;
    final total = months.fold<num>(0, (a, m) => a + m.value);
    final num thisMonth = months.isEmpty ? 0 : months.last.value;
    final num lastMonth = months.length > 1
        ? months[months.length - 2].value
        : 0;
    final change = lastMonth == 0
        ? null
        : (thisMonth - lastMonth) / lastMonth * 100;
    final best = months.isEmpty
        ? null
        : months.reduce((a, b) => b.value > a.value ? b : a);
    final pay = data.payments;
    final maxP = data.products.fold<num>(
      1,
      (a, p) => p.revenue > a ? p.revenue : a,
    );
    final maxAging = (pay?.aging ?? const <AgingBucket>[]).fold<num>(
      1,
      (a, b) => b.amount > a ? b.amount : a,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashSectionHead(
          icon: Icons.currency_rupee_rounded,
          color: Color(0xFF0D9488),
          title: 'Revenue & collections',
          hint: 'Invoiced revenue, this year',
        ),
        DashCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _MiniStat('Total', rupees(total)),
                  _MiniStat(
                    'This month',
                    rupees(thisMonth),
                    note: change == null
                        ? null
                        : '${change >= 0 ? '+' : ''}'
                              '${change.toStringAsFixed(0)}% vs last month',
                    noteColor: (change ?? 0) >= 0
                        ? AppColorData.success
                        : AppColorData.danger,
                  ),
                  _MiniStat(
                    'Best month',
                    best == null || best.value == 0
                        ? '—'
                        : monthShort(best.month),
                    note: best == null || best.value == 0
                        ? null
                        : rupees(best.value),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (months.isEmpty)
                const DashEmpty('No revenue data available.')
              else
                TapBars(
                  values: [for (final m in months) m.value],
                  labels: [for (final m in months) monthShort(m.month)],
                  color: const Color(0xFF0D9488),
                  format: rupees,
                  describe: (i) =>
                      '${monthShort(months[i].month)} ${months[i].month.year}: '
                      '${rupees(months[i].value)}',
                ),
            ],
          ),
        ),
        DashCard(
          title: 'Revenue by product',
          subtitle: 'This year',
          child: data.products.isEmpty
              ? const DashEmpty('No revenue data available.')
              : Column(
                  children: [
                    for (final p in data.products)
                      BarRow(
                        label: p.name,
                        value: rupees(p.revenue),
                        note: '${p.percent.round()}%',
                        fraction: p.revenue / maxP,
                        color: const Color(0xFF14B8A6),
                      ),
                  ],
                ),
        ),
        if (pay != null)
          DashCard(
            title: 'Collections',
            subtitle: 'All invoices',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _MoneyBox(
                        'Outstanding',
                        rupees(pay.outstanding),
                        '${pay.outstandingInvoices} invoices',
                        AppColorData.warning,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MoneyBox(
                        'Overdue',
                        rupees(pay.overdue),
                        '${pay.overdueInvoices} invoices',
                        AppColorData.danger,
                      ),
                    ),
                  ],
                ),
                if (pay.aging.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final a in pay.aging)
                    BarRow(
                      label: a.label,
                      value: rupees(a.amount),
                      note: '${a.count} inv.',
                      fraction: a.amount / maxAging,
                      color: AppColorData.warning,
                      colorTo: AppColorData.danger,
                    ),
                ],
                const SizedBox(height: 10),
                if (pay.overdueList.isEmpty)
                  const DashEmpty('No overdue invoices.')
                else
                  for (final o in pay.overdueList)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        o.customer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        [
                          o.invoice,
                          '${o.daysLate} days late',
                        ].whereType<String>().join(' · '),
                      ),
                      trailing: Text(
                        rupees(o.amount),
                        style: AppTextTheme.style(
                          size: 13.5,
                          weight: FontWeight.w800,
                          color: AppColorData.danger,
                        ),
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, {this.note, this.noteColor});
  final String label;
  final String value;
  final String? note;
  final Color? noteColor;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextTheme.style(size: 11.5, color: AppColorData.textHint),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextTheme.style(
              size: 18,
              weight: FontWeight.w800,
              color: AppColorData.textPrimary,
            ),
          ),
        ),
        if (note != null)
          Text(
            note!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.style(
              size: 10.5,
              weight: FontWeight.w600,
              color: noteColor ?? AppColorData.textSecondary,
            ),
          ),
      ],
    ),
  );
}

class _MoneyBox extends StatelessWidget {
  const _MoneyBox(this.label, this.value, this.note, this.color);
  final String label;
  final String value;
  final String note;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextTheme.style(
            size: 12,
            weight: FontWeight.w700,
            color: color,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextTheme.style(
              size: 20,
              weight: FontWeight.w800,
              color: AppColorData.textPrimary,
            ),
          ),
        ),
        Text(
          note,
          style: AppTextTheme.style(size: 11.5, color: AppColorData.textHint),
        ),
      ],
    ),
  );
}

// ----------------------------------------------------------------- customers

/// Cities, active clients and top customers.
class DashCustomers extends StatefulWidget {
  const DashCustomers({super.key, required this.data});
  final DashboardData data;

  @override
  State<DashCustomers> createState() => _DashCustomersState();
}

class _DashCustomersState extends State<DashCustomers> {
  String _q = '';
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  void _clients(ActiveClients a) => showAppSheet<void>(
    context,
    (_) => AppSheetFrame(
      title: 'Active clients',
      subtitle: 'Logged in during the last 7 days',
      padBody: false,
      child: Column(
        children: [
          for (final c in a.clients)
            ListTile(
              leading: InitialsAvatar(name: c.property, size: 38),
              title: Text(
                c.property,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [
                  c.userName,
                  c.device,
                  if (c.appVersion != null) 'v${c.appVersion}',
                  if (c.lastLogin != null)
                    'last ${AppFormat.timeAgo(c.lastLogin!)}',
                ].whereType<String>().join(' · '),
              ),
              trailing: Text(
                '${c.logins}',
                style: AppTextTheme.style(
                  size: 14,
                  weight: FontWeight.w800,
                  color: AppColorData.primary,
                ),
              ),
            ),
          if (a.clients.isEmpty) const DashEmpty('Nobody logged in this week.'),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final cities = d.cities
        .where((c) => c.city.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    final maxC = d.cities.fold<int>(1, (a, c) => c.total > a ? c.total : a);
    final withCity = d.cities.fold<int>(0, (a, c) => a + c.total);
    final a = d.activeClients;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashSectionHead(
          icon: Icons.apartment_rounded,
          color: Color(0xFFF97316),
          title: 'Customers',
          hint: 'Where customers are, who uses the product, who matters most',
        ),
        DashCard(
          title: 'Top cities',
          subtitle: '${d.cities.length} cities · $withCity customers',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.cities.length > 5)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _q = v),
                    decoration: const InputDecoration(
                      hintText: 'Search cities',
                      prefixIcon: Icon(Icons.search_rounded, size: 20),
                    ),
                  ),
                ),
              if (cities.isEmpty)
                const DashEmpty('No matching cities found.')
              else
                for (final c in cities.take(10))
                  BarRow(
                    label: c.city,
                    value: '${c.total}',
                    note: '${c.active} active',
                    fraction: c.total / maxC,
                    color: const Color(0xFFF97316),
                  ),
            ],
          ),
        ),
        if (a != null)
          DashCard(
            title: 'Active clients',
            subtitle: 'Logged in, last 7 days',
            trailing: TextButton(
              onPressed: () => _clients(a),
              child: const Text('View list'),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _MiniStat('Clients', '${a.total}'),
                    _MiniStat('Logins', '${a.logins}'),
                  ],
                ),
                const SizedBox(height: 12),
                if (a.daily.isNotEmpty)
                  TapBars(
                    height: 90,
                    values: [for (final x in a.daily) x.clients],
                    labels: [
                      for (final x in a.daily) _weekdays[x.date.weekday - 1],
                    ],
                    color: AppColorData.primaryLight,
                    describe: (i) =>
                        '${dayMonth(a.daily[i].date)}: '
                        '${a.daily[i].clients} clients · '
                        '${a.daily[i].logins} logins',
                  ),
              ],
            ),
          ),
        DashCard(
          title: 'Top customers',
          subtitle: 'By revenue',
          child: d.topCustomers.isEmpty
              ? const DashEmpty('No customers yet.')
              : Column(
                  children: [
                    for (final (i, c) in d.topCustomers.indexed)
                      _TopCustomerRow(rank: i + 1, c: c),
                  ],
                ),
        ),
      ],
    );
  }
}

class _TopCustomerRow extends StatelessWidget {
  const _TopCustomerRow({required this.rank, required this.c});
  final int rank;
  final TopCustomer c;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: rank <= 3 ? const Color(0xFFF59E0B) : AppColorData.pageBg,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$rank',
            style: AppTextTheme.style(
              size: 12,
              weight: FontWeight.w800,
              color: rank <= 3 ? Colors.white : AppColorData.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: AppColorData.textPrimary,
                ),
              ),
              Text(
                [
                  c.city,
                  c.products.join(', '),
                ].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 12,
                  color: AppColorData.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          rupees(c.revenue),
          style: AppTextTheme.style(
            size: 13.5,
            weight: FontWeight.w800,
            color: AppColorData.textPrimary,
          ),
        ),
      ],
    ),
  );
}
