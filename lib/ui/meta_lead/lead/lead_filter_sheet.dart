import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';

/// Web "Advanced Filter": stage, product, source, sales person, date range.
Future<LeadFilter?> showLeadFilterSheet(
  BuildContext context, {
  required LeadFilter filter,
  required LeadLookups lookups,
}) => showAppSheet<LeadFilter>(
  context,
  (_) => _Sheet(filter: filter, lookups: lookups),
);

class _Sheet extends StatefulWidget {
  const _Sheet({required this.filter, required this.lookups});
  final LeadFilter filter;
  final LeadLookups lookups;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late LeadFilter _f = widget.filter;

  @override
  Widget build(BuildContext context) {
    final l = widget.lookups;
    return AppSheetFrame(
      title: 'Filters',
      onReset: _f.activeCount == 0
          ? null
          : () => setState(() => _f = LeadFilter(search: _f.search)),
      footer: AppButton(
        label: 'Show results',
        expand: true,
        onPressed: () => Navigator.pop(context, _f),
      ),
      child: Column(
        children: [
          FilterPick<int>(
            label: 'Lead stage',
            value: _f.stageId,
            options: [(null, 'Any'), for (final s in l.stages) (s.id, s.name)],
            onChanged: (v) => setState(() => _f = _f.copyWith(stageId: v)),
          ),
          const FilterDivider(),
          FilterPick<int>(
            label: 'Product',
            value: _f.productId,
            options: [
              (null, 'Any'),
              for (final p in l.products) (p.id, p.name),
            ],
            onChanged: (v) => setState(() => _f = _f.copyWith(productId: v)),
          ),
          const FilterDivider(),
          FilterPick<int>(
            label: 'Lead source',
            value: _f.sourceId,
            options: [(null, 'Any'), for (final s in l.sources) (s.id, s.name)],
            onChanged: (v) => setState(() => _f = _f.copyWith(sourceId: v)),
          ),
          const FilterDivider(),
          FilterPick<String>(
            label: 'Lead type',
            value: _f.category,
            options: const [
              ('Manual', 'Manual leads'),
              ('Meta', 'Meta ad leads'),
              ('', 'Both'),
            ],
            onChanged: (v) =>
                setState(() => _f = _f.copyWith(category: v ?? 'Manual')),
          ),
          const FilterDivider(),
          FilterPick<String>(
            label: 'Sales person',
            value: _f.salesPerson,
            options: [
              (null, 'Anyone'),
              for (final p in l.salesPeople) (p.userName, p.label),
            ],
            onChanged: (v) => setState(() => _f = _f.copyWith(salesPerson: v)),
          ),
          const FilterDivider(),
          FilterDates(
            label: 'Created',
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
