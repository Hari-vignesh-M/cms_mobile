import 'package:flutter/material.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';

import 'dart:async';

import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/utils/components/color/app_color.dart';

/// Web filters: life-cycle stage, product, converted by, converted date.
Future<CustomerFilter?> showCustomerFilterSheet(
  BuildContext context, {
  required CustomerFilter filter,
  required CustomerLookups lookups,
  required Future<List<String>> Function(String search) searchCities,
}) => showAppSheet<CustomerFilter>(
  context,
  (_) => _Sheet(filter: filter, lookups: lookups, searchCities: searchCities),
);

class _Sheet extends StatefulWidget {
  const _Sheet({
    required this.filter,
    required this.lookups,
    required this.searchCities,
  });
  final Future<List<String>> Function(String) searchCities;
  final CustomerFilter filter;
  final CustomerLookups lookups;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late CustomerFilter _f = widget.filter;

  @override
  Widget build(BuildContext context) {
    final l = widget.lookups;
    return AppSheetFrame(
      title: 'Filters',
      onReset: _f.activeCount == 0
          ? null
          : () => setState(() => _f = CustomerFilter(search: _f.search)),
      footer: AppButton(
        label: 'Show results',
        expand: true,
        onPressed: () => Navigator.pop(context, _f),
      ),
      child: Column(
        children: [
          FilterPick<int>(
            label: 'Life cycle stage',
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
          FilterRow(
            label: 'City',
            value: _f.city ?? 'Any',
            active: _f.city != null,
            onTap: () async {
              final r = await showAppSheet<Picked<String>>(
                context,
                (_) =>
                    _CitySheet(search: widget.searchCities, current: _f.city),
              );
              if (r != null) setState(() => _f = _f.copyWith(city: r.value));
            },
          ),
          const FilterDivider(),
          FilterPick<int>(
            label: 'Converted by',
            value: _f.convertedByUserId,
            options: [
              (null, 'Anyone'),
              for (final p in l.salesPeople) (p.id, p.label),
            ],
            onChanged: (v) =>
                setState(() => _f = _f.copyWith(convertedByUserId: v)),
          ),
          const FilterDivider(),
          FilterDates(
            label: 'Converted on',
            from: _f.from,
            to: _f.to,
            yearsBack: 5,
            onChanged: (a, b) =>
                setState(() => _f = _f.copyWith(from: a, to: b)),
          ),
        ],
      ),
    );
  }
}

/// Type to search the cities customers are in (`Customer/GetCities`).
class _CitySheet extends StatefulWidget {
  const _CitySheet({required this.search, this.current});
  final Future<List<String>> Function(String) search;
  final String? current;

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  final _q = TextEditingController();
  Timer? _debounce;
  List<String> _cities = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _run('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _run(String text) async {
    final r = await widget.search(text.trim());
    if (!mounted || text != _q.text) return;
    setState(() {
      _cities = r;
      _loading = false;
    });
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 300), () => _run(v));
  }

  @override
  Widget build(BuildContext context) => AppSheetFrame(
    title: 'City',
    padBody: false,
    onReset: widget.current == null
        ? null
        : () => Navigator.pop(context, const Picked<String>(null)),
    resetLabel: 'Clear',
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _q,
            onChanged: _onChanged,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search city',
              prefixIcon: Icon(Icons.search_rounded, size: 20),
            ),
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
          )
        else if (_cities.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No cities found',
              style: TextStyle(color: AppColorData.textHint),
            ),
          )
        else
          for (final c in _cities)
            ListTile(
              title: Text(c),
              trailing: c == widget.current
                  ? const Icon(Icons.check_rounded, color: AppColorData.primary)
                  : null,
              onTap: () => Navigator.pop(context, Picked<String>(c)),
            ),
      ],
    ),
  );
}
