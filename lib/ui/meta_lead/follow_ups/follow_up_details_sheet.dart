import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_follow_up_view_model/crm_follow_up_viewmodel.dart';

/// What the user chose in the details sheet.
enum FollowUpDetailsAction { sendReminder, openRecord }

/// The web's "Details and Reminder History" panel: the follow-up's facts,
/// its notes, a Send Reminder button and every reminder sent so far.
Future<FollowUpDetailsAction?> showFollowUpDetailsSheet(
  BuildContext context,
  UpcomingFollowUp item, {
  required bool canSend,
}) => showAppSheet<FollowUpDetailsAction>(
  context,
  (_) => _DetailsSheet(item: item, canSend: canSend),
);

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet({required this.item, required this.canSend});

  final UpcomingFollowUp item;
  final bool canSend;

  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  late final Future<List<ReminderLog>> _history = context
      .read<CrmFollowUpViewModel>()
      .history(widget.item);

  String _status(String? s) => s == 'OnHold' ? 'On Hold' : (s ?? '');

  @override
  Widget build(BuildContext context) {
    final f = widget.item;
    String? d(DateTime? v) => v == null ? null : AppFormat.date(v);
    final facts = <(String, String?)>[
      ('Type', f.entityType),
      ('Code', f.code),
      ('Company', f.companyName),
      (
        'Contact',
        [
          f.contactPerson,
          f.phone,
        ].where((e) => (e ?? '').isNotEmpty).join(' · '),
      ),
      ('Follow-up date', d(f.nextFollowUpDate)),
      ('Status', _status(f.followUpStatus)),
      ('Salesperson', f.salesPersonName),
      (
        'Last communication',
        [
          d(f.lastCommunicationDate),
          f.communicationTypeName,
        ].where((e) => (e ?? '').isNotEmpty).join(' · '),
      ),
    ];

    return AppSheetFrame(
      title: f.name,
      subtitle: 'Follow-up details',
      footer: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pop(context, FollowUpDetailsAction.openRecord),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(f.isLead ? 'Open lead' : 'Open customer'),
            ),
          ),
          if (widget.canSend) ...[
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, FollowUpDetailsAction.sendReminder),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Send reminder'),
              ),
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading('Follow-up'),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (label, value) in facts)
                    SizedBox(width: w, child: _Fact(label, value)),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _Fact('Follow-up notes', f.followUpNotes, multiline: true),
          const SizedBox(height: 12),
          _Fact('Communication notes', f.communicationNotes, multiline: true),
          const SizedBox(height: 18),
          _Heading('Reminder history'),
          FutureBuilder<List<ReminderLog>>(
            future: _history,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                );
              }
              final logs = snap.data ?? const <ReminderLog>[];
              if (snap.hasError || logs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    snap.hasError
                        ? 'Could not load the reminder history.'
                        : 'No reminders sent yet',
                    style: AppTextTheme.style(
                      size: 13.5,
                      color: AppColorData.textHint,
                    ),
                  ),
                );
              }
              return Column(children: [for (final l in logs) _LogTile(l)]);
            },
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text.toUpperCase(),
      style: AppTextTheme.style(
        size: 11.5,
        weight: FontWeight.w800,
        color: AppColorData.textHint,
      ).copyWith(letterSpacing: 0.8),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.multiline = false});

  final String label;
  final String? value;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final v = (value ?? '').trim();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColorData.pageBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextTheme.style(
              size: 11.5,
              weight: FontWeight.w600,
              color: AppColorData.textHint,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            v.isEmpty ? '--' : v,
            maxLines: multiline ? null : 2,
            overflow: multiline ? null : TextOverflow.ellipsis,
            style: AppTextTheme.style(
              size: 13.5,
              weight: FontWeight.w600,
              color: AppColorData.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile(this.l);
  final ReminderLog l;

  @override
  Widget build(BuildContext context) {
    final who =
        '${l.recipientName ?? l.recipient ?? '--'}'
        '${l.recipientType == 'SalesPerson' ? ' (salesperson)' : ' (extra)'}';
    final meta = [
      if (l.sentDate != null) AppFormat.dateTime(l.sentDate!),
      l.notificationType == 'Auto' ? 'Daily auto' : 'Manual',
      if ((l.sentByName ?? '').isNotEmpty) 'by ${l.sentByName}',
      if ((l.recipient ?? '').isNotEmpty) l.recipient!,
    ].join(' · ');
    final c = l.failed ? AppColorData.danger : AppColorData.success;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColorData.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            l.failed
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: c,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.channel ?? 'Reminder'} to $who',
                        style: AppTextTheme.style(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: AppColorData.textPrimary,
                        ),
                      ),
                    ),
                    if ((l.deliveryStatus ?? '').isNotEmpty)
                      Text(
                        l.deliveryStatus!,
                        style: AppTextTheme.style(
                          size: 12,
                          weight: FontWeight.w700,
                          color: c,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  style: AppTextTheme.style(
                    size: 12,
                    color: AppColorData.textSecondary,
                  ),
                ),
                if ((l.errorMessage ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    l.errorMessage!,
                    style: AppTextTheme.style(
                      size: 12,
                      color: AppColorData.danger,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
