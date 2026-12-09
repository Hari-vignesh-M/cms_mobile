import 'package:flutter/material.dart';
import 'package:cms/common_widgets/widgets/common_card.dart';
import 'package:cms/common_widgets/widgets/common_date_filter_bar.dart';
import 'package:cms/common_widgets/widgets/common_dropdown.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/color/lead_status_colors.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_list_viewmodel.dart';

/// Search + status / location / demo / date filters + sort for All Leads.
class LeadsFilterBar extends StatefulWidget {
  const LeadsFilterBar({super.key, required this.vm});
  final MetaLeadListViewModel vm;

  @override
  State<LeadsFilterBar> createState() => _LeadsFilterBarState();
}

class _LeadsFilterBarState extends State<LeadsFilterBar> {
  late final TextEditingController _search = TextEditingController(
    text: widget.vm.search,
  );
  bool _showFilters = false;

  @override
  void didUpdateWidget(covariant LeadsFilterBar old) {
    super.didUpdateWidget(old);
    // Filters were cleared from outside (e.g. the "Clear" button).
    if (widget.vm.search.isEmpty && _search.text.trim().isNotEmpty) {
      _search.clear();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int get _activeCount {
    final vm = widget.vm;
    return [
      vm.status != null,
      vm.location != null,
      vm.demo != DemoFilter.all,
      vm.dateRange != null,
    ].where((e) => e).length;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final mobile = AppResponsive.isMobile(context);

    final searchField = SizedBox(
      height: 44,
      child: TextField(
        controller: _search,
        onChanged: vm.setSearch,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search by name, email or contact number',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _search.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _search.clear();
                    vm.setSearch('');
                    setState(() {});
                  },
                ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );

    final sort = FilterDropdown<LeadSort>(
      hint: 'Sort',
      width: mobile ? double.infinity : 160,
      value: vm.sort,
      items: [
        for (final s in LeadSort.values)
          DropdownMenuItem<LeadSort?>(value: s, child: Text(s.label)),
      ],
      onChanged: (v) => vm.setSort(v ?? LeadSort.latest),
    );

    final filterItems = <Widget>[
      FilterDropdown<LeadStatus>(
        hint: 'All statuses',
        width: mobile ? 170 : 190,
        value: vm.status,
        items: [
          const DropdownMenuItem<LeadStatus?>(
            value: null,
            child: Text('All statuses'),
          ),
          for (final s in LeadStatus.values)
            DropdownMenuItem<LeadStatus?>(
              value: s,
              child: Row(
                children: [
                  Icon(Icons.circle, size: 9, color: s.color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(s.label, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
        ],
        onChanged: vm.setStatus,
      ),
      FilterDropdown<String>(
        hint: 'All locations',
        width: 160,
        value: vm.location,
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('All locations'),
          ),
          for (final l in vm.locations)
            DropdownMenuItem<String?>(value: l, child: Text(l)),
        ],
        onChanged: vm.setLocation,
      ),
      FilterDropdown<DemoFilter>(
        hint: 'Demo needed',
        width: 160,
        value: vm.demo == DemoFilter.all ? null : vm.demo,
        items: [
          const DropdownMenuItem<DemoFilter?>(
            value: null,
            child: Text('Demo: Any'),
          ),
          const DropdownMenuItem<DemoFilter?>(
            value: DemoFilter.yes,
            child: Text('Demo: Yes'),
          ),
          const DropdownMenuItem<DemoFilter?>(
            value: DemoFilter.no,
            child: Text('Demo: No'),
          ),
        ],
        onChanged: (v) => vm.setDemo(v ?? DemoFilter.all),
      ),
      _DateButton(range: vm.dateRange, onPick: (r) => vm.setDateRange(r)),
      if (vm.query.hasFilters)
        TextButton.icon(
          onPressed: () {
            _search.clear();
            vm.clearFilters();
          },
          icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
          label: const Text('Clear'),
        ),
    ];

    final filters = Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: filterItems,
    );

    if (mobile) {
      final filterBtn = Stack(
        clipBehavior: Clip.none,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _showFilters = !_showFilters),
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: _showFilters || _activeCount > 0
                    ? AppGradients.primary
                    : null,
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColorData.border),
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 22,
                color: _showFilters || _activeCount > 0
                    ? Colors.white
                    : AppColorData.primary,
              ),
            ),
          ),
          if (_activeCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Color(0xFFE11D48),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$_activeCount',
                  style: AppTextTheme.style(
                    size: 10,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: TextField(
                    controller: _search,
                    onChanged: vm.setSearch,
                    style: Theme.of(context).textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Search name, email or phone',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _search.clear();
                                vm.setSearch('');
                                setState(() {});
                              },
                            ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              filterBtn,
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: _showFilters
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [sort, const SizedBox(height: 10), filters],
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mobile) ...[
              searchField,
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: sort),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () =>
                        setState(() => _showFilters = !_showFilters),
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(
                      _activeCount == 0 ? 'Filters' : 'Filters ($_activeCount)',
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: _showFilters
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: filters,
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ] else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: 340, child: searchField),
                  sort,
                  ...filterItems,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.range, required this.onPick});
  final LeadDateRange? range;
  final ValueChanged<LeadDateRange?> onPick;

  @override
  Widget build(BuildContext context) {
    final active = range != null;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final picked = await pickDateRange(context, initial: range);
        if (picked != null) {
          onPick(LeadDateRange.custom(picked.start, picked.end));
        }
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 12, right: 6),
        decoration: BoxDecoration(
          color: active ? AppColorData.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColorData.primary : AppColorData.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.date_range_rounded,
              size: 18,
              color: AppColorData.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              active
                  ? '${AppFormat.date(range!.start)} – ${AppFormat.date(range!.end)}'
                  : 'Date range',
              style: AppTextTheme.style(
                size: 12.5,
                weight: active ? FontWeight.w600 : FontWeight.w500,
                color: active
                    ? AppColorData.textPrimary
                    : AppColorData.textHint,
              ),
            ),
            if (active)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 16),
                onPressed: () => onPick(null),
              )
            else
              const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}
