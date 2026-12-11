import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_avatar.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_select_sheet.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/exception/generic_exception.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/lead_inbox_view_model/lead_inbox_viewmodel.dart';

/// What the user can do to an enquiry from the detail sheet or a card.
enum InboxAction {
  pickUp('Pick up', Icons.back_hand_outlined),
  assign('Assign', Icons.person_add_alt_1_outlined),
  reassign('Reassign', Icons.swap_horiz_rounded),
  release('Unassign', Icons.person_remove_outlined),
  markContacted('Mark contacted', Icons.phone_in_talk_outlined),
  notInterested('Not interested', Icons.block_rounded),
  reopen('Reopen', Icons.restart_alt_rounded),
  convert('Convert to CMS lead', Icons.how_to_reg_outlined);

  const InboxAction(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Runs [action] on [lead] with whatever dialogs it needs, then toasts the
/// result. [context] must belong to a screen that stays mounted (not to the
/// detail sheet, which closes first).
Future<void> runInboxAction(
  BuildContext context,
  InboxLead lead,
  InboxAction action,
) async {
  final vm = context.read<LeadInboxViewModel>();
  Future<void> show(Future<ActionResult> f) async {
    final r = await f;
    if (context.mounted) AppToast.show(context, r.message, isError: !r.ok);
  }

  switch (action) {
    case InboxAction.pickUp:
      return show(vm.pickUp(lead));
    case InboxAction.markContacted:
      return show(vm.markContacted(lead));
    case InboxAction.reopen:
      return show(vm.reopen(lead));
    case InboxAction.release:
      final ok = await showConfirmDialog(
        context,
        title: 'Unassign this lead?',
        message: 'It goes back to the unassigned pool for anyone to pick up.',
        confirmLabel: 'Unassign',
        icon: Icons.person_remove_outlined,
      );
      if (ok && context.mounted) return show(vm.assign(lead, null));
    case InboxAction.assign:
    case InboxAction.reassign:
      final id = await CommonSelectSheet.show<int>(
        context,
        title: lead.isAssigned ? 'Reassign lead' : 'Assign lead',
        subtitle: lead.displayName,
        showSearch: vm.options.users.length > 6,
        searchHint: 'Search people',
        confirmLabel: 'Assign',
        selected: lead.assignedTo,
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
      if (id != null && context.mounted) return show(vm.assign(lead, id));
    case InboxAction.notInterested:
      final reason = await _askText(
        context,
        title: 'Mark not interested',
        hint: 'Why is this lead not interested?',
        confirm: 'Mark not interested',
      );
      if (reason != null && context.mounted) {
        return show(vm.markNotInterested(lead, reason));
      }
    case InboxAction.convert:
      return _convert(context, vm, lead);
  }
}

/// Convert flow. The API answers 200 with one of: lead created, "a CMS lead
/// with this number exists" (offer to link), or "phone number needed".
Future<void> _convert(
  BuildContext context,
  LeadInboxViewModel vm,
  InboxLead lead,
) async {
  String digits(String? s) => (s ?? '').replaceAll(RegExp(r'\D'), '');
  var phone = digits(lead.phone);
  var askPhone = phone.length < 6;

  void toast(String m, {bool error = false}) {
    if (context.mounted) AppToast.show(context, m, isError: error);
  }

  while (true) {
    if (askPhone) {
      final p = await _askText(
        context,
        title: 'Mobile number needed',
        hint: 'Mobile number for the CMS lead',
        confirm: 'Continue',
        initial: phone,
        keyboard: TextInputType.phone,
        validator: (v) => digits(v).length < 6 ? 'Enter a valid number' : null,
      );
      if (p == null || !context.mounted) return;
      phone = digits(p);
    }
    try {
      final out = await vm.convert(lead, phone: phone);
      switch (out) {
        case ConvertCreated(:final leadCode):
          return toast(
            leadCode == null
                ? 'CMS lead created'
                : 'CMS lead $leadCode created',
          );
        case ConvertNeedsPhone():
          askPhone = true;
        case ConvertDuplicate(:final leadId, :final leadCode, :final leadName):
          if (!context.mounted) return;
          final link = await showConfirmDialog(
            context,
            title: 'Lead already exists',
            message:
                'A CMS lead with this number already exists'
                '${leadCode == null ? '' : ' ($leadCode'}'
                '${leadName == null ? (leadCode == null ? '' : ')') : ' · $leadName)'}'
                '. Link this enquiry to it instead of creating a new one?',
            confirmLabel: 'Link to it',
            icon: Icons.link_rounded,
          );
          if (!link || !context.mounted) return;
          await vm.convert(lead, phone: phone, linkExistingLeadId: leadId);
          return toast('Linked to ${leadCode ?? 'the existing lead'}');
      }
    } on AppException catch (e) {
      return toast(e.message, error: true);
    }
  }
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirm,
  String? initial,
  TextInputType? keyboard,
  String? Function(String?)? validator,
}) {
  final key = GlobalKey<FormState>();
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: key,
        child: TextFormField(
          controller: c,
          autofocus: true,
          keyboardType: keyboard,
          maxLines: keyboard == null ? 3 : 1,
          decoration: InputDecoration(hintText: hint),
          validator:
              validator ??
              (v) => (v ?? '').trim().isEmpty ? 'This is required' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColorData.primary),
          onPressed: () {
            if (key.currentState!.validate()) Navigator.pop(ctx, c.text.trim());
          },
          child: Text(confirm),
        ),
      ],
    ),
  );
}

/// The call shortcut: reuses the module's dialer + call-log flow.
Future<void> callInboxLead(BuildContext context, InboxLead lead) =>
    callLead(context, lead.phone!, name: lead.displayName);
