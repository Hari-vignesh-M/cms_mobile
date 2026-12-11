import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/dashboard/dashboard_widgets.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_dashboard_view_model/crm_dashboard_viewmodel.dart';

/// The leads and customers behind one number, searchable and paged; tap a
/// row to open it.
Future<void> showDrillSheet(
  BuildContext context, {
  required String title,
  required DrillQuery query,
}) =>
    showAppSheet<void>(context, (_) => _DrillSheet(title: title, query: query));

class _DrillSheet extends StatefulWidget {
  const _DrillSheet({required this.title, required this.query});
  final String title;
  final DrillQuery query;

  @override
  State<_DrillSheet> createState() => _DrillSheetState();
}

class _DrillSheetState extends State<_DrillSheet> {
  final _search = TextEditingController();
  Timer? _debounce;
  int _page = 1;
  DrillPage? _data;
  bool _loading = true;
  String? _error;
  static const _limit = 10;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await context.read<CrmDashboardViewModel>().drill(
        widget.query,
        page: _page,
        search: _search.text.trim(),
        limit: _limit,
      );
      if (mounted) setState(() => _data = d);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load the records.');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _open(DrillItem i) {
    Navigator.pop(context);
    context.go(
      i.isLead
          ? RouterNames.leadDetailsPath('${i.entityId}')
          : RouterNames.customerDetailsPath('${i.entityId}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.query;
    final pages = _data == null
        ? 1
        : ((_data!.total + _limit - 1) ~/ _limit).clamp(1, 9999);
    final period = q.date != null
        ? dayMonthYear(q.date!)
        : '${dayMonth(q.from)} – ${dayMonthYear(q.to)}';
    return AppSheetFrame(
      title: widget.title,
      subtitle: '$period · ${_data?.total ?? '…'} records',
      padBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (_) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  _page = 1;
                  _load();
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search name or detail…',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
            ),
          ),
          if (_loading && _data == null)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            )
          else if (_error != null)
            DashEmpty(_error!, action: 'Retry', onAction: _load)
          else if (_data!.items.isEmpty)
            const DashEmpty('No records found')
          else
            Opacity(
              opacity: _loading ? 0.5 : 1,
              child: Column(
                children: [
                  for (final i in _data!.items)
                    ListTile(
                      onTap: () => _open(i),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      leading: InitialsAvatar(name: i.name, size: 38),
                      title: Text(
                        i.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 14,
                          weight: FontWeight.w700,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        [
                          i.entityType,
                          if (i.date != null) dayMonthYear(i.date!),
                          if (i.detail != null && i.detail != i.name) i.detail!,
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 12,
                          color: AppColorData.textSecondary,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColorData.textHint,
                      ),
                    ),
                ],
              ),
            ),
          if (pages > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _page > 1 && !_loading
                        ? () {
                            _page--;
                            _load();
                          }
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(
                    '$_page / $pages',
                    style: AppTextTheme.style(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: _page < pages && !_loading
                        ? () {
                            _page++;
                            _load();
                          }
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One salesperson against the team average (the web's person drawer).
Future<void> showPersonSheet(
  BuildContext context, {
  required TeamMember person,
  required List<TeamMember> team,
  required String periodLabel,
}) => showAppSheet<void>(
  context,
  (_) => _PersonSheet(person: person, team: team, periodLabel: periodLabel),
);

class _PersonSheet extends StatefulWidget {
  const _PersonSheet({
    required this.person,
    required this.team,
    required this.periodLabel,
  });
  final TeamMember person;
  final List<TeamMember> team;
  final String periodLabel;

  @override
  State<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<_PersonSheet> {
  late final CrmDashboardViewModel _vm = context.read<CrmDashboardViewModel>();
  late final Future<DrillPage>? _recent = widget.person.userId == null
      ? null
      : _vm.drill(
          _vm.teamQuery('leadsHandled', userId: widget.person.userId),
          limit: 6,
        );

  double _avg(TeamMetric m) => widget.team.isEmpty
      ? 0
      : widget.team.fold<int>(0, (a, p) => a + p.metric(m)) /
            widget.team.length;

  void _drill(String metric, String label, {DateTime? date}) {
    final p = widget.person;
    if (p.userId == null) return;
    showDrillSheet(
      context,
      title: '${p.name} · $label',
      query: _vm.teamQuery(metric, userId: p.userId, date: date),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final teamVisits = _avg(TeamMetric.visits);
    final teamDemoRate = teamVisits == 0
        ? 0
        : (_avg(TeamMetric.demos) / teamVisits * 100).round();
    final funnel = [
      TeamMetric.visits,
      TeamMetric.demos,
      TeamMetric.trials,
      TeamMetric.agreements,
      TeamMetric.live,
    ];
    final maxF = [
      for (final m in funnel) ...[p.metric(m).toDouble(), _avg(m)],
    ].fold<double>(1, (a, b) => b > a ? b : a);

    return AppSheetFrame(
      title: p.name,
      subtitle: '${widget.periodLabel} · compared with the team average',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in TeamMetric.values)
                    SizedBox(
                      width: w,
                      child: _Stat(
                        label: m.label,
                        value: '${p.metric(m)}',
                        vs: (p.metric(m) - _avg(m)).round(),
                        onTap: m.drill != null && p.metric(m) > 0
                            ? () => _drill(m.drill!, m.label)
                            : null,
                      ),
                    ),
                  SizedBox(
                    width: w,
                    child: _Stat(
                      label: 'Visit → Demo',
                      value: '${p.visitToDemo}%',
                      note: 'Team $teamDemoRate%',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          _title('Funnel vs team average'),
          for (final (i, m) in funnel.indexed)
            BarRow(
              label: m.label,
              value: '${p.metric(m)}',
              fraction: p.metric(m) / maxF,
              marker: _avg(m) / maxF,
              color: dashIndigo[i],
              onTap: m.drill != null && p.metric(m) > 0
                  ? () => _drill(m.drill!, m.label)
                  : null,
            ),
          Row(
            children: [
              Container(width: 2, height: 12, color: AppColorData.textPrimary),
              const SizedBox(width: 6),
              Text(
                'Team average',
                style: AppTextTheme.style(
                  size: 11.5,
                  color: AppColorData.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _title('Daily visits'),
          if (p.days.isEmpty)
            const DashEmpty('No visits logged in this period.')
          else
            TapBars(
              height: 90,
              values: [for (final d in p.days) d.visited],
              labels: [for (final d in p.days) '${d.date.day}'],
              color: AppColorData.primaryLight,
              describe: (i) =>
                  '${dayMonth(p.days[i].date)}: ${p.days[i].visited} visits',
              onOpen: (i) => _drill('visited', 'Visits', date: p.days[i].date),
            ),
          const SizedBox(height: 18),
          FutureBuilder<DrillPage>(
            future: _recent,
            builder: (context, snap) {
              final d = snap.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: _title('Recently worked')),
                      if ((d?.total ?? 0) > 0)
                        TextButton(
                          onPressed: () =>
                              _drill('leadsHandled', 'Leads handled'),
                          child: Text('All ${d!.total}'),
                        ),
                    ],
                  ),
                  if (snap.connectionState != ConnectionState.done &&
                      _recent != null)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    )
                  else if (d == null || d.items.isEmpty)
                    const DashEmpty(
                      'No leads or customers worked in this period.',
                    )
                  else
                    for (final i in d.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                i.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextTheme.style(
                                  size: 13.5,
                                  weight: FontWeight.w600,
                                  color: AppColorData.textPrimary,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColorData.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                i.entityType,
                                style: AppTextTheme.style(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: AppColorData.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              i.date == null ? '—' : dayMonth(i.date!),
                              style: AppTextTheme.style(
                                size: 12,
                                color: AppColorData.textHint,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _title(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      t,
      style: AppTextTheme.style(
        size: 14,
        weight: FontWeight.w800,
        color: AppColorData.textPrimary,
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.vs,
    this.note,
    this.onTap,
  });

  final String label;
  final String value;
  final int? vs;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (String text, Color c) = vs == null
        ? (note ?? '', AppColorData.textHint)
        : vs == 0
        ? ('Same as avg', AppColorData.textHint)
        : vs! > 0
        ? ('+$vs vs avg', AppColorData.success)
        : ('$vs vs avg', AppColorData.danger);
    return Material(
      color: AppColorData.pageBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 11,
                  weight: FontWeight.w600,
                  color: AppColorData.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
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
                  ),
                  if (onTap != null) ...[
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColorData.textHint,
                    ),
                  ],
                ],
              ),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: c,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
