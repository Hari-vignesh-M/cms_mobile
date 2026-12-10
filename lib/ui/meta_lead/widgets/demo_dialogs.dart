import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';
import 'package:cms/common_widgets/widgets/common_calendar_sheet.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/common_widgets/widgets/common_date_filter_bar.dart';
import 'package:cms/common_widgets/widgets/common_dialog_shell.dart';
import 'package:cms/common_widgets/widgets/common_dropdown.dart';
import 'package:cms/common_widgets/widgets/common_text_form_field.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

typedef DemoInput = ({
  String leadId,
  DateTime at,
  String assignedTo,
  String remarks,
});

/// Schedule a new demo, or reschedule [existing]. Pass [lead] when opened from
/// a lead, [leadOptions] when the user must choose one.
Future<DemoInput?> showScheduleDemoDialog(
  BuildContext context, {
  MetaLead? lead,
  List<MetaLead>? leadOptions,
  LeadDemo? existing,
  required List<String> teamMembers,
}) {
  assert(
    existing != null ||
        lead != null ||
        (leadOptions != null && leadOptions.isNotEmpty),
  );
  return showDialog<DemoInput>(
    context: context,
    builder: (_) => _ScheduleDemoDialog(
      lead: lead,
      leadOptions: leadOptions,
      existing: existing,
      team: teamMembers,
    ),
  );
}

class _ScheduleDemoDialog extends StatefulWidget {
  const _ScheduleDemoDialog({
    this.lead,
    this.leadOptions,
    this.existing,
    required this.team,
  });
  final MetaLead? lead;
  final List<MetaLead>? leadOptions;
  final LeadDemo? existing;
  final List<String> team;

  @override
  State<_ScheduleDemoDialog> createState() => _ScheduleDemoDialogState();
}

class _ScheduleDemoDialogState extends State<_ScheduleDemoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _remarks = TextEditingController(
    text: widget.existing?.remarks ?? '',
  );
  String? _leadId;
  DateTime? _date;
  TimeOfDay? _time;
  late String _assignee;
  String? _dateError;
  String? _timeError;

  bool get _isReschedule => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _leadId = widget.existing?.leadId ?? widget.lead?.id;
    final ex = widget.existing;
    // Start from the existing slot only if it is still in the future.
    if (ex != null && ex.scheduledAt.isAfter(DateTime.now())) {
      _date = DateTime(
        ex.scheduledAt.year,
        ex.scheduledAt.month,
        ex.scheduledAt.day,
      );
      _time = TimeOfDay.fromDateTime(ex.scheduledAt);
    }
    final preferred = ex?.assignedTo ?? widget.lead?.assignedTo;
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
      title: 'Demo date',
      initial: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (d != null) {
      setState(() {
        _date = d;
        _dateError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 11, minute: 0),
    );
    if (t != null) {
      setState(() {
        _time = t;
        _timeError = null;
      });
    }
  }

  void _save() {
    final formOk = _formKey.currentState!.validate();
    String? dateErr;
    String? timeErr;
    if (_date == null) dateErr = 'Select a demo date';
    if (_time == null) timeErr = 'Select a demo time';
    DateTime? at;
    if (_date != null && _time != null) {
      at = DateTime(
        _date!.year,
        _date!.month,
        _date!.day,
        _time!.hour,
        _time!.minute,
      );
      if (!at.isAfter(DateTime.now())) timeErr = 'Pick a time in the future';
    }
    setState(() {
      _dateError = dateErr;
      _timeError = timeErr;
    });
    if (!formOk || dateErr != null || timeErr != null || at == null) return;
    Navigator.of(context).pop((
      leadId: _leadId!,
      at: at,
      assignedTo: _assignee,
      remarks: _remarks.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.existing?.leadName ?? widget.lead?.name;
    return DialogShell(
      title: _isReschedule ? 'Reschedule Demo' : 'Schedule Demo',
      subtitle: name ?? 'Pick a lead, date and time',
      icon: Icons.event_available_rounded,
      actions: [
        AppOutlineButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: _isReschedule ? 'Reschedule' : 'Schedule Demo',
          icon: Icons.check_rounded,
          onPressed: _save,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            if (widget.existing == null && widget.lead == null) ...[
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
            LayoutBuilder(
              builder: (context, c) {
                final dateField = PickerField(
                  label: 'Demo date',
                  required: true,
                  value: _date == null ? null : AppFormat.date(_date!),
                  icon: Icons.calendar_month_rounded,
                  errorText: _dateError,
                  onTap: _pickDate,
                );
                final timeField = PickerField(
                  label: 'Demo time',
                  required: true,
                  value: _time?.format(context),
                  icon: Icons.access_time_rounded,
                  errorText: _timeError,
                  onTap: _pickTime,
                );
                if (c.maxWidth > 400) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: dateField),
                      const SizedBox(width: 14),
                      Expanded(child: timeField),
                    ],
                  );
                }
                return Column(
                  children: [dateField, const SizedBox(height: 16), timeField],
                );
              },
            ),
            const SizedBox(height: 16),
            AppDropdown<String>(
              label: 'Demo conducted by',
              required: true,
              value: _assignee,
              items: [
                for (final t in widget.team)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() => _assignee = v ?? _assignee),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Demo remarks',
              controller: _remarks,
              maxLines: 3,
              maxLength: 300,
              hint: 'Agenda, attendees, special requirements…',
            ),
          ],
        ),
      ),
    );
  }
}

typedef DemoStatusInput = ({DemoStatus status, String remarks});

/// Mark a scheduled demo as completed or cancelled.
Future<DemoStatusInput?> showDemoStatusDialog(
  BuildContext context,
  LeadDemo demo,
) => showDialog<DemoStatusInput>(
  context: context,
  builder: (_) => _DemoStatusDialog(demo: demo),
);

class _DemoStatusDialog extends StatefulWidget {
  const _DemoStatusDialog({required this.demo});
  final LeadDemo demo;

  @override
  State<_DemoStatusDialog> createState() => _DemoStatusDialogState();
}

class _DemoStatusDialogState extends State<_DemoStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  final _remarks = TextEditingController();
  DemoStatus _status = DemoStatus.completed;

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_status == DemoStatus.cancelled) {
      final ok = await showConfirmDialog(
        context,
        title: 'Cancel this demo?',
        message: "${widget.demo.leadName}'s demo will be marked as cancelled.",
        confirmLabel: 'Yes, cancel demo',
        cancelLabel: 'Keep demo',
        destructive: true,
        icon: Icons.event_busy_rounded,
      );
      if (!ok || !mounted) return;
    }
    Navigator.of(context).pop((status: _status, remarks: _remarks.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return DialogShell(
      title: 'Update Demo Status',
      subtitle:
          '${widget.demo.leadName} · ${AppFormat.dateTime(widget.demo.scheduledAt)}',
      icon: Icons.fact_check_rounded,
      actions: [
        AppOutlineButton(
          label: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(label: 'Update', icon: Icons.check_rounded, onPressed: _save),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Outcome', required: true),
            Row(
              children: [
                Expanded(
                  child: _Outcome(
                    label: 'Completed',
                    icon: Icons.task_alt_rounded,
                    color: AppColorData.success,
                    selected: _status == DemoStatus.completed,
                    onTap: () => setState(() => _status = DemoStatus.completed),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Outcome(
                    label: 'Cancelled',
                    icon: Icons.event_busy_rounded,
                    color: AppColorData.danger,
                    selected: _status == DemoStatus.cancelled,
                    onTap: () => setState(() => _status = DemoStatus.cancelled),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Remarks',
              controller: _remarks,
              maxLines: 3,
              maxLength: 300,
              required: _status == DemoStatus.cancelled,
              hint: _status == DemoStatus.completed
                  ? 'How did the demo go?'
                  : 'Why was the demo cancelled?',
              validator: (v) =>
                  (_status == DemoStatus.cancelled && (v ?? '').trim().isEmpty)
                  ? 'Please add a reason'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : AppColorData.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : AppColorData.textHint),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextTheme.style(
                size: 12.5,
                weight: FontWeight.w700,
                color: selected ? color : AppColorData.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
