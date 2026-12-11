import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_select_sheet.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_actions.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_detail_sheet.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_lead_card.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_toolbar.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// Lead Inbox tab: the web's "List" view. Newest first, filterable by
/// status chip, search and the filter sheet; loads more as you scroll.
class LeadInboxScreen extends StatefulWidget {
  const LeadInboxScreen({super.key});

  @override
  State<LeadInboxScreen> createState() => _LeadInboxScreenState();
}

class _LeadInboxScreenState extends State<LeadInboxScreen> {
  final ScrollController _scroll = ScrollController();

  /// Ids picked for a bulk assign (long-press a lead to start).
  final Set<int> _selected = {};
  bool get _selecting => _selected.isNotEmpty;

  void _toggle(InboxLead l) => setState(
    () =>
        _selected.contains(l.id) ? _selected.remove(l.id) : _selected.add(l.id),
  );

  Future<void> _assignSelected(LeadInboxViewModel vm) async {
    final leads = [
      for (final l in vm.leads)
        if (_selected.contains(l.id)) l,
    ];
    final id = await CommonSelectSheet.show<int>(
      context,
      title: 'Assign ${leads.length} lead${leads.length == 1 ? '' : 's'}',
      showSearch: vm.options.users.length > 6,
      searchHint: 'Search people',
      confirmLabel: 'Assign',
      options: [
        for (final u in vm.options.users)
          SelectOption<int>(
            value: u.id,
            title: u.name,
            subtitle: u.role,
            leading: InitialsAvatar(name: u.name, size: 34),
          ),
      ],
    );
    if (id == null || !mounted) return;
    final r = await vm.assignMany(leads, id);
    if (!mounted) return;
    AppToast.show(context, r.message, isError: !r.ok);
    if (r.ok) setState(_selected.clear);
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        context.read<LeadInboxViewModel>().loadMore();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<LeadInboxViewModel>();
      vm.ensureOptions();
      vm.loadList();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LeadInboxViewModel>();
    final filtered =
        vm.filter.activeCount > 0 || vm.filter.search.trim().isNotEmpty;

    Widget body;
    if (vm.loadingList && vm.leads.isEmpty) {
      body = const LoadingState(message: 'Loading leads…');
    } else if (vm.listError != null && vm.leads.isEmpty) {
      body = ErrorState(message: vm.listError!, onRetry: vm.loadList);
    } else if (vm.leads.isEmpty) {
      body = EmptyState(
        title: 'No leads found',
        message: filtered
            ? 'Nothing matches these filters.'
            : 'Leads from Meta ads will appear here.',
        icon: Icons.move_to_inbox_rounded,
        image: null,
        action: filtered
            ? AppOutlineButton(
                label: 'Clear filters',
                onPressed: vm.clearFilters,
              )
            : null,
      );
    } else {
      body = const SizedBox.shrink();
    }

    final list = RefreshIndicator(
      onRefresh: () => vm.refreshAll(board: false),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        itemCount: vm.leads.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              children: [
                const InboxToolbar(),
                if (vm.config.metaCanSync == false ||
                    vm.config.pendingCount > 0)
                  const InboxMetaBanner(),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    children: [
                      for (final s in <InboxStatus?>[
                        null,
                        ...InboxStatus.values,
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s?.label ?? 'All'),
                            selected: vm.filter.status == s,
                            showCheckmark: false,
                            selectedColor: AppColorData.primary,
                            labelStyle: AppTextTheme.style(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: vm.filter.status == s
                                  ? Colors.white
                                  : AppColorData.textSecondary,
                            ),
                            onSelected: (_) => vm.setStatus(s),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      vm.total == 1 ? '1 lead' : '${vm.total} leads',
                      style: AppTextTheme.style(
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ),
                ),
                body,
              ],
            );
          }
          if (i == vm.leads.length + 1) {
            return vm.loadingMore
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          }
          final lead = vm.leads[i - 1];
          final perms = vm.permissionsFor(lead);
          final picked = _selected.contains(lead.id);
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: GestureDetector(
              // Long-press starts a bulk assign (only leads you may assign).
              onLongPress: perms.canAssign ? () => _toggle(lead) : null,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: picked
                      ? Border.all(color: AppColorData.primary, width: 2)
                      : null,
                ),
                child: InboxLeadCard(
                  lead: lead,
                  onTap: _selecting
                      ? () => perms.canAssign ? _toggle(lead) : null
                      : () => openInboxDetail(context, lead),
                  onCall:
                      !_selecting &&
                          lead.phone != null &&
                          lead.status != InboxStatus.converted
                      ? () => callInboxLead(context, lead)
                      : null,
                  onPickUp: !_selecting && perms.canPickUp
                      ? () => runInboxAction(context, lead, InboxAction.pickUp)
                      : null,
                ),
              ),
            ),
          );
        },
      ),
    );
    if (!_selecting) return list;
    return Column(
      children: [
        Expanded(child: list),
        Material(
          color: Colors.white,
          elevation: 8,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Cancel selection',
                    onPressed: () => setState(_selected.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '${_selected.length} selected',
                      style: AppTextTheme.style(
                        size: 14,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AppButton(
                    label: 'Assign',
                    icon: Icons.person_add_alt_1_outlined,
                    onPressed: () => _assignSelected(vm),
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
