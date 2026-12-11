import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cms/common_widgets/widgets/form_kit.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/viewModel/access_view_model/access_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/customers/customer_actions.dart';
import 'package:cms/ui/meta_lead/customers/customer_card.dart';
import 'package:cms/ui/meta_lead/customers/customer_filter_sheet.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_customer_view_model/crm_customer_viewmodel.dart';

/// Customer tab: the web's Customer list. Search, filters, tap for details.
/// Customers are created by converting a lead, so there is no "add" here.
class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _search = TextEditingController(
    text: context.read<CrmCustomerViewModel>().filter.search,
  );
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        context.read<CrmCustomerViewModel>().loadMore();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<CrmCustomerViewModel>();
      vm.ensureLookups();
      vm.load();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => context.read<CrmCustomerViewModel>().setSearch(v),
    );
  }

  Future<void> _filters() async {
    final vm = context.read<CrmCustomerViewModel>();
    final next = await showCustomerFilterSheet(
      context,
      filter: vm.filter,
      lookups: vm.lookups,
      searchCities: vm.cities,
    );
    if (next != null) await vm.applyFilter(next);
  }

  Future<void> _export() async {
    final r = await context.read<CrmCustomerViewModel>().exportCsv();
    if (!mounted) return;
    if (!r.ok) AppToast.error(context, r.message);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmCustomerViewModel>();
    final filtered =
        vm.filter.activeCount > 0 || vm.filter.search.trim().isNotEmpty;

    Widget status = const SizedBox.shrink();
    if (vm.loading && vm.customers.isEmpty) {
      status = const LoadingState(message: 'Loading customers…');
    } else if (vm.error != null && vm.customers.isEmpty) {
      status = ErrorState(message: vm.error!, onRetry: vm.load);
    } else if (vm.customers.isEmpty) {
      status = EmptyState(
        title: 'No customers found',
        message: filtered
            ? 'Nothing matches these filters.'
            : 'Open a lead and choose "Convert to customer".',
        icon: Icons.apartment_rounded,
        image: null,
        action: filtered
            ? AppOutlineButton(
                label: 'Clear filters',
                onPressed: vm.clearFilters,
              )
            : AppButton(
                label: 'Go to leads',
                icon: Icons.people_alt_outlined,
                onPressed: () => context.go(RouterNames.metaLeads),
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        itemCount: vm.customers.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: TextField(
                            controller: _search,
                            onChanged: _onSearch,
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              hintText: 'Search customers',
                              prefixIcon: Icon(Icons.search_rounded, size: 20),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        isLabelVisible: vm.filter.activeCount > 0,
                        label: Text('${vm.filter.activeCount}'),
                        backgroundColor: AppColorData.primary,
                        child: SquareIconButton(
                          icon: Icons.tune_rounded,
                          tooltip: 'Filters',
                          onTap: _filters,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SquareIconButton(
                        icon: Icons.file_download_outlined,
                        tooltip: 'Export',
                        onTap: _export,
                      ),
                      if (context.watch<AccessViewModel>().canWrite(
                        AccessMenu.customer,
                      )) ...[
                        const SizedBox(width: 8),
                        SquareIconButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Add customer',
                          filled: true,
                          onTap: () => context.go(RouterNames.customerNew),
                        ),
                      ],
                    ],
                  ),
                ),
                if (vm.filter.preset != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: InputChip(
                        avatar: const Icon(Icons.insights_rounded, size: 16),
                        label: Text(vm.filter.preset!.label),
                        onDeleted: () =>
                            vm.applyFilter(vm.filter.copyWith(preset: null)),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      vm.total == 1 ? '1 customer' : '${vm.total} customers',
                      style: AppTextTheme.style(
                        size: 12,
                        weight: FontWeight.w700,
                        color: AppColorData.textHint,
                      ),
                    ),
                  ),
                ),
                status,
              ],
            );
          }
          if (i == vm.customers.length + 1) {
            return vm.loadingMore
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  )
                : const SizedBox.shrink();
          }
          final c = vm.customers[i - 1];
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: CustomerCard(
              customer: c,
              stageName: vm.lookups.stageName(c.stageId),
              onTap: () =>
                  context.go(RouterNames.customerDetailsPath('${c.id}')),
              onCall: c.phone == null
                  ? null
                  : () => callLead(context, c.phone!, name: c.name),
              onMenu: () => showCustomerActions(context, c),
            ),
          );
        },
      ),
    );
  }
}
