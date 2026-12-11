import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_sections.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_sheets.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_widgets.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/export/csv_export.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';
import 'package:cms/viewModel/crm_dashboard_view_model/crm_dashboard_viewmodel.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';

enum _Section {
  overview('Overview'),
  pipeline('Pipeline'),
  team('Team'),
  revenue('Revenue'),
  customers('Customers');

  const _Section(this.label);
  final String label;
}

/// The web's Sales Dashboard: key numbers, pipeline, team, revenue and
/// customers. Every number, bar and row opens what is behind it.
class CrmDashboardScreen extends StatefulWidget {
  const CrmDashboardScreen({super.key});

  @override
  State<CrmDashboardScreen> createState() => _CrmDashboardScreenState();
}

class _CrmDashboardScreenState extends State<CrmDashboardScreen> {
  final _scroll = ScrollController();
  final _keys = {for (final s in _Section.values) s: GlobalKey()};
  _Section _current = _Section.overview;
  bool _jumping = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_track);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CrmDashboardViewModel>().load();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Highlights the section at the top of the screen while scrolling.
  void _track() {
    if (_jumping) return;
    _Section? best;
    for (final s in _Section.values) {
      final box = _keys[s]!.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy < 280) best = s;
    }
    if (best != null && best != _current) setState(() => _current = best!);
  }

  Future<void> _jump(_Section s) async {
    setState(() => _current = s);
    final ctx = _keys[s]!.currentContext;
    if (ctx == null) return;
    _jumping = true;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    _jumping = false;
  }

  // ------------------------------------------------------------ navigation

  void _openCustomers(CustomerPreset preset) {
    context.read<CrmCustomerViewModel>().applyFilter(
      CustomerFilter(preset: preset),
    );
    context.go(RouterNames.customers);
  }

  Future<void> _openLeads([String? stage]) async {
    final vm = context.read<CrmLeadViewModel>();
    int? id;
    if (stage != null) {
      await vm.ensureLookups();
      id = vm.lookups.stages
          .where((s) => s.name.toLowerCase() == stage.toLowerCase())
          .firstOrNull
          ?.id;
    }
    vm.applyFilter(LeadFilter(stageId: id));
    if (mounted) context.go(RouterNames.metaLeads);
  }

  String _teamPeriod(CrmDashboardViewModel vm) {
    final (from, to) = vm.teamDates;
    return from == to
        ? dayMonthYear(from)
        : '${dayMonth(from)} – ${dayMonthYear(to)}';
  }

  Future<void> _export(CrmDashboardViewModel vm) async {
    final d = vm.data;
    if (d == null) return;
    final pay = d.payments;
    final t = d.temperature;
    final rows = <List<String>>[
      for (final k in d.kpis) ['Key numbers', k.label, k.value, k.change ?? ''],
      if (d.funnel != null)
        for (final (_, label, v) in d.funnel!.stages)
          ['Sales funnel (30 days)', label, '$v', ''],
      if (t != null) ...[
        ['Open leads', 'Hot', '${t.hot}', ''],
        ['Open leads', 'Warm', '${t.warm}', ''],
        ['Open leads', 'Cold', '${t.cold}', ''],
      ],
      for (final m in vm.team?.members ?? const <TeamMember>[])
        [
          'Sales productivity',
          m.name,
          '${m.visited}',
          'Comms ${m.communications} · Demos ${m.demos} · Trials ${m.trials} · '
              'Agreements ${m.agreements} · Onboarded ${m.onboarded} · '
              'Leads ${m.leadsHandled}',
        ],
      for (final r in d.revenue)
        [
          'Revenue by month',
          '${monthShort(r.month)} ${r.month.year}',
          '${r.value}',
          '',
        ],
      for (final p in d.products)
        ['Revenue by product', p.name, '${p.revenue}', '${p.percent}%'],
      if (pay != null) ...[
        [
          'Collections',
          'Outstanding',
          '${pay.outstanding}',
          '${pay.outstandingInvoices} invoices',
        ],
        [
          'Collections',
          'Overdue',
          '${pay.overdue}',
          '${pay.overdueInvoices} invoices',
        ],
      ],
      for (final c in d.cities)
        ['Top cities', c.city, '${c.total}', '${c.active} active'],
      for (final (i, c) in d.topCustomers.indexed)
        [
          'Top customers',
          '${i + 1}. ${c.name}',
          '${c.revenue}',
          [c.city, c.products.join(', ')].whereType<String>().join(' · '),
        ],
    ];
    try {
      await shareCsv('SalesDashboard', [
        'Section',
        'Item',
        'Value',
        'Detail',
      ], rows);
    } catch (_) {
      if (mounted) AppToast.error(context, 'Could not export the dashboard.');
    }
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmDashboardViewModel>();
    final d = vm.data;
    if (d == null) {
      if (vm.error != null) {
        return ErrorState(message: vm.error!, onRetry: vm.load);
      }
      return const LoadingState(message: 'Loading dashboard…');
    }
    return Column(
      children: [
        _TopBar(
          current: _current,
          onJump: _jump,
          updated: vm.updatedAt,
          loading: vm.loading,
          onRefresh: vm.load,
          onExport: () => _export(vm),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (d.failed.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Could not load: ${d.failed.join(', ')}. '
                        'Pull down to retry.',
                        style: AppTextTheme.style(
                          size: 12.5,
                          color: AppColorData.warning,
                        ),
                      ),
                    ),
                  KeyedSubtree(
                    key: _keys[_Section.overview],
                    child: _Overview(kpis: d.kpis, onOpen: _openCustomers),
                  ),
                  KeyedSubtree(
                    key: _keys[_Section.pipeline],
                    child: _Pipeline(
                      funnel: d.funnel,
                      temperature: d.temperature,
                      onLeads: _openLeads,
                      onDrill: (metric, label) => showDrillSheet(
                        context,
                        title: '$label · last 30 days',
                        query: vm.funnelQuery(metric),
                      ),
                    ),
                  ),
                  KeyedSubtree(
                    key: _keys[_Section.team],
                    child: DashTeam(vm: vm, periodLabel: _teamPeriod(vm)),
                  ),
                  KeyedSubtree(
                    key: _keys[_Section.revenue],
                    child: DashRevenue(data: d),
                  ),
                  KeyedSubtree(
                    key: _keys[_Section.customers],
                    child: DashCustomers(data: d),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------- top bar

class _TopBar extends StatefulWidget {
  const _TopBar({
    required this.current,
    required this.onJump,
    required this.updated,
    required this.loading,
    required this.onRefresh,
    required this.onExport,
  });

  final _Section current;
  final ValueChanged<_Section> onJump;
  final DateTime? updated;
  final bool loading;
  final VoidCallback onRefresh;
  final VoidCallback onExport;

  @override
  State<_TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<_TopBar> {
  final _chips = {for (final s in _Section.values) s: GlobalKey()};

  @override
  void didUpdateWidget(_TopBar old) {
    super.didUpdateWidget(old);
    if (old.current == widget.current) return;
    // Keep the highlighted chip on screen while the page scrolls.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _chips[widget.current]!.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.current;
    final loading = widget.loading;
    final updated = widget.updated;
    return Container(
      color: AppColorData.pageBg,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  loading
                      ? 'Refreshing…'
                      : updated == null
                      ? ''
                      : 'Updated ${AppFormat.timeAgo(updated)}',
                  style: AppTextTheme.style(
                    size: 12,
                    color: AppColorData.textSecondary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                visualDensity: VisualDensity.compact,
                onPressed: loading ? null : widget.onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 20),
              ),
              TextButton.icon(
                onPressed: widget.onExport,
                icon: const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export'),
              ),
            ],
          ),
          const SizedBox(height: 2),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final s in _Section.values)
                  Padding(
                    key: _chips[s],
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(s.label),
                      selected: s == current,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => widget.onJump(s),
                      labelStyle: AppTextTheme.style(
                        size: 12.5,
                        weight: FontWeight.w700,
                        color: s == current
                            ? Colors.white
                            : AppColorData.textSecondary,
                      ),
                      selectedColor: AppColorData.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: s == current
                            ? AppColorData.primary
                            : AppColorData.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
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

// ------------------------------------------------------------------ overview

class _Overview extends StatelessWidget {
  const _Overview({required this.kpis, required this.onOpen});

  final List<DashKpi> kpis;
  final ValueChanged<CustomerPreset> onOpen;

  static const _look = {
    'live': (Icons.verified_rounded, AppColorData.success),
    'pilot': (Icons.rocket_launch_rounded, AppColorData.warning),
    'negotiation': (Icons.forum_rounded, Color(0xFF6366F1)),
    'discontinued': (Icons.logout_rounded, Color(0xFF64748B)),
  };

  @override
  Widget build(BuildContext context) {
    if (kpis.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashSectionHead(
          icon: Icons.dashboard_rounded,
          color: AppColorData.primary,
          title: 'Overview',
          hint: 'Tap a card to see those customers',
        ),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 600 ? 2 : 1;
            final w = (c.maxWidth - 12 * (cols - 1)) / cols;
            return Wrap(
              spacing: 12,
              children: [
                for (final k in kpis)
                  SizedBox(
                    width: w,
                    child: _KpiCard(
                      kpi: k,
                      icon: (_look[k.key] ?? _look['live']!).$1,
                      color: (_look[k.key] ?? _look['live']!).$2,
                      onTap: k.preset == null ? null : () => onOpen(k.preset!),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.kpi,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final DashKpi kpi;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  Widget _number(
    String label,
    String value,
    String? hint,
    String? change,
    bool up,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: AppTextTheme.style(
          size: 12,
          weight: FontWeight.w600,
          color: AppColorData.textSecondary,
        ),
      ),
      const SizedBox(height: 2),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            value,
            style: AppTextTheme.style(
              size: 26,
              weight: FontWeight.w800,
              color: AppColorData.textPrimary,
            ),
          ),
          if (change != null)
            ChangePill(
              change: change,
              up: up,
              goodWhenUp: kpi.key != 'discontinued',
            ),
        ],
      ),
      if (hint != null)
        Text(
          hint,
          style: AppTextTheme.style(size: 11.5, color: AppColorData.textHint),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColorData.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kpi.label,
                      style: AppTextTheme.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: AppColorData.textPrimary,
                      ),
                    ),
                  ),
                  if (kpi.tooltip != null)
                    Tooltip(
                      message: kpi.tooltip!,
                      triggerMode: TooltipTriggerMode.tap,
                      showDuration: const Duration(seconds: 5),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColorData.textHint,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (kpi.split != null)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _number(
                          'Live',
                          kpi.value,
                          kpi.hint,
                          kpi.change,
                          kpi.up,
                        ),
                      ),
                      const VerticalDivider(width: 20),
                      Expanded(
                        child: _number(
                          kpi.split!.label,
                          kpi.split!.value,
                          kpi.split!.hint,
                          kpi.split!.change,
                          kpi.split!.up,
                        ),
                      ),
                    ],
                  ),
                )
              else
                _number('Total', kpi.value, kpi.hint, kpi.change, kpi.up),
              if (kpi.spark.length > 1) ...[
                const SizedBox(height: 8),
                Sparkline(values: kpi.spark, color: color),
              ],
              if (onTap != null) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'View customers',
                      style: AppTextTheme.style(
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColorData.primaryLight,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColorData.primaryLight,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

// ------------------------------------------------------------------ pipeline

class _Pipeline extends StatelessWidget {
  const _Pipeline({
    required this.funnel,
    required this.temperature,
    required this.onLeads,
    required this.onDrill,
  });

  final SalesFunnel? funnel;
  final LeadTemperature? temperature;
  final Future<void> Function([String? stage]) onLeads;
  final void Function(String metric, String label) onDrill;

  static List<(String, int, Color)> _temps(LeadTemperature t) => [
    ('Hot', t.hot, AppColorData.danger),
    ('Warm', t.warm, AppColorData.warning),
    ('Cold', t.cold, AppColorData.info),
  ];

  Widget _funnel(SalesFunnel f) {
    final stages = f.stages;
    final maxV = stages.map((s) => s.$3).fold<int>(1, (a, b) => b > a ? b : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (metric, label, v)) in stages.indexed) ...[
          if (i == 1)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 2),
              child: Text(
                'STAGE OUTCOMES',
                style: AppTextTheme.style(
                  size: 10.5,
                  weight: FontWeight.w800,
                  color: AppColorData.textHint,
                ).copyWith(letterSpacing: 0.8),
              ),
            ),
          BarRow(
            label: i == 0
                ? '$label (${f.freshVisit} fresh · ${f.revisit} revisit)'
                : label,
            value: '$v',
            fraction: v / maxV,
            color: dashIndigo[i],
            colorTo: dashIndigo[(i + 1).clamp(0, 4)],
            note: i == 0
                ? '${f.communications} comms'
                : stages[i - 1].$3 == 0
                ? '—'
                : '${(v / stages[i - 1].$3 * 100).round()}% of prev.',
            onTap: v > 0 ? () => onDrill(metric, label) : null,
          ),
        ],
      ],
    );
  }

  Widget _temperature(LeadTemperature t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 12,
          child: Row(
            children: [
              for (final (_, n, c) in _temps(t))
                if (n > 0)
                  Expanded(
                    flex: n,
                    child: ColoredBox(color: c),
                  ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      for (final (label, n, c) in _temps(t))
        InkWell(
          onTap: () => onLeads(label),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextTheme.style(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '$n',
                  style: AppTextTheme.style(
                    size: 14,
                    weight: FontWeight.w800,
                    color: AppColorData.textPrimary,
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    '${(n / t.total * 100).round()}%',
                    textAlign: TextAlign.end,
                    style: AppTextTheme.style(
                      size: 12,
                      color: AppColorData.textHint,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColorData.textHint,
                ),
              ],
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final f = funnel;
    final t = temperature;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashSectionHead(
          icon: Icons.filter_alt_rounded,
          color: Color(0xFF6366F1),
          title: 'Pipeline',
          hint: 'Where leads are, and how many move to the next stage',
        ),
        if (f != null)
          DashCard(
            title: 'Sales funnel',
            subtitle:
                'Last 30 days · visits are logged activity; the four stages '
                'are outcomes',
            trailing: f.visited == 0
                ? null
                : HeadStat(
                    value: '${(f.live / f.visited * 100).round()}%',
                    label: 'Visit → Live',
                  ),
            child: f.isEmpty
                ? DashEmpty(
                    'No visits or stage changes logged in the last 30 days.',
                    action: 'Go to leads',
                    onAction: onLeads,
                  )
                : _funnel(f),
          ),
        if (t != null)
          DashCard(
            title: 'Open leads by temperature',
            subtitle: 'All open leads, as of today',
            trailing: HeadStat(
              value: '${t.total}',
              label: 'open leads',
              onTap: onLeads,
            ),
            child: t.total == 0
                ? const DashEmpty('No open leads yet.')
                : _temperature(t),
          ),
      ],
    );
  }
}
