import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';
import 'package:cms/common_widgets/widgets/common_calendar_sheet.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_date_filter_bar.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/common_widgets/widgets/common_dropdown.dart';
import 'package:cms/common_widgets/widgets/common_text_form_field.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';

typedef FollowUpInput = ({
  String leadId,
  String remarks,
  DateTime? nextDate,
  String assignedTo,
});

/// Add a follow-up. Pass [lead] when opened from a lead, or [leadOptions]
/// when the user must pick the lead first.
Future<FollowUpInput?> showFollowUpDialog(
  BuildContext context, {
  MetaLead? lead,
  List<MetaLead>? leadOptions,
  required List<String> teamMembers,
}) {
  assert(lead != null || (leadOptions != null && leadOptions.isNotEmpty));
  return showDialog<FollowUpInput>(
    context: context,
    builder: (_) => _FollowUpDialog(
      lead: lead,
      leadOptions: leadOptions,
      team: teamMembers,
    ),
  );
}

class _FollowUpDialog extends StatefulWidget {
  const _FollowUpDialog({this.lead, this.leadOptions, required this.team});
  final MetaLead? lead;
  final List<MetaLead>? leadOptions;
  final List<String> team;

  @override
  State<_FollowUpDialog> createState() => _FollowUpDialogState();
}

class _FollowUpDialogState extends State<_FollowUpDialog> {
  final _formKey = GlobalKey<FormState>();
  final _remarks = TextEditingController();
  String? _leadId;
  DateTime? _next = DateTime.now().add(const Duration(days: 1));
  late String _assignee;

  @override
  void initState() {
    super.initState();
    _leadId = widget.lead?.id;
    final preferred = widget.lead?.assignedTo;
    _assignee = (preferred != null && widget.team.contains(preferred))
        ? preferred
        : (widget.team.contains(context.read<SessionViewModel>().userName)
              ? context.read<SessionViewModel>().userName
              : widget.team.first);
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await CommonCalendarSheet.pickDate(
      context,
      title: 'Next follow-up date',
      initial: _next,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (d != null) setState(() => _next = d);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      leadId: _leadId!,
      remarks: _remarks.text.trim(),
      nextDate: _next,
      assignedTo: _assignee,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return DialogShell(
      title: 'Add Follow-up',
      subtitle:
          widget.lead?.name ?? 'Log a note and schedule the next touchpoint',
      icon: Icons.add_comment_rounded,
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Save Follow-up',
          icon: Icons.check_rounded,
          onPressed: _save,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            if (widget.lead == null) ...[
              AppDropdown<String>(
                label: 'Lead',
                required: true,
                value: _leadId,
                hint: 'Select a lead',
                items: [
                  for (final l in widget.leadOptions!)
                    DropdownMenuItem(
                      value: l.id,
                      child: Text(
                        '${l.name} · ${l.location}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _leadId = v),
                validator: (v) => v == null ? 'Select a lead' : null,
              ),
              const SizedBox(height: 16),
            ],
            AppTextField(
              label: 'Follow-up remarks',
              controller: _remarks,
              required: true,
              maxLines: 4,
              maxLength: 500,
              hint: 'What was discussed? What is the next step?',
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return 'Remarks are required';
                if (t.length < 3) return 'Please add a little more detail';
                return null;
              },
            ),
            const SizedBox(height: 8),
            PickerField(
              label: 'Next follow-up date',
              value: _next == null ? null : AppFormat.date(_next!),
              icon: Icons.event_rounded,
              onTap: _pickDate,
              onClear: () => setState(() => _next = null),
            ),
            const SizedBox(height: 16),
            AppDropdown<String>(
              label: 'Assigned to',
              required: true,
              value: _assignee,
              items: [
                for (final t in widget.team)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() => _assignee = v ?? _assignee),
            ),
          ],
        ),
      ),
    );
  }
}
