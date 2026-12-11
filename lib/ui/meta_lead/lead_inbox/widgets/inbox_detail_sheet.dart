import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_actions.dart';
import 'package:cms/ui/meta_lead/lead_inbox/widgets/inbox_ui.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// Opens the detail sheet for [lead] and, if the user picks an action,
/// runs it afterwards from [context] (the sheet is closed by then, so
/// dialogs and toasts land on the screen underneath).
Future<void> openInboxDetail(BuildContext context, InboxLead lead) async {
  final action = await showModalBottomSheet<InboxAction>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DetailSheet(summary: lead),
  );
  if (action != null && context.mounted) {
    await runInboxAction(context, lead, action);
  }
}

class _DetailSheet extends StatefulWidget {
  const _DetailSheet({required this.summary});
  final InboxLead summary;

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  InboxLead? _lead;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final l = await context.read<LeadInboxViewModel>().fetchDetail(
        widget.summary.id,
      );
      if (mounted) setState(() => _lead = l);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = context.read<LeadInboxViewModel>().messageOf(e),
        );
      }
    }
  }

  List<InboxAction> _actions(InboxLead l) {
    final p = context.read<LeadInboxViewModel>().permissionsFor(l);
    return [
      if (p.canPickUp) InboxAction.pickUp,
      if (p.canConvert) InboxAction.convert,
      if (p.canMarkContacted) InboxAction.markContacted,
      if (p.canAssign) l.isAssigned ? InboxAction.reassign : InboxAction.assign,
      if (p.canRelease && !p.canAssign) InboxAction.release,
      if (p.canReopen) InboxAction.reopen,
      if (p.canMarkNotInterested) InboxAction.notInterested,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final lead = _lead ?? widget.summary;
    final actions = _lead == null ? const <InboxAction>[] : _actions(_lead!);
    final primary = actions.isEmpty ? null : actions.first;
    final more = actions.length > 1
        ? actions.sublist(1)
        : const <InboxAction>[];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColorData.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              children: [
                _Header(lead: lead),
                const SizedBox(height: 16),
                if (_error != null)
                  ErrorState(message: _error!, onRetry: _load)
                else if (_lead == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: LoadingState(message: 'Loading lead…'),
                  )
                else
                  ..._body(_lead!),
              ],
            ),
          ),
          if (_lead != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    if (_lead!.phone != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: AppTonalButton(
                          label: 'Call',
                          icon: Icons.call_rounded,
                          color: AppColorData.callButton,
                          onPressed: () => callInboxLead(context, _lead!),
                        ),
                      ),
                    if (primary != null)
                      Expanded(
                        child: AppButton(
                          label: primary.label,
                          icon: primary.icon,
                          expand: true,
                          onPressed: () => Navigator.pop(context, primary),
                        ),
                      ),
                    if (more.isNotEmpty)
                      PopupMenuButton<InboxAction>(
                        tooltip: 'More actions',
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (a) => Navigator.pop(context, a),
                        itemBuilder: (_) => [
                          for (final a in more)
                            PopupMenuItem(
                              value: a,
                              child: Row(
                                children: [
                                  Icon(a.icon, size: 18),
                                  const SizedBox(width: 10),
                                  Text(a.label),
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _body(InboxLead l) {
    Widget kv(String k, String? v) => v == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 112,
                  child: Text(
                    k,
                    style: AppTextTheme.style(
                      size: 12.5,
                      color: AppColorData.textHint,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    v,
                    style: AppTextTheme.style(
                      size: 13.5,
                      weight: FontWeight.w600,
                      color: AppColorData.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          );

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [InboxSectionLabel(title), ...children],
      ),
    );

    String? when(DateTime? d) => d == null ? null : AppFormat.dateTime(d);

    return [
      if (l.isPending || l.hasFailed)
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColorData.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l.hasFailed
                ? 'Could not read the form answers from Meta'
                      '${l.fetchError == null ? '' : ': ${l.fetchError}'}. '
                      'Sync Meta retries.'
                : 'Waiting for the form answers from Meta.',
            style: AppTextTheme.style(size: 12.5),
          ),
        ),
      section('Owner', [
        Row(
          children: [
            InitialsAvatar(name: l.assignedToName ?? '?', size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                [
                  l.assignedToName ?? 'Unassigned',
                  if (l.assignedByName != null) 'by ${l.assignedByName}',
                ].join(' · '),
                style: AppTextTheme.style(size: 13.5, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ]),
      section('Contact', [
        if (l.phone == null &&
            l.email == null &&
            l.city == null &&
            l.companyName == null)
          Text(
            'No contact details yet',
            style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
          ),
        kv('Phone', l.phone),
        kv('Email', l.email),
        kv('City', l.city),
        kv('Company / hotel', l.companyName),
      ]),
      if (l.notInterestedReason != null)
        section('Not interested because', [
          Text(l.notInterestedReason!, style: AppTextTheme.style(size: 13.5)),
        ]),
      if (l.message != null)
        section('Message', [
          Text(l.message!, style: AppTextTheme.style(size: 13.5)),
        ]),
      section('Form answers', [
        if (l.fields.isEmpty)
          Text(
            'No answers received',
            style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
          ),
        for (final f in l.fields) kv(f.label, f.value.isEmpty ? '—' : f.value),
      ]),
      if (l.consents.isNotEmpty)
        section('Consent', [
          for (final c in l.consents)
            kv(c.label, c.checked ? 'Ticked' : 'Not ticked'),
        ]),
      section('Source', [
        kv('Source', l.sourceLabel.isEmpty ? null : l.sourceLabel),
        kv('Type', l.adType),
        kv('Lead source on convert', l.leadSourceName),
        kv('Form', l.formName),
        kv('Campaign', l.campaignName),
        kv('Ad set', l.adsetName),
        kv('Ad', l.adName),
        kv('Submitted', when(l.sourceCreatedTime)),
        kv(
          'Received',
          l.receivedDate == null
              ? null
              : '${AppFormat.dateTime(l.receivedDate!)}'
                    '${l.receivedVia == null ? '' : ' · ${l.receivedVia}'}',
        ),
        kv(
          'CMS lead',
          l.leadCode == null ? null : '${l.leadCode} · ${l.leadName ?? ''}',
        ),
      ]),
      section('History', [
        if (l.activities.isEmpty)
          Text(
            'No history yet',
            style: AppTextTheme.style(size: 13, color: AppColorData.textHint),
          ),
        for (final a in l.activities)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.title,
                        style: AppTextTheme.style(
                          size: 13,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      a.createdDate == null
                          ? ''
                          : AppFormat.dateTime(a.createdDate!),
                      style: AppTextTheme.style(
                        size: 11.5,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ],
                ),
                if (a.detail.isNotEmpty)
                  Text(
                    a.detail,
                    style: AppTextTheme.style(
                      size: 12.5,
                      color: AppColorData.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
      ]),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.lead});
  final InboxLead lead;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InitialsAvatar(name: lead.displayName, size: 48),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lead.displayName,
              style: AppTextTheme.style(size: 18, weight: FontWeight.w800),
            ),
            if (lead.campaignLine.isNotEmpty)
              Text(
                lead.campaignLine,
                style: AppTextTheme.style(
                  size: 12.5,
                  color: AppColorData.textSecondary,
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [InboxStatusPill(lead.status, dense: false)],
            ),
          ],
        ),
      ),
    ],
  );
}
