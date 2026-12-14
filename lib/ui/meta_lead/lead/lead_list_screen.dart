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
import 'package:cms/ui/meta_lead/lead/lead_card.dart';
import 'package:cms/ui/meta_lead/lead/lead_filter_sheet.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/viewModel/crm_lead_view_model/crm_lead_viewmodel.dart';

/// Lead tab: the web's Lead list. Search, filter sheet, add, and tap a lead
/// for its detail. Loads more as you scroll.
class LeadListScreen extends StatefulWidget {
  const LeadListScreen({super.key});

  @override
  State<LeadListScreen> createState() => _LeadListScreenState();
}

class _LeadListScreenState extends State<LeadListScreen> {
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _search = TextEditingController(
    text: context.read<CrmLeadViewModel>().filter.search,
  );
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        context.read<CrmLeadViewModel>().loadMore();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<CrmLeadViewModel>();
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
      () => context.read<CrmLeadViewModel>().setSearch(v),
    );
  }

  Future<void> _export() async {
    final r = await context.read<CrmLeadViewModel>().exportCsv();
    if (!mounted) return;
    if (!r.ok) AppToast.error(context, r.message);
  }

  Future<void> _filters() async {
    final vm = context.read<CrmLeadViewModel>();
    final next = await showLeadFilterSheet(
      context,
      filter: vm.filter,
      lookups: vm.lookups,
    );
    if (next != null) await vm.applyFilter(next);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CrmLeadViewModel>();
    final canAdd = context.watch<AccessViewModel>().canWrite(AccessMenu.lead);
    final filtered =
        vm.filter.activeCount > 0 || vm.filter.search.trim().isNotEmpty;

    Widget status = const SizedBox.shrink();
    if (vm.loading && vm.leads.isEmpty) {
      status = const LoadingState(message: 'Loading leads…');
    } else if (vm.error != null && vm.leads.isEmpty) {
      status = ErrorState(message: vm.error!, onRetry: vm.load);
    } else if (vm.leads.isEmpty) {
      status = EmptyState(
        title: 'No leads found',
        message: filtered
            ? 'Nothing matches these filters.'
            : 'Convert an enquiry from Lead Inbox, or add a lead.',
        icon: Icons.people_alt_outlined,
        image: null,
        action: filtered
            ? AppOutlineButton(
                label: 'Clear filters',
                onPressed: vm.clearFilters,
              )
            : !canAdd
            ? null
            : AppButton(
                label: 'Add lead',
                icon: Icons.add_rounded,
                onPressed: () => context.go(RouterNames.leadNew),
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        itemCount: vm.leads.length + 2,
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
                              hintText: 'Search leads',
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
                      if (canAdd) ...[
                        const SizedBox(width: 8),
                        SquareIconButton(
                          icon: Icons.add_rounded,
                          tooltip: 'Add lead',
                          filled: true,
                          onTap: () => context.go(RouterNames.leadNew),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      vm.total == 1 ? '1 lead' : '${vm.total} leads',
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
          if (i == vm.leads.length + 1) {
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
          final lead = vm.leads[i - 1];
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: LeadCard(
              lead: lead,
              // Meta rows are inbox enquiries (leadId 0): work them in Inbox.
              onTap: () => context.go(
                lead.isMeta
                    ? RouterNames.leadInbox
                    : RouterNames.leadDetailsPath('${lead.id}'),
              ),
              onCall: lead.phone == null
                  ? null
                  : () => callLead(context, lead.phone!, name: lead.name),
            ),
          );
        },
      ),
    );
  }
}
