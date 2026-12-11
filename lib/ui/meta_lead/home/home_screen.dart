import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:cms/viewModel/crm_follow_up_view_model/crm_follow_up_viewmodel.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// Home: search, quick access tiles, today's numbers and the next
/// follow-ups. The old inbox board lives on at [RouterNames.inboxBoard].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    await Future.wait([
      context.read<LeadInboxViewModel>().loadPipeline(),
      context.read<CrmFollowUpViewModel>().load(),
    ]);
  }

  void _openSearch(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    context.read<CrmLeadViewModel>().setSearch(q);
    _search.clear();
    FocusScope.of(context).unfocus();
    context.go(RouterNames.metaLeads);
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<LeadInboxViewModel>();
    final fu = context.watch<CrmFollowUpViewModel>();
    final access = context.watch<AccessViewModel>();
    final p = inbox.pipeline;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _SearchBox(controller: _search, onSubmit: _openSearch),
          const SizedBox(height: 16),
          _TodayStrip(inbox: p, followUps: fu.all, loading: fu.loading),
          if (p != null && access.canRead(AccessMenu.leadInbox)) ...[
            const SizedBox(height: 22),
            _SectionTitle(
              'Lead Inbox',
              action: 'Open board',
              onAction: () => context.go(RouterNames.inboxBoard),
            ),
            const SizedBox(height: 10),
            _PipelineCard(pipeline: p),
          ],
          if (access.canWrite(AccessMenu.lead) ||
              access.canWrite(AccessMenu.customer)) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (access.canWrite(AccessMenu.lead))
                  Expanded(
                    child: _QuickAdd(
                      label: 'New lead',
                      icon: Icons.person_add_alt_1_rounded,
                      onTap: () => context.go(RouterNames.leadNew),
                    ),
                  ),
                if (access.canWrite(AccessMenu.lead) &&
                    access.canWrite(AccessMenu.customer))
                  const SizedBox(width: 10),
                if (access.canWrite(AccessMenu.customer))
                  Expanded(
                    child: _QuickAdd(
                      label: 'New customer',
                      icon: Icons.add_business_rounded,
                      onTap: () => context.go(RouterNames.customerNew),
                    ),
                  ),
              ],
            ),
          ],
          if (access.canRead(AccessMenu.followUps)) ...[
            const SizedBox(height: 24),
            _SectionTitle(
              'Upcoming Follow-ups',
              action: 'View all',
              onAction: () => context.go(RouterNames.metaLeadFollowUps),
            ),
            const SizedBox(height: 10),
            _FollowUpsCard(vm: fu),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ pieces

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmit,
      decoration: InputDecoration(
        hintText: 'Search leads by name, phone, company',
        prefixIcon: const Icon(Icons.search_rounded, size: 22),
        fillColor: Colors.white,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColorData.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColorData.divider),
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: AppTextTheme.style(
            size: 16.5,
            weight: FontWeight.w800,
            color: AppColorData.textPrimary,
          ),
        ),
      ),
      if (action != null)
        InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              action!,
              style: AppTextTheme.style(
                size: 13,
                weight: FontWeight.w700,
                color: AppColorData.primaryLight,
              ),
            ),
          ),
        ),
    ],
  );
}

/// Three numbers for today: new inbox leads, due today, overdue.
class _TodayStrip extends StatelessWidget {
  const _TodayStrip({
    required this.inbox,
    required this.followUps,
    required this.loading,
  });

  final InboxPipeline? inbox;
  final List<UpcomingFollowUp> followUps;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    String n(int? v) => v == null ? '–' : '$v';
    final known = !loading || followUps.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _stat(
              context,
              n(inbox?.stage(InboxStatus.newLead).count),
              'New leads',
              () => context.go(RouterNames.leadInbox),
            ),
            _divider(),
            _stat(
              context,
              known ? n(followUps.where((f) => f.daysToGo == 0).length) : '–',
              'Due today',
              () => context.go(RouterNames.metaLeadFollowUps),
            ),
            _divider(),
            _stat(
              context,
              known ? n(followUps.where((f) => f.daysToGo < 0).length) : '–',
              'Overdue',
              () => context.go(RouterNames.metaLeadFollowUps),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    margin: const EdgeInsets.symmetric(vertical: 4),
    color: Colors.white.withValues(alpha: 0.25),
  );

  Widget _stat(
    BuildContext context,
    String value,
    String label,
    VoidCallback onTap,
  ) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: AppTextTheme.style(
              size: 22,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.style(
              size: 12,
              weight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    ),
  );
}

class _QuickAdd extends StatelessWidget {
  const _QuickAdd({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: AppColorData.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: AppColorData.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.style(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: AppColorData.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The next few follow-ups (overdue first) with a calendar date block.
class _FollowUpsCard extends StatelessWidget {
  const _FollowUpsCard({required this.vm});

  final CrmFollowUpViewModel vm;

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final items = vm.all.where((f) => f.nextFollowUpDate != null).toList()
      ..sort((a, b) => a.nextFollowUpDate!.compareTo(b.nextFollowUpDate!));
    final shown = items.take(4).toList();

    Widget body;
    if (vm.loading && vm.all.isEmpty) {
      body = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    } else if (vm.error != null && vm.all.isEmpty) {
      body = _note(vm.error!, Icons.cloud_off_rounded);
    } else if (shown.isEmpty) {
      body = _note('No follow-ups planned.', Icons.event_available_rounded);
    } else {
      body = Column(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 74, color: AppColorData.divider),
            _row(context, shown[i]),
          ],
          const Divider(height: 1, color: AppColorData.divider),
          InkWell(
            onTap: () => context.go(RouterNames.metaLeadFollowUps),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  items.length > shown.length
                      ? 'View all ${items.length} follow-ups'
                      : 'View all follow-ups',
                  style: AppTextTheme.style(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppColorData.primaryLight,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColorData.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }

  Widget _note(String text, IconData icon) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: Row(
      children: [
        Icon(icon, color: AppColorData.textHint),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTextTheme.style(
              size: 13.5,
              color: AppColorData.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _row(BuildContext context, UpcomingFollowUp f) {
    final d = f.nextFollowUpDate!;
    final (Color c, String chip) = f.daysToGo < 0
        ? (AppColorData.danger, 'Overdue')
        : f.daysToGo == 0
        ? (AppColorData.warning, 'Today')
        : (AppColorData.primaryLight, 'Upcoming');
    final sub = [
      if ((f.code ?? '').isNotEmpty) f.code!,
      if ((f.companyName ?? '').isNotEmpty && f.companyName != f.name)
        f.companyName!,
    ].join(' · ');
    final detail = [
      if ((f.communicationTypeName ?? '').isNotEmpty) f.communicationTypeName!,
      if ((f.salesPersonName ?? '').isNotEmpty) f.salesPersonName!,
    ].join(' · ');
    return InkWell(
      onTap: () => context.go(
        f.entityType.toLowerCase().contains('lead')
            ? RouterNames.leadDetailsPath('${f.entityId}')
            : RouterNames.customerDetailsPath('${f.entityId}'),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Text(
                    _months[d.month - 1],
                    style: AppTextTheme.style(
                      size: 10,
                      weight: FontWeight.w800,
                      color: c,
                    ),
                  ),
                  Text(
                    '${d.day}',
                    style: AppTextTheme.style(
                      size: 19,
                      weight: FontWeight.w800,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                  Text(
                    _days[d.weekday - 1],
                    style: AppTextTheme.style(
                      size: 10,
                      color: AppColorData.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.style(
                            size: 14,
                            weight: FontWeight.w800,
                            color: AppColorData.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          chip,
                          style: AppTextTheme.style(
                            size: 10.5,
                            weight: FontWeight.w700,
                            color: c,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    _line(Icons.badge_outlined, sub),
                  ],
                  if (detail.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _line(Icons.chat_bubble_outline_rounded, detail),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 13, color: AppColorData.textHint),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.style(
            size: 12,
            color: AppColorData.textSecondary,
          ),
        ),
      ),
    ],
  );
}

/// Inbox stages as one stacked bar plus a legend.
/// Lead Inbox as a 2-column grid of stage boxes (no sideways scrolling), under
/// a stacked bar of the whole pipeline. Each box opens the board.
class _PipelineCard extends StatelessWidget {
  const _PipelineCard({required this.pipeline});

  final InboxPipeline pipeline;

  static const _colors = {
    InboxStatus.newLead: Color(0xFF2563EB),
    InboxStatus.assigned: Color(0xFFF59E0B),
    InboxStatus.contacted: Color(0xFF7C3AED),
    InboxStatus.converted: Color(0xFF16A34A),
    InboxStatus.notInterested: Color(0xFF94A3B8),
  };

  @override
  Widget build(BuildContext context) {
    final stages = [for (final s in InboxStatus.values) pipeline.stage(s)];
    final total = stages.fold<int>(0, (a, s) => a + s.count);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColorData.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  total == 0
                      ? 'No leads in the inbox yet'
                      : '$total leads in the inbox',
                  style: AppTextTheme.style(
                    size: 13,
                    weight: FontWeight.w700,
                    color: AppColorData.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: total == 0
                  ? const ColoredBox(color: AppColorData.divider)
                  : Row(
                      children: [
                        for (final s in stages)
                          if (s.count > 0)
                            Expanded(
                              flex: s.count,
                              child: ColoredBox(color: _colors[s.status]!),
                            ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              const gap = 10.0;
              final half = (c.maxWidth - gap) / 2;
              final odd = stages.length.isOdd;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (i, s) in stages.indexed)
                    SizedBox(
                      width: odd && i == stages.length - 1 ? c.maxWidth : half,
                      child: _StageBox(
                        label: s.status.label,
                        count: s.count,
                        color: _colors[s.status]!,
                        share: total == 0 ? 0 : s.count / total,
                        onTap: () => context.go(RouterNames.inboxBoard),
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
}

class _StageBox extends StatelessWidget {
  const _StageBox({
    required this.label,
    required this.count,
    required this.color,
    required this.share,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: 0.09),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: color,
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
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: AppTextTheme.style(
                size: 24,
                weight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 4,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
