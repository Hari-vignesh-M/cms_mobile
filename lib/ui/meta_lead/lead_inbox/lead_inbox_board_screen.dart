import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_actions.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_detail_sheet.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_lead_card.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_summary_strip.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_toolbar.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// Home screen: the web's "Lead Inbox > Board". Stage counters across the
/// top (tap one to see its leads), then that stage's enquiries as cards.
class LeadInboxBoardScreen extends StatefulWidget {
  const LeadInboxBoardScreen({super.key});

  @override
  State<LeadInboxBoardScreen> createState() => _LeadInboxBoardScreenState();
}

class _LeadInboxBoardScreenState extends State<LeadInboxBoardScreen> {
  InboxStatus _stage = InboxStatus.newLead;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<LeadInboxViewModel>();
      vm.ensureOptions();
      vm.loadPipeline();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LeadInboxViewModel>();
    final p = vm.pipeline;
    final stage = p?.stage(_stage);

    Widget content;
    if (p == null) {
      content = vm.pipelineError != null
          ? ErrorState(message: vm.pipelineError!, onRetry: vm.loadPipeline)
          : const LoadingState(message: 'Loading lead inbox…');
    } else {
      final leads = stage!.leads;
      content = Column(
        children: [
          if (vm.pipelineError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(
                vm.pipelineError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (leads.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: EmptyState(
                title: 'No ${_stage.label.toLowerCase()} leads',
                message:
                    vm.filter.activeCount > 0 || vm.filter.search.isNotEmpty
                    ? 'Nothing matches the current filters.'
                    : 'Leads from Meta ads will appear here.',
                icon: Icons.move_to_inbox_rounded,
                image: null,
                action: vm.filter.activeCount > 0 || vm.filter.search.isNotEmpty
                    ? AppOutlineButton(
                        label: 'Clear filters',
                        onPressed: vm.clearFilters,
                      )
                    : null,
              ),
            ),
          for (final lead in leads)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: _card(context, vm, lead),
            ),
          if (stage.count > leads.length)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: AppOutlineButton(
                label: 'See all ${stage.count} in Lead Inbox',
                icon: Icons.arrow_forward_rounded,
                expand: true,
                onPressed: () async {
                  await vm.setStatus(_stage);
                  if (context.mounted) context.go(RouterNames.leadInbox);
                },
              ),
            ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.refreshAll(list: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: [
          const InboxToolbar(),
          if (vm.config.metaCanSync == false || vm.config.pendingCount > 0)
            const InboxMetaBanner(),
          InboxStageStrip(
            summary: p?.summary ?? const InboxSummary(),
            selected: _stage,
            onSelected: (s) => setState(() => _stage = s ?? _stage),
          ),
          const SizedBox(height: 6),
          InboxConversionLine(p?.summary ?? const InboxSummary()),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _card(BuildContext context, LeadInboxViewModel vm, InboxLead lead) {
    final perms = vm.permissionsFor(lead);
    return InboxLeadCard(
      lead: lead,
      onTap: () => openInboxDetail(context, lead),
      onCall: lead.phone != null && lead.status != InboxStatus.converted
          ? () => callInboxLead(context, lead)
          : null,
      onPickUp: perms.canPickUp
          ? () => runInboxAction(context, lead, InboxAction.pickUp)
          : null,
    );
  }
}
