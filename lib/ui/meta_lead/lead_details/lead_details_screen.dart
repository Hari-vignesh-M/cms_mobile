import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_two_column.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_demo_card.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_hero_card.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_info_cards.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_mobile_details.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/ui/meta_lead/lead_details/widgets/lead_timelines.dart';
import 'package:cms/ui/meta_lead/widgets/demo_dialogs.dart';
import 'package:cms/ui/meta_lead/widgets/edit_lead_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/follow_up_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/ui/meta_lead/widgets/remarks_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/update_status_dialog.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_detail_viewmodel.dart';

class LeadDetailsScreen extends StatefulWidget {
  const LeadDetailsScreen({super.key, required this.leadId});
  final String leadId;

  @override
  State<LeadDetailsScreen> createState() => _LeadDetailsScreenState();
}

class _LeadDetailsScreenState extends State<LeadDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaLeadDetailViewModel>().load(widget.leadId);
    });
  }

  void _toast(ActionResult r) {
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  Future<void> _status() async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final lead = vm.lead;
    if (lead == null) return;
    final input = await showUpdateStatusDialog(context, lead);
    if (input == null || !mounted) return;
    _toast(await vm.updateStatus(input.status, input.remarks));
  }

  Future<void> _edit() async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final lead = vm.lead;
    if (lead == null) return;
    final updated = await showEditLeadDialog(context, lead);
    if (updated == null || !mounted) return;
    _toast(await vm.updateLead(updated));
  }

  Future<void> _addFollowUp() async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final lead = vm.lead;
    if (lead == null) return;
    final input = await showFollowUpDialog(
      context,
      lead: lead,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(
      await vm.addFollowUp(
        remarks: input.remarks,
        nextDate: input.nextDate,
        assignedTo: input.assignedTo,
      ),
    );
  }

  Future<void> _completeFollowUp(LeadFollowUp f) async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final remarks = await showRemarksDialog(
      context,
      title: 'Mark follow-up as done',
      subtitle: f.leadName,
      label: 'Outcome',
      hint: 'What happened on this follow-up? (optional)',
      confirmLabel: 'Mark as done',
      icon: Icons.check_circle_outline_rounded,
    );
    if (remarks == null || !mounted) return;
    _toast(await vm.completeFollowUp(f, remarks));
  }

  Future<void> _schedule() async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final lead = vm.lead;
    if (lead == null) return;
    final input = await showScheduleDemoDialog(
      context,
      lead: lead,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(
      await vm.scheduleDemo(
        scheduledAt: input.at,
        assignedTo: input.assignedTo,
        remarks: input.remarks,
      ),
    );
  }

  Future<void> _reschedule(LeadDemo demo) async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final input = await showScheduleDemoDialog(
      context,
      existing: demo,
      teamMembers: vm.teamMembers,
    );
    if (input == null || !mounted) return;
    _toast(await vm.rescheduleDemo(demo, input.at, input.remarks));
  }

  Future<void> _demoStatus(LeadDemo demo) async {
    final vm = context.read<MetaLeadDetailViewModel>();
    final input = await showDemoStatusDialog(context, demo);
    if (input == null || !mounted) return;
    _toast(await vm.updateDemoStatus(demo, input.status, input.remarks));
  }

  LeadDetailCallbacks _callbacks(
    String phone,
    String name,
    String email,
    String location,
  ) => LeadDetailCallbacks(
    onCall: () => callLead(context, phone, name: name),
    onWhatsApp: () => whatsappLead(context, phone),
    onEmail: () => emailLead(context, email),
    onSms: () => smsLead(context, phone),
    onMap: () => openLeadLocation(context, location),
    onEdit: _edit,
    onStatus: _status,
    onAddFollowUp: _addFollowUp,
    onCompleteFollowUp: _completeFollowUp,
    onScheduleDemo: _schedule,
    onRescheduleDemo: _reschedule,
    onDemoStatus: _demoStatus,
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaLeadDetailViewModel>();
    final pad = AppResponsive.pagePadding(context);
    final gap = AppResponsive.isMobile(context) ? 12.0 : 20.0;
    final lead = (vm.leadId == widget.leadId) ? vm.lead : null;

    final mobile = AppResponsive.isMobile(context);
    final callbacks = lead == null
        ? null
        : _callbacks(lead.phone, lead.name, lead.email, lead.location);

    Widget content;
    if (lead == null) {
      content = (vm.leadId == widget.leadId && vm.state == ViewState.error)
          ? ErrorState(message: vm.errorMsg, onRetry: vm.reload)
          : const LoadingState(message: 'Loading lead…');
    } else if (mobile) {
      content = LeadMobileDetails(vm: vm, lead: lead, actions: callbacks!);
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LeadHeroCard(
            lead: lead,
            actions: QuickActionsBar(
              onCall: () => callLead(context, lead.phone, name: lead.name),
              onEmail: () => emailLead(context, lead.email),
              onWhatsApp: () => whatsappLead(context, lead.phone),
              onSms: () => smsLead(context, lead.phone),
              onEdit: _edit,
              onSchedule: _schedule,
              onFollowUp: _addFollowUp,
              onStatus: _status,
            ),
          ),
          SizedBox(height: gap),
          TwoColumn(
            leftFlex: 3,
            rightFlex: 2,
            breakpoint: 960,
            left: Column(
              children: [
                ContactInformationCard(
                  lead: lead,
                  onCall: () => callLead(context, lead.phone, name: lead.name),
                  onEmail: () => emailLead(context, lead.email),
                ),
                SizedBox(height: gap),
                BusinessRequirementsCard(lead: lead),
                SizedBox(height: gap),
                LeadSourceCard(lead: lead),
                SizedBox(height: gap),
                LeadDemoCard(
                  demos: vm.demos,
                  onSchedule: _schedule,
                  onReschedule: _reschedule,
                  onUpdateStatus: _demoStatus,
                ),
              ],
            ),
            right: Column(
              children: [
                LeadFollowUpCard(
                  followUps: vm.followUps,
                  onAdd: _addFollowUp,
                  onComplete: _completeFollowUp,
                ),
                SizedBox(height: gap),
                StatusHistoryCard(history: vm.history),
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => vm.load(widget.leadId, force: true),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              pad,
              pad,
              pad,
              // Room for the floating Actions button on phones.
              pad + MediaQuery.paddingOf(context).bottom + (mobile ? 72 : 0),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Phones have a back arrow in the app bar.
                    if (!AppResponsive.isMobile(context)) ...[
                      Row(
                        children: [
                          AppOutlineButton(
                            label: 'Back to leads',
                            icon: Icons.arrow_back_rounded,
                            onPressed: () => context.go(RouterNames.metaLeads),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    content,
                  ],
                ),
              ),
            ),
          ),
        ),
        if (lead != null && vm.isActionBusy)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
        if (lead != null && mobile)
          Positioned(
            right: 16,
            // Sits just above the floating bottom navigation.
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            child: FloatingActionButton.extended(
              heroTag: 'lead-actions',
              onPressed: () => showLeadActionsSheet(
                context,
                lead: lead,
                actions: callbacks!,
              ),
              backgroundColor: AppColorData.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Actions'),
            ),
          ),
      ],
    );
  }
}
