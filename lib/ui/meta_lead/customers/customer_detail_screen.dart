import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/ui/meta_lead/customers/customer_history_sheet.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/customers/customer_ui.dart';
import 'package:cms/ui/meta_lead/lead/lead_ui.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/ui/meta_lead/widgets/tab_chips.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';

/// Customer details: header with contact shortcuts, then Overview /
/// Products / Follow-ups / Discussion tabs.
class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});
  final int customerId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  int _tab = 0;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final vm = context.read<CrmCustomerViewModel>();
      vm.ensureLookups();
      // Opened directly (not from the list): load the list to find it.
      if (vm.byId(widget.customerId) == null) await vm.load();
      if (mounted) setState(() => _requested = true);
    });
  }

  void _select(int i) {
    setState(() => _tab = i);
    if (i == 3) {
      context.read<CrmCustomerViewModel>().loadComments(widget.customerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmCustomerViewModel>();
    final c = vm.byId(widget.customerId);
    if (c == null) {
      return !_requested || vm.loading
          ? const LoadingState(message: 'Loading customer…')
          : EmptyState(
              title: 'Customer not found',
              message: 'It may have been moved back to a lead.',
              icon: Icons.search_off_rounded,
              image: null,
              action: AppButton(
                label: 'Back to customers',
                onPressed: () => context.go(RouterNames.customers),
              ),
            );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        _Header(
          customer: c,
          stage: vm.lookups.stageName(c.stageId),
          onEdit: () => context.go(RouterNames.customerEditPath('${c.id}')),
          onHistory: () => showCustomerHistorySheet(context, c),
        ),
        const SizedBox(height: 12),
        TabChips(
          items: [
            const TabChipItem('Overview', 0),
            TabChipItem('Products', c.products.length),
            TabChipItem('Follow-ups', c.followUps.length),
            const TabChipItem('Discussion', 0),
          ],
          selected: _tab,
          onSelected: _select,
        ),
        const SizedBox(height: 12),
        if (_tab == 0) _Overview(customer: c),
        if (_tab == 1) _Products(customer: c, lookups: vm.lookups),
        if (_tab == 2) _FollowUps(customer: c, lookups: vm.lookups),
        if (_tab == 3) _Discussion(customerId: c.id),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.customer,
    required this.stage,
    required this.onEdit,
    required this.onHistory,
  });
  final Customer customer;
  final String? stage;
  final VoidCallback onEdit;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(name: c.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: AppTextTheme.style(
                        size: 18,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      [
                        c.code,
                        if (c.companyName != null) c.companyName!,
                      ].where((e) => e.isNotEmpty).join(' · '),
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
                        if (stage != null) CustomerStageBadge(stage),
                        if (!c.active)
                          Text(
                            'Inactive',
                            style: AppTextTheme.style(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AppColorData.danger,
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
              if (c.phone != null) ...[
                Expanded(
                  child: AppTonalButton(
                    label: 'Call',
                    icon: Icons.call_rounded,
                    color: AppColorData.callButton,
                    expand: true,
                    onPressed: () => callLead(context, c.phone!, name: c.name),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'WhatsApp',
                  onPressed: () => whatsappLead(context, c.phone!),
                  icon: SvgPicture.asset(
                    'assets/icons/whatsapp_icon.svg',
                    width: 22,
                    height: 22,
                  ),
                ),
              ],
              if (c.email != null)
                IconButton.filledTonal(
                  tooltip: 'Email',
                  onPressed: () => emailLead(context, c.email!),
                  icon: const Icon(Icons.mail_outline_rounded),
                  color: Colors.redAccent,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (context.watch<AccessViewModel>().canWrite(
                AccessMenu.customer,
              )) ...[
                Expanded(
                  child: AppOutlineButton(
                    label: 'Edit',
                    icon: Icons.edit_outlined,
                    expand: true,
                    onPressed: onEdit,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: AppOutlineButton(
                  label: 'History',
                  icon: Icons.history_rounded,
                  expand: true,
                  onPressed: onHistory,
                ),
              ),
            ],
          ),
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
  const _Overview({required this.customer});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    return Column(
      children: [
        _Section('Customer information', [
          LeadInfoRow('Customer name', c.name),
          LeadInfoRow('Company', c.companyName),
          LeadInfoRow('Company type', c.companyType),
          LeadInfoRow('Converted by', c.convertedByName),
          LeadInfoRow('From lead', c.leadCode),
          LeadInfoRow('Lead generated by', c.leadGeneratedBy),
          LeadInfoRow(
            'Customer since',
            c.createdDate == null ? null : AppFormat.date(c.createdDate!),
          ),
        ]),
        _Section('Contact', [
          LeadInfoRow('Phone', c.phone),
          LeadInfoRow('Alternate phone', c.altPhone),
          LeadInfoRow('Email', c.email),
        ]),
        _Section('Address', [
          LeadInfoRow(
            'Address',
            (c.address?.oneLine ?? '').isEmpty ? null : c.address!.oneLine,
          ),
        ]),
        _Section('Tax details', [
          LeadInfoRow('PAN', c.panNo),
          LeadInfoRow('Aadhaar', c.aadharNo),
          LeadInfoRow('GST', c.gstNo),
        ]),
        if (c.documents.any((d) => d.fileName != null))
          SectionCard(
            title: 'Documents',
            child: Column(
              children: [
                for (final d in c.documents)
                  if (d.fileName != null)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(d.fileName!),
                      subtitle: d.type == null ? null : Text(d.type!),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Products extends StatelessWidget {
  const _Products({required this.customer, required this.lookups});
  final Customer customer;
  final CustomerLookups lookups;

  @override
  Widget build(BuildContext context) {
    if (customer.products.isEmpty) {
      return const EmptyState(
        title: 'No products',
        message: 'Edit the customer to add the products they use.',
        icon: Icons.inventory_2_outlined,
        image: null,
      );
    }
    return Column(
      children: [
        for (final p in customer.products)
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
                          p.productName ?? 'Product #${p.productId}',
                          style: AppTextTheme.style(
                            size: 15,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if ((lookups.stageName(p.stageId) ?? p.stageName) != null)
                        CustomerStageBadge(
                          lookups.stageName(p.stageId) ?? p.stageName,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LeadInfoRow('Status', p.status),
                  LeadInfoRow('Version', p.version),
                  LeadInfoRow('Billing cycle', p.billingCycle),
                  LeadInfoRow(
                    'Start',
                    p.startDate == null ? null : AppFormat.date(p.startDate!),
                  ),
                  LeadInfoRow(
                    'End',
                    p.endDate == null ? null : AppFormat.date(p.endDate!),
                  ),
                  LeadInfoRow(
                    'Renewal',
                    p.renewalDate == null
                        ? null
                        : AppFormat.date(p.renewalDate!),
                  ),
                  LeadInfoRow('Renewal amount', p.renewalAmount?.toString()),
                  LeadInfoRow(
                    'Discontinued',
                    p.discontinuedDate == null
                        ? null
                        : AppFormat.date(p.discontinuedDate!),
                  ),
                  LeadInfoRow('Reason', p.discontinuedReason),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FollowUps extends StatelessWidget {
  const _FollowUps({required this.customer, required this.lookups});
  final Customer customer;
  final CustomerLookups lookups;

  @override
  Widget build(BuildContext context) {
    final items = [...customer.followUps]
      ..sort(
        (a, b) => (b.communicationDate ?? DateTime(0)).compareTo(
          a.communicationDate ?? DateTime(0),
        ),
      );
    if (items.isEmpty) {
      return const EmptyState(
        title: 'No follow-ups yet',
        message: 'Communications logged on the web show up here.',
        icon: Icons.event_note_outlined,
        image: null,
      );
    }
    return Column(
      children: [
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
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (lookups.stageName(f.stageId) != null)
                        CustomerStageBadge(lookups.stageName(f.stageId)),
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
                            '${f.followUpStatus == null ? '' : ' · ${f.followUpStatus}'}',
                            style: AppTextTheme.style(
                              size: 12,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (f.createdByName != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'by ${f.createdByName}',
                      style: AppTextTheme.style(
                        size: 11.5,
                        color: AppColorData.textHint,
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

class _Discussion extends StatefulWidget {
  const _Discussion({required this.customerId});
  final int customerId;

  @override
  State<_Discussion> createState() => _DiscussionState();
}

class _DiscussionState extends State<_Discussion> {
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final r = await context.read<CrmCustomerViewModel>().addComment(
      widget.customerId,
      _text.text,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (r.ok) _text.clear();
    AppToast.show(context, r.message, isError: !r.ok);
  }

  Future<void> _delete(CustomerComment c) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete this comment?',
      message: 'It will be removed from the discussion.',
      confirmLabel: 'Delete',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    final r = await context.read<CrmCustomerViewModel>().deleteComment(
      widget.customerId,
      c,
    );
    if (mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmCustomerViewModel>();
    return Column(
      children: [
        AppCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: _text,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(hintText: 'Add a comment…'),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: 'Post',
                  icon: Icons.send_rounded,
                  loading: _sending,
                  onPressed: _sending ? null : _send,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (vm.commentsLoading && vm.comments.isEmpty)
          const LoadingState(message: 'Loading comments…')
        else if (vm.commentsError != null && vm.comments.isEmpty)
          ErrorState(
            message: vm.commentsError!,
            onRetry: () => vm.loadComments(widget.customerId),
          )
        else if (vm.comments.isEmpty)
          const EmptyState(
            title: 'No comments yet',
            message: 'Notes the team leaves about this customer appear here.',
            icon: Icons.forum_outlined,
            image: null,
          ),
        for (final c in vm.comments)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            if (c.author != null) c.author!,
                            if (c.date != null) AppFormat.dateTime(c.date!),
                          ].join(' · '),
                          style: AppTextTheme.style(
                            size: 11.5,
                            color: AppColorData.textHint,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(c.text, style: AppTextTheme.style(size: 13.5)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete comment',
                    onPressed: () => _delete(c),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
