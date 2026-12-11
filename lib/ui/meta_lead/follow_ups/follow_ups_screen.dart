import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_calendar_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/follow_ups/follow_up_card.dart';
import 'package:cms/ui/meta_lead/follow_ups/follow_up_filter_sheet.dart';
import 'package:cms/ui/meta_lead/follow_ups/reminder_sheets.dart';
import 'package:cms/ui/meta_lead/follow_ups/follow_up_details_sheet.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_follow_up_view_model/crm_follow_up_viewmodel.dart';

/// Follow-ups tab: the web's Upcoming Follow-ups. Pick a period, filter by
/// due state / type / sales person, open the lead or customer, and send
/// reminders to the selected rows.
class FollowUpsScreen extends StatefulWidget {
  const FollowUpsScreen({super.key});

  @override
  State<FollowUpsScreen> createState() => _FollowUpsScreenState();
}

class _FollowUpsScreenState extends State<FollowUpsScreen> {
  late final TextEditingController _search = TextEditingController(
    text: context.read<CrmFollowUpViewModel>().filter.search,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CrmFollowUpViewModel>().load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickPeriod(FollowUpPeriod p) async {
    final vm = context.read<CrmFollowUpViewModel>();
    if (p != FollowUpPeriod.custom) {
      await vm.setQuery(FollowUpQuery(period: p));
      return;
    }
    final now = DateTime.now();
    final r = await CommonCalendarSheet.pickRange(
      context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (r != null) {
      await vm.setQuery(FollowUpQuery(period: p, from: r.start, to: r.end));
    }
  }

  Future<void> _filters() async {
    final vm = context.read<CrmFollowUpViewModel>();
    final next = await showFollowUpFilterSheet(
      context,
      filter: vm.filter,
      salesPeople: vm.salesPeople,
      statuses: {
        for (final f in vm.all)
          if (f.followUpStatus != null) f.followUpStatus!,
      }.toList()..sort(),
    );
    if (next != null) vm.setFilter(next);
  }

  Future<void> _sendReminder(List<UpcomingFollowUp> items) async {
    final request = await showReminderSheet(context, items: items);
    if (request == null || !mounted) return;
    final n = items.length;
    final to = [
      if (request.sendToSalesPerson) 'the sales person${n > 1 ? 's' : ''}',
      if (request.extra != ExtraRecipient.none) 'the extra recipient',
    ].join(' and ');
    final channels = [
      if (request.sendWhatsApp) 'WhatsApp',
      if (request.sendEmail) 'email',
    ].join(' and ');
    final ok = await showConfirmDialog(
      context,
      title: 'Send reminder now?',
      message:
          'This sends a $channels reminder for ${n == 1 ? items.first.name : '$n follow-ups'} to $to. It cannot be undone.',
      confirmLabel: 'Send',
      icon: Icons.send_rounded,
    );
    if (!ok || !mounted) return;
    final r = await context.read<CrmFollowUpViewModel>().send(request);
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  void _openRecord(UpcomingFollowUp f) => context.go(
    f.isLead
        ? RouterNames.leadDetailsPath('${f.entityId}')
        : RouterNames.customerDetailsPath('${f.entityId}'),
  );

  bool get _canSend =>
      context.read<AccessViewModel>().canWrite(AccessMenu.followUps);

  /// Tapping a follow-up opens its details and reminder history (as on the
  /// web); the lead or customer is one more tap away.
  Future<void> _open(UpcomingFollowUp f) async {
    final a = await showFollowUpDetailsSheet(context, f, canSend: _canSend);
    if (!mounted || a == null) return;
    switch (a) {
      case FollowUpDetailsAction.sendReminder:
        await _sendReminder([f]);
      case FollowUpDetailsAction.openRecord:
        _openRecord(f);
    }
  }

  /// The web row's ... menu.
  Future<void> _actions(UpcomingFollowUp f) async {
    final r = await showActionSheet<String>(
      context,
      title: f.name,
      subtitle: [f.entityType, f.code].whereType<String>().join(' · '),
      actions: [
        if (_canSend)
          const SheetAction('send', 'Send reminder', Icons.send_rounded),
        const SheetAction(
          'details',
          'Details and reminder history',
          Icons.history_rounded,
        ),
        SheetAction(
          'open',
          f.isLead ? 'Open lead' : 'Open customer',
          Icons.open_in_new_rounded,
        ),
      ],
    );
    if (!mounted || r == null) return;
    switch (r) {
      case 'send':
        await _sendReminder([f]);
      case 'details':
        await _open(f);
      case 'open':
        _openRecord(f);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmFollowUpViewModel>();
    final items = vm.visible;
    final filtered =
        vm.filter.activeCount > 0 || vm.filter.search.trim().isNotEmpty;

    Widget status = const SizedBox.shrink();
    if (vm.loading && vm.all.isEmpty) {
      status = const LoadingState(message: 'Loading follow-ups…');
    } else if (vm.error != null && vm.all.isEmpty) {
      status = ErrorState(message: vm.error!, onRetry: vm.load);
    } else if (items.isEmpty) {
      status = EmptyState(
        title: 'No follow-ups',
        message: filtered
            ? 'Nothing matches these filters.'
            : 'Nothing is due in this period.',
        icon: Icons.event_available_outlined,
        image: null,
        action: filtered
            ? AppOutlineButton(
                label: 'Clear filters',
                onPressed: () {
                  _search.clear();
                  vm.setFilter(const FollowUpFilter());
                },
              )
            : null,
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: items.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return _Top(
                    vm: vm,
                    search: _search,
                    onPeriod: _pickPeriod,
                    onFilters: _filters,
                    status: status,
                    visibleCount: items.length,
                  );
                }
                final f = items[i - 1];
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: FollowUpCard(
                    item: f,
                    selected: vm.selected.contains(f.key),
                    onTap: () => _open(f),
                    onToggle: () => vm.toggle(f),
                    onMenu: () => _actions(f),
                    onCall: f.phone == null
                        ? null
                        : () => callLead(context, f.phone!, name: f.name),
                  ),
                );
              },
            ),
          ),
        ),
        if (vm.selected.isNotEmpty &&
            context.watch<AccessViewModel>().canWrite(AccessMenu.followUps))
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColorData.border)),
              ),
              child: Row(
                children: [
                  TextButton(
                    onPressed: vm.clearSelection,
                    child: Text('Clear (${vm.selected.length})'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      label: 'Send reminder',
                      icon: Icons.send_rounded,
                      loading: vm.sending,
                      expand: true,
                      onPressed: vm.sending
                          ? null
                          : () => _sendReminder(vm.selectedItems),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({
    required this.vm,
    required this.search,
    required this.onPeriod,
    required this.onFilters,
    required this.status,
    required this.visibleCount,
  });

  final CrmFollowUpViewModel vm;
  final TextEditingController search;
  final ValueChanged<FollowUpPeriod> onPeriod;
  final VoidCallback onFilters;
  final Widget status;
  final int visibleCount;

  @override
  Widget build(BuildContext context) {
    final q = vm.query;
    String periodLabel(FollowUpPeriod p) =>
        p == FollowUpPeriod.custom && q.period == p && q.from != null
        ? '${AppFormat.date(q.from!)} – ${AppFormat.date(q.to ?? q.from!)}'
        : p.label;
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final p in FollowUpPeriod.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(periodLabel(p)),
                    selected: q.period == p,
                    showCheckmark: false,
                    selectedColor: AppColorData.primary,
                    labelStyle: AppTextTheme.style(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: q.period == p
                          ? Colors.white
                          : AppColorData.textSecondary,
                    ),
                    onSelected: (_) => onPeriod(p),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Four equal boxes across the width, like the web's counters.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final (i, d) in FollowUpDue.values.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _Counter(
                    due: d,
                    count: vm.count(d),
                    selected: vm.filter.due == d,
                    onTap: () => vm.setFilter(
                      vm.filter.copyWith(due: vm.filter.due == d ? null : d),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: TextField(
                    controller: search,
                    onChanged: (v) =>
                        vm.setFilter(vm.filter.copyWith(search: v)),
                    decoration: const InputDecoration(
                      hintText: 'Search follow-ups',
                      prefixIcon: Icon(Icons.search_rounded, size: 20),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Badge(
                isLabelVisible: vm.filter.activeCount > 0,
                label: Text('${vm.filter.activeCount}'),
                backgroundColor: AppColorData.primary,
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColorData.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onFilters,
                    child: const SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(
                        Icons.tune_rounded,
                        color: AppColorData.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  visibleCount == 1
                      ? '1 follow-up'
                      : '$visibleCount follow-ups',
                  style: AppTextTheme.style(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColorData.textHint,
                  ),
                ),
              ),
              if (visibleCount > 0)
                TextButton(
                  onPressed: vm.selected.length == visibleCount
                      ? vm.clearSelection
                      : vm.selectAllVisible,
                  child: Text(
                    vm.selected.length == visibleCount
                        ? 'Deselect all'
                        : 'Select all',
                  ),
                ),
            ],
          ),
        ),
        status,
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.due,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final FollowUpDue due;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  Color get _color => switch (due) {
    FollowUpDue.overdue => AppColorData.danger,
    FollowUpDue.today => AppColorData.warning,
    FollowUpDue.upcoming => AppColorData.success,
    FollowUpDue.notReminded => AppColorData.info,
  };

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? _color : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: selected ? _color : AppColorData.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$count',
              style: AppTextTheme.style(
                size: 18,
                weight: FontWeight.w800,
                color: selected ? Colors.white : _color,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                due.label,
                style: AppTextTheme.style(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: selected ? Colors.white : AppColorData.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
