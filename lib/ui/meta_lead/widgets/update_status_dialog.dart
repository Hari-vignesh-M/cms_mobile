import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/common_widgets/widgets/common_text_form_field.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

typedef StatusChange = ({LeadStatus status, String remarks});

/// Picks a new status (+ remarks). Returns null when cancelled.
Future<StatusChange?> showUpdateStatusDialog(
  BuildContext context,
  MetaLead lead, {
  LeadStatus? preselect,
}) {
  return showDialog<StatusChange>(
    context: context,
    builder: (_) => _UpdateStatusDialog(lead: lead, preselect: preselect),
  );
}

class _UpdateStatusDialog extends StatefulWidget {
  const _UpdateStatusDialog({required this.lead, this.preselect});
  final MetaLead lead;
  final LeadStatus? preselect;

  @override
  State<_UpdateStatusDialog> createState() => _UpdateStatusDialogState();
}

class _UpdateStatusDialogState extends State<_UpdateStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _remarks = TextEditingController();
  LeadStatus? _selected;
  String? _statusError;

  @override
  void initState() {
    super.initState();
    if (widget.preselect != widget.lead.status) _selected = widget.preselect;
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final okForm = _formKey.currentState!.validate();
    if (_selected == null) {
      setState(() => _statusError = 'Choose the new status');
      return;
    }
    if (!okForm) return;

    final to = _selected!;
    if (to == LeadStatus.lost || to == LeadStatus.converted) {
      final confirmed = await showConfirmDialog(
        context,
        title: to == LeadStatus.lost
            ? 'Mark lead as Lost?'
            : 'Mark lead as Converted?',
        message:
            '${widget.lead.name} will be moved to "${to.label}". This is recorded in the status history.',
        confirmLabel: 'Yes, update',
        destructive: to == LeadStatus.lost,
        icon: to == LeadStatus.lost
            ? Icons.heart_broken_rounded
            : Icons.verified_rounded,
      );
      if (!confirmed || !mounted) return;
    }
    Navigator.of(context).pop((status: to, remarks: _remarks.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return DialogShell(
      title: 'Update Status',
      subtitle: widget.lead.name,
      icon: Icons.swap_horiz_rounded,
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: 'Update Status',
          icon: Icons.check_rounded,
          onPressed: _submit,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('New status', required: true),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in LeadStatus.values)
                  _StatusChoice(
                    status: s,
                    selected: _selected == s,
                    isCurrent: widget.lead.status == s,
                    onTap: widget.lead.status == s
                        ? null
                        : () => setState(() {
                            _selected = s;
                            _statusError = null;
                          }),
                  ),
              ],
            ),
            if (_statusError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _statusError!,
                  style: AppTextTheme.style(
                    size: 11.5,
                    color: AppColorData.danger,
                  ),
                ),
              ),
            const SizedBox(height: 18),
            AppTextField(
              label: _selected == LeadStatus.lost
                  ? 'Reason for losing the lead'
                  : 'Remarks',
              controller: _remarks,
              hint: 'Add a note about this change',
              maxLines: 3,
              maxLength: 300,
              required: _selected == LeadStatus.lost,
              validator: (v) =>
                  (_selected == LeadStatus.lost && (v ?? '').trim().isEmpty)
                  ? 'Please add the reason'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChoice extends StatelessWidget {
  const _StatusChoice({
    required this.status,
    required this.selected,
    required this.isCurrent,
    required this.onTap,
  });

  final LeadStatus status;
  final bool selected;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = status.color;
    return Opacity(
      opacity: isCurrent ? 0.5 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c : c.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? c : c.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(status.icon, size: 14, color: selected ? Colors.white : c),
              const SizedBox(width: 6),
              Text(
                isCurrent ? '${status.label} (current)' : status.label,
                style: AppTextTheme.style(
                  size: 12,
                  weight: FontWeight.w700,
                  color: selected ? Colors.white : c,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
