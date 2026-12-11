import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/lead/follow_up_sheet.dart';
import 'package:cms/ui/meta_lead/lead/lead_ui.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/ui/meta_lead/widgets/tab_chips.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';

/// Lead details: header with contact shortcuts, then Overview / Follow-ups /
/// Interested tabs (the web's detail dialog), plus Edit and Delete.
class LeadDetailScreen extends StatefulWidget {
  const LeadDetailScreen({super.key, required this.leadId});
  final int leadId;

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  int _tab = 0;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final vm = context.read<CrmLeadViewModel>();
      vm.ensureLookups();
      // Opened directly (not from the list): load the list so we can find it.
      if (vm.byId(widget.leadId) == null) {
        await vm.load();
      }
      if (mounted) setState(() => _requested = true);
    });
  }

  Future<void> _delete(CrmLead lead) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this lead?',
      message: '${lead.name} (${lead.code}) will be removed.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    final r = await context.read<CrmLeadViewModel>().delete(lead);
    if (!mounted) return;
    AppToast.show(context, r.message, isError: !r.ok);
    if (r.ok) context.go(RouterNames.metaLeads);
  }

  Future<void> _addFollowUp(CrmLead lead) async {
    final vm = context.read<CrmLeadViewModel>();
    final entry = await showLeadFollowUpSheet(
      context,
      lookups: vm.lookups,
      currentStageId: lead.stageId,
    );
    if (entry == null || !mounted) return;
    final r = await vm.addFollowUp(lead, entry);
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmLeadViewModel>();
    final lead = vm.byId(widget.leadId);
    if (lead == null) {
      return !_requested || vm.loading
          ? const LoadingState(message: 'Loading lead…')
          : EmptyState(
              title: 'Lead not found',
              message: 'It may have been converted or deleted.',
              icon: Icons.search_off_rounded,
              image: null,
              action: AppButton(
                label: 'Back to leads',
                onPressed: () => context.go(RouterNames.metaLeads),
              ),
            );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        _Header(
          lead: lead,
          onEdit: () => context.go(RouterNames.leadEditPath('${lead.id}')),
          onDelete: () => _delete(lead),
        ),
        const SizedBox(height: 12),
        TabChips(
          items: [
            const TabChipItem('Overview', 0),
            TabChipItem('Follow-ups', lead.followUps.length),
            const TabChipItem('Interested', 0),
          ],
          selected: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 12),
        if (_tab == 0) _Overview(lead: lead),
        if (_tab == 1)
          _FollowUps(
            lead: lead,
            lookups: vm.lookups,
            onAdd: () => _addFollowUp(lead),
          ),
        if (_tab == 2) _Interest(lead: lead),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.lead,
    required this.onEdit,
    required this.onDelete,
  });
  final CrmLead lead;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AccessViewModel>();
    final canWrite = access.canWrite(AccessMenu.lead);
    final canDelete = access.canDelete(AccessMenu.lead);
    final canConvert = access.canWrite(AccessMenu.customer);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(name: lead.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.name,
                      style: AppTextTheme.style(
                        size: 18,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      [
                        lead.code,
                        if (lead.contactPerson != null) lead.contactPerson!,
                        if (lead.contactRole != null) lead.contactRole!,
                      ].join(' · '),
                      style: AppTextTheme.style(
                        size: 12.5,
                        color: AppColorData.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        LeadStageBadge(lead.stage),
                        if (lead.source != null)
                          Text(
                            'Source: ${lead.source}',
                            style: AppTextTheme.style(
                              size: 12,
                              color: AppColorData.textHint,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (lead.phone != null) ...[
                Expanded(
                  child: AppTonalButton(
                    label: 'Call',
                    icon: Icons.call_rounded,
                    color: AppColorData.callButton,
                    expand: true,
                    onPressed: () =>
                        callLead(context, lead.phone!, name: lead.name),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'WhatsApp',
                  onPressed: () => whatsappLead(context, lead.phone!),
                  icon: SvgPicture.asset(
                    'assets/icons/whatsapp_icon.svg',
                    width: 22,
                    height: 22,
                  ),
                ),
              ],
              if (lead.email != null)
                IconButton.filledTonal(
                  tooltip: 'Email',
                  onPressed: () => emailLead(context, lead.email!),
                  icon: const Icon(Icons.mail_outline_rounded),
                ),
            ],
          ),
          if (canConvert) ...[
            const SizedBox(height: 8),
            AppButton(
              label: 'Convert to customer',
              icon: Icons.swap_horiz_rounded,
              expand: true,
              onPressed: () =>
                  context.go(RouterNames.customerConvertPath('${lead.id}')),
            ),
          ],
          if (canWrite || canDelete) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (canWrite)
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Edit',
                      icon: Icons.edit_outlined,
                      expand: true,
                      onPressed: onEdit,
                    ),
                  ),
                if (canWrite && canDelete) const SizedBox(width: 8),
                if (canDelete)
                  Expanded(
                    child: AppOutlineButton(
                      label: 'Delete',
                      icon: Icons.delete_outline_rounded,
                      color: AppColorData.danger,
                      expand: true,
                      onPressed: onDelete,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows);
  final String title;
  final List<LeadInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    if (!rows.any((r) => r.value != null && r.value!.isNotEmpty)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: title,
        child: Column(children: rows),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.lead});
  final CrmLead lead;

  @override
  Widget build(BuildContext context) {
    final l = lead;
    return Column(
      children: [
        _Section('Lead information', [
          LeadInfoRow('Lead source', l.source),
          LeadInfoRow('Lead stage', l.stage),
          LeadInfoRow('Client name', l.name),
          LeadInfoRow('Company type', l.companyType),
          LeadInfoRow('Lead generated by', l.leadGeneratedBy),
          LeadInfoRow(
            'Products',
            l.products.isEmpty
                ? null
                : l.products.map((p) => p.name).join(', '),
          ),
          LeadInfoRow('Source notes', l.sourceNotes),
          LeadInfoRow(
            'Created',
            l.createdDate == null ? null : AppFormat.dateTime(l.createdDate!),
          ),
        ]),
        _Section('Contact person', [
          LeadInfoRow('Name', l.contactPerson),
          LeadInfoRow('Role', l.contactRole),
          LeadInfoRow('Phone', l.phone),
          LeadInfoRow('Email', l.email),
        ]),
        _Section('Property', [
          LeadInfoRow('Location', l.location.isEmpty ? null : l.location),
          LeadInfoRow('Landmark', l.landmark),
          LeadInfoRow('Rooms', l.noOfRooms == 0 ? null : '${l.noOfRooms}'),
          LeadInfoRow(
            'Star rating',
            l.starRating == 0
                ? null
                : '${l.starRating.toStringAsFixed(l.starRating % 1 == 0 ? 0 : 1)} ★',
          ),
          LeadInfoRow('Chain of hotels', l.chainOfHotels ? 'Yes' : null),
          LeadInfoRow('Website', l.website),
          LeadInfoRow('Current process', l.currentProcess),
          LeadInfoRow('Current system', l.system),
          LeadInfoRow(
            'Existing application',
            l.existingApplication ? 'Yes' : null,
          ),
        ]),
      ],
    );
  }
}

class _FollowUps extends StatelessWidget {
  const _FollowUps({
    required this.lead,
    required this.lookups,
    required this.onAdd,
  });
  final CrmLead lead;
  final LeadLookups lookups;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final items = [...lead.followUps]
      ..sort(
        (a, b) => (b.communicationDate ?? DateTime(0)).compareTo(
          a.communicationDate ?? DateTime(0),
        ),
      );
    return Column(
      children: [
        if (context.watch<AccessViewModel>().canWrite(AccessMenu.lead)) ...[
          AppButton(
            label: 'Add communication / follow-up',
            icon: Icons.add_rounded,
            expand: true,
            onPressed: onAdd,
          ),
          const SizedBox(height: 12),
        ],
        if (items.isEmpty)
          const EmptyState(
            title: 'No follow-ups yet',
            message: 'Log a call or message and set the next follow-up.',
            icon: Icons.event_note_outlined,
            image: null,
          ),
        for (final f in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.communicationTypeName ?? 'Communication',
                          style: AppTextTheme.style(
                            size: 14,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        f.communicationDate == null
                            ? ''
                            : AppFormat.date(f.communicationDate!),
                        style: AppTextTheme.style(
                          size: 12,
                          color: AppColorData.textHint,
                        ),
                      ),
                    ],
                  ),
                  if (f.communicationNotes != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      f.communicationNotes!,
                      style: AppTextTheme.style(size: 13),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (lookups.stageName(f.stageId) != null)
                        LeadStageBadge(lookups.stageName(f.stageId)),
                      if (f.subStageName != null)
                        Text(
                          f.subStageName!,
                          style: AppTextTheme.style(
                            size: 12,
                            color: AppColorData.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  if (f.nextFollowUpDate != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.event_rounded,
                          size: 14,
                          color: AppColorData.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Next: ${AppFormat.date(f.nextFollowUpDate!)}'
                            '${f.followUpStatus == null ? '' : ' · ${f.followUpStatus}'}'
                            '${f.salesPersonName == null ? '' : ' · ${f.salesPersonName}'}',
                            style: AppTextTheme.style(
                              size: 12,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (f.followUpNotes != null)
                      Text(
                        f.followUpNotes!,
                        style: AppTextTheme.style(
                          size: 12,
                          color: AppColorData.textSecondary,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Interest extends StatelessWidget {
  const _Interest({required this.lead});
  final CrmLead lead;

  @override
  Widget build(BuildContext context) {
    final i = lead.interest;
    Widget row(
      String label,
      bool yes, {
      String yesText = 'Yes',
      String noText = 'No',
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            yes
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: yes ? AppColorData.success : AppColorData.textHint,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppTextTheme.style(size: 13.5))),
          Text(
            yes ? yesText : noText,
            style: AppTextTheme.style(
              size: 12.5,
              weight: FontWeight.w700,
              color: yes ? AppColorData.success : AppColorData.textHint,
            ),
          ),
        ],
      ),
    );
    return SectionCard(
      title: 'Interested details',
      child: Column(
        children: [
          row('Proposal shared', i.proposalShared),
          row('Onboarding document shared', i.onboardingDocumentShared),
          row('Documents collected', i.documentCollected),
          row(
            'Agreement',
            i.agreementStatus,
            yesText: 'Signed',
            noText: 'Not signed',
          ),
          if (i.comments.isNotEmpty) ...[
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(i.comments, style: AppTextTheme.style(size: 13)),
            ),
          ],
        ],
      ),
    );
  }
}
