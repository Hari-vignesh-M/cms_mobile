import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';

/// Web filters: type (Leads / Customers), sales person, follow-up status.
Future<FollowUpFilter?> showFollowUpFilterSheet(
  BuildContext context, {
  required FollowUpFilter filter,
  required List<String> salesPeople,
  required List<String> statuses,
}) => showAppSheet<FollowUpFilter>(
  context,
  (_) => _Sheet(filter: filter, people: salesPeople, statuses: statuses),
);

class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.filter,
    required this.people,
    required this.statuses,
  });
  final FollowUpFilter filter;
  final List<String> people;
  final List<String> statuses;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late FollowUpFilter _f = widget.filter;

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: 'Filters',
    onReset: _f.activeCount == 0
        ? null
        : () => setState(() => _f = FollowUpFilter(search: _f.search)),
    footer: AppButton(
      label: 'Show results',
      expand: true,
      onPressed: () => Navigator.pop(context, _f),
    ),
    child: Column(
      children: [
        FilterSegments<String?>(
          options: const [
            (null, 'All'),
            ('Lead', 'Leads'),
            ('Customer', 'Customers'),
          ],
          value: _f.type,
          onChanged: (v) => setState(() => _f = _f.copyWith(type: v)),
        ),
        const FilterDivider(),
        FilterPick<String>(
          label: 'Sales person',
          value: _f.salesPerson,
          options: [(null, 'Anyone'), for (final p in widget.people) (p, p)],
          onChanged: (v) => setState(() => _f = _f.copyWith(salesPerson: v)),
        ),
        const FilterDivider(),
        FilterPick<String>(
          label: 'Follow-up status',
          value: _f.status,
          options: [(null, 'Any'), for (final s in widget.statuses) (s, s)],
          onChanged: (v) => setState(() => _f = _f.copyWith(status: v)),
        ),
      ],
    ),
  );
}
