import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_page_header.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_status_badge.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_demo_card.dart';
import 'package:cms/ui/meta_lead/widgets/demo_dialogs.dart';
import 'package:cms/ui/meta_lead/widgets/tab_chips.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_demo_viewmodel.dart';

class DemoScheduleScreen extends StatefulWidget {
  const DemoScheduleScreen({super.key});

  @override
  State<DemoScheduleScreen> createState() => _DemoScheduleScreenState();
}

class _DemoScheduleScreenState extends State<DemoScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaLeadDemoViewModel>().ensureLoaded();
    });
  }

  void _toast(ActionResult r) {
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  Future<void> _schedule() async {
    final vm = context.read<MetaLeadDemoViewModel>();
    final leads = await vm.leadOptions();
    if (!mounted) return;
    final input = await showScheduleDemoDialog(
      context,
      leadOptions: leads,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(
      await vm.schedule(
        leadId: input.leadId,
        scheduledAt: input.at,
        assignedTo: input.assignedTo,
        remarks: input.remarks,
      ),
    );
  }

  Future<void> _reschedule(LeadDemo d) async {
    final vm = context.read<MetaLeadDemoViewModel>();
    final input = await showScheduleDemoDialog(
      context,
      existing: d,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(await vm.reschedule(d, input.at, input.remarks));
  }

  Future<void> _status(LeadDemo d) async {
    final vm = context.read<MetaLeadDemoViewModel>();
    final input = await showDemoStatusDialog(context, d);
    if (input == null || !mounted) return;
    _toast(await vm.updateStatus(d, input.status, input.remarks));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaLeadDemoViewModel>();
    final pad = AppResponsive.pagePadding(context);

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: vm.reload,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              pad,
              pad,
              pad,
              pad + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(vm),
                    const SizedBox(height: 12),
                    if (vm.missedCount > 0) ...[
                      _MissedBanner(count: vm.missedCount),
                      const SizedBox(height: 16),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TabChips(
                          items: [
                            TabChipItem(
                              'Upcoming',
                              vm.countOf(DemoTab.upcoming),
                              color: AppColorData.info,
                            ),
                            TabChipItem(
                              'Completed',
                              vm.countOf(DemoTab.completed),
                              color: AppColorData.success,
                            ),
                            TabChipItem(
                              'Cancelled',
                              vm.countOf(DemoTab.cancelled),
                              color: AppColorData.textSecondary,
                            ),
                          ],
                          selected: vm.tab.index,
                          onSelected: (i) => vm.setTab(DemoTab.values[i]),
                        ),
                        ListSearchField(
                          hint: 'Search lead, location or host',
                          onChanged: vm.setSearch,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _body(vm),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (vm.isActionBusy || (vm.isBusy && vm.demos.isNotEmpty))
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
      ],
    );
  }

  Widget _header(MetaLeadDemoViewModel vm) {
    final onAdd = vm.state == ViewState.busy ? null : _schedule;
    if (AppResponsive.isMobile(context)) {
      return Row(
        children: [
          Expanded(
            child: Text(
              'Upcoming and completed demos',
              style: AppTextTheme.style(
                size: 13,
                weight: FontWeight.w700,
                color: AppColorData.textSecondary,
              ),
            ),
          ),
          AppTonalButton(
            label: 'Schedule',
            icon: Icons.add_rounded,
            onPressed: onAdd,
          ),
        ],
      );
    }
    return PageHeader(
      title: 'Demo Schedule',
      subtitle: 'Upcoming and completed product demos',
      actions: [
        AppButton(
          label: 'Schedule Demo',
          compact: true,
          icon: Icons.add_rounded,
          onPressed: onAdd,
        ),
      ],
    );
  }

  Widget _body(MetaLeadDemoViewModel vm) {
    if (vm.demos.isEmpty) {
      if (vm.state == ViewState.error) {
        return ErrorState(message: vm.errorMsg, onRetry: vm.reload);
      }
      if (vm.state != ViewState.success) {
        return const LoadingState(message: 'Loading demos…');
      }
    }
    final items = vm.visible;
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.event_busy_rounded,
        title: vm.search.isNotEmpty
            ? 'No demos match your search'
            : 'No ${vm.tab.label.toLowerCase()} demos',
        message: vm.tab == DemoTab.upcoming && vm.search.isEmpty
            ? 'Schedule a demo to see it here.'
            : null,
        action: vm.tab == DemoTab.upcoming && vm.search.isEmpty
            ? AppButton(
                label: 'Schedule Demo',
                icon: Icons.add_rounded,
                onPressed: _schedule,
              )
            : null,
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 2 : 1;
        const gap = 16.0;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final d in items)
              SizedBox(
                width: w,
                child: _DemoCard(
                  demo: d,
                  onOpen: () =>
                      context.go(RouterNames.leadDetailsPath(d.leadId)),
                  onReschedule: () => _reschedule(d),
                  onStatus: () => _status(d),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MissedBanner extends StatelessWidget {
  const _MissedBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColorData.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColorData.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColorData.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count demo${count == 1 ? ' has' : 's have'} passed without an update. Mark ${count == 1 ? 'it' : 'them'} completed or cancelled.',
              style: AppTextTheme.style(
                size: 12.5,
                weight: FontWeight.w600,
                color: AppColorData.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.demo,
    required this.onOpen,
    required this.onReschedule,
    required this.onStatus,
  });

  final LeadDemo demo;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;
  final VoidCallback onStatus;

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

  Widget _info(IconData icon, String text, Color color) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            gradient: AppGradients.fill(color),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 13, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.style(
              size: 12.5,
              weight: FontWeight.w600,
              color: AppColorData.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final color = demoStatusColor(demo);
    final badge = _badgeColors(demo);
    final open = demo.status == DemoStatus.scheduled;
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: demo.isMissed
          ? AppColorData.danger.withValues(alpha: 0.4)
          : AppColorData.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: badge,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      _months[demo.scheduledAt.month - 1],
                      style: AppTextTheme.style(
                        size: 10.5,
                        weight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${demo.scheduledAt.day}',
                      style: AppTextTheme.style(
                        size: 22,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: onOpen,
                      child: Text(
                        demo.leadName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.style(
                          size: 14.5,
                          weight: FontWeight.w800,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _info(
                      Icons.schedule_rounded,
                      AppFormat.time(demo.scheduledAt),
                      AppColorData.info,
                    ),
                    _info(
                      Icons.location_on_rounded,
                      demo.leadLocation,
                      const Color(0xFFEC4899),
                    ),
                    _info(
                      Icons.support_agent_rounded,
                      'Conducted by ${demo.assignedTo}',
                      AppColorData.success,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: demoStatusLabel(demo),
                color: color,
                dense: true,
              ),
            ],
          ),
          if (demo.remarks.isNotEmpty || demo.rescheduleCount > 0) ...[
            const SizedBox(height: 12),
            if (demo.remarks.isNotEmpty)
              Text(
                demo.remarks,
                style: AppTextTheme.style(
                  size: 12,
                  color: AppColorData.textSecondary,
                  height: 1.4,
                ),
              ),
            if (demo.rescheduleCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Rescheduled ${demo.rescheduleCount}×',
                style: AppTextTheme.style(
                  size: 11,
                  color: AppColorData.textHint,
                ),
              ),
            ],
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppTonalButton(
                label: 'View lead',
                icon: Icons.person_search_rounded,
                color: AppColorData.info,
                onPressed: onOpen,
              ),
              if (open) ...[
                AppTonalButton(
                  label: 'Reschedule',
                  icon: Icons.update_rounded,
                  color: const Color(0xFFD97706),
                  onPressed: onReschedule,
                ),
                AppTonalButton(
                  label: 'Update status',
                  icon: Icons.fact_check_rounded,
                  color: AppColorData.success,
                  onPressed: onStatus,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Gradient of the date badge: orange for upcoming demos, green once done,
/// red when overdue for an update, grey when cancelled.
List<Color> _badgeColors(LeadDemo d) {
  if (d.isMissed) return const [Color(0xFFDC2626), Color(0xFFF97316)];
  switch (d.status) {
    case DemoStatus.scheduled:
      return const [Color(0xFFF59E0B), Color(0xFFF97316)];
    case DemoStatus.completed:
      return const [Color(0xFF16A34A), Color(0xFF0D9488)];
    case DemoStatus.cancelled:
      return const [Color(0xFF94A3B8), Color(0xFF64748B)];
  }
}
