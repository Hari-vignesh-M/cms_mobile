import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';

/// "Add communication / follow-up" form (the web's Communication tab).
/// Returns the new entry, or null if dismissed.
Future<LeadFollowUp?> showLeadFollowUpSheet(
  BuildContext context, {
  required LeadLookups lookups,
  int? currentStageId,
}) => showAppSheet<LeadFollowUp>(
  context,
  (_) => _Sheet(lookups: lookups, stageId: currentStageId),
);

class _Sheet extends StatefulWidget {
  const _Sheet({required this.lookups, this.stageId});
  final LeadLookups lookups;
  final int? stageId;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  DateTime _communicated = DateTime.now();
  int? _type;
  int? _stage;
  int? _subStage;
  DateTime? _next;
  String _status = 'Pending';
  int? _salesPerson;
  final _notes = TextEditingController();
  final _comments = TextEditingController();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _stage = widget.stageId;
  }

  @override
  void dispose() {
    _notes.dispose();
    _comments.dispose();
    super.dispose();
  }

  void _save() {
    if (_type == null) {
      setState(() => _submitted = true);
      return;
    }
    Navigator.pop(
      context,
      LeadFollowUp(
        communicationDate: _communicated,
        communicationType: _type,
        communicationNotes: _notes.text.trim(),
        stageId: _stage,
        subStage: _subStage,
        nextFollowUpDate: _next,
        followUpStatus: _next == null ? '' : _status,
        followUpNotes: _comments.text.trim(),
        salesPersonId: _salesPerson,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lookups;
    final today = DateTime.now();
    return AppSheetFrame(
      title: 'Add communication',
      footer: AppButton(label: 'Save', expand: true, onPressed: _save),
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormGroup(
              title: 'Communication',
              children: [
                FormDateRow(
                  label: 'Date',
                  value: _communicated,
                  clearable: false,
                  firstDate: DateTime(today.year - 3),
                  lastDate: DateTime(today.year + 3, 12, 31),
                  onChanged: (v) =>
                      setState(() => _communicated = v ?? _communicated),
                ),
                FormSelectRow<int>(
                  label: 'Type',
                  required: true,
                  value: _type,
                  errorText: _submitted && _type == null
                      ? 'Choose the communication type'
                      : null,
                  options: [
                    for (final t in l.communicationTypes) (t.id, t.name),
                  ],
                  onChanged: (v) => setState(() => _type = v),
                ),
                FormTextRow(
                  label: 'What was discussed',
                  controller: _notes,
                  maxLines: 4,
                ),
                FormSelectRow<int>(
                  label: 'Lead stage',
                  value: _stage,
                  noneLabel: 'Not set',
                  options: [for (final s in l.stages) (s.id, s.name)],
                  onChanged: (v) => setState(() => _stage = v),
                ),
                FormSelectRow<int>(
                  label: 'Sub stage',
                  value: _subStage,
                  noneLabel: 'Not set',
                  options: [for (final s in l.subStages) (s.id, s.name)],
                  onChanged: (v) => setState(() => _subStage = v),
                ),
              ],
            ),
            FormGroup(
              title: 'Next follow-up',
              children: [
                FormDateRow(
                  label: 'Date',
                  value: _next,
                  firstDate: DateTime(today.year, today.month, today.day),
                  lastDate: DateTime(today.year + 3, 12, 31),
                  onChanged: (v) => setState(() => _next = v),
                ),
                if (_next != null) ...[
                  FormSelectRow<String>(
                    label: 'Status',
                    value: _status,
                    options: [
                      for (final (v, label) in followUpStatuses) (v, label),
                    ],
                    onChanged: (v) => setState(() => _status = v ?? 'Pending'),
                  ),
                  FormSelectRow<int>(
                    label: 'Sales person',
                    value: _salesPerson,
                    noneLabel: 'Not set',
                    options: [for (final p in l.salesPeople) (p.id, p.label)],
                    onChanged: (v) => setState(() => _salesPerson = v),
                  ),
                  FormTextRow(label: 'Comments', controller: _comments),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
