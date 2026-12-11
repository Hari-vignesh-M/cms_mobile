import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';

/// Filters for the Lead Inbox. Returns the new filter, or null when
/// dismissed. Search and status live on the screens themselves.
Future<InboxFilter?> showInboxFilterSheet(
  BuildContext context, {
  required InboxFilter filter,
  required InboxOptions options,
}) => showAppSheet<InboxFilter>(
  context,
  (_) => _FilterSheet(filter: filter, options: options),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.filter, required this.options});
  final InboxFilter filter;
  final InboxOptions options;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late InboxFilter _f = widget.filter;

  @override
  Widget build(BuildContext context) {
    final o = widget.options;
    return AppSheetFrame(
      title: 'Filters',
      onReset: _f.activeCount == 0
          ? null
          : () => setState(
              () => _f = InboxFilter(search: _f.search, status: _f.status),
            ),
      footer: AppButton(
        label: 'Show results',
        expand: true,
        onPressed: () => Navigator.pop(context, _f),
      ),
      child: Column(
        children: [
          FilterPick<String>(
            label: 'Assigned to',
            value: _f.assignedTo,
            options: [
              (null, 'Anyone'),
              ('me', 'Me'),
              ('unassigned', 'Unassigned'),
              for (final u in o.users) ('${u.id}', u.name),
            ],
            onChanged: (v) => setState(() => _f = _f.copyWith(assignedTo: v)),
          ),
          const FilterDivider(),
          FilterSegments<String?>(
            options: const [
              (null, 'All'),
              ('Paid', 'Paid'),
              ('Organic', 'Organic'),
            ],
            value: _f.adType,
            onChanged: (v) => setState(() => _f = _f.copyWith(adType: v)),
          ),
          if (o.sources.isNotEmpty) ...[
            const FilterDivider(),
            FilterPick<String>(
              label: 'Source',
              value: _f.source,
              options: [
                (null, 'Any'),
                for (final s in o.sources) (s.value, s.label),
              ],
              onChanged: (v) => setState(() => _f = _f.copyWith(source: v)),
            ),
          ],
          if (o.campaigns.isNotEmpty) ...[
            const FilterDivider(),
            FilterPick<String>(
              label: 'Campaign',
              value: _f.campaignId,
              options: [
                (null, 'Any'),
                for (final s in o.campaigns) (s.value, s.label),
              ],
              onChanged: (v) => setState(() => _f = _f.copyWith(campaignId: v)),
            ),
          ],
          if (o.forms.isNotEmpty) ...[
            const FilterDivider(),
            FilterPick<String>(
              label: 'Form',
              value: _f.formId,
              options: [
                (null, 'All forms'),
                for (final s in o.forms) (s.value, s.label),
              ],
              onChanged: (v) => setState(() => _f = _f.copyWith(formId: v)),
            ),
          ],
          const FilterDivider(),
          FilterDates(
            label: 'Received',
            from: _f.from,
            to: _f.to,
            onChanged: (a, b) =>
                setState(() => _f = _f.copyWith(from: a, to: b)),
          ),
        ],
      ),
    );
  }
}
