import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/common_widgets/widgets/common_text_form_field.dart';

/// Small "add a note and confirm" dialog (e.g. completing a follow-up).
/// Returns the remarks (possibly empty) or null when cancelled.
Future<String?> showRemarksDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  String label = 'Remarks',
  String hint = 'Add a note (optional)',
  String confirmLabel = 'Confirm',
  bool required = false,
  IconData icon = Icons.edit_note_rounded,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RemarksDialog(
      title: title,
      subtitle: subtitle,
      label: label,
      hint: hint,
      confirmLabel: confirmLabel,
      required: required,
      icon: icon,
    ),
  );
}

class _RemarksDialog extends StatefulWidget {
  const _RemarksDialog({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.hint,
    required this.confirmLabel,
    required this.required,
    required this.icon,
  });

  final String title;
  final String? subtitle;
  final String label;
  final String hint;
  final String confirmLabel;
  final bool required;
  final IconData icon;

  @override
  State<_RemarksDialog> createState() => _RemarksDialogState();
}

class _RemarksDialogState extends State<_RemarksDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DialogShell(
      title: widget.title,
      subtitle: widget.subtitle,
      icon: widget.icon,
      maxWidth: 460,
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: widget.confirmLabel,
          icon: Icons.check_rounded,
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_controller.text.trim());
            }
          },
        ),
      ],
      child: Form(
        key: _formKey,
        child: AppTextField(
          label: widget.label,
          controller: _controller,
          maxLines: 3,
          maxLength: 300,
          required: widget.required,
          hint: widget.hint,
          validator: widget.required
              ? (v) => (v ?? '').trim().isEmpty
                    ? '${widget.label} is required'
                    : null
              : null,
        ),
      ),
    );
  }
}
