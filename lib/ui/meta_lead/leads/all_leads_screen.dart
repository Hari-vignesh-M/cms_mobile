import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_page_header.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/leads/widgets/lead_card.dart';
import 'package:cms/ui/meta_lead/leads/widgets/leads_filter_bar.dart';
import 'package:cms/ui/meta_lead/leads/widgets/leads_pagination.dart';
import 'package:cms/ui/meta_lead/leads/widgets/leads_table.dart';
import 'package:cms/ui/meta_lead/widgets/edit_lead_dialog.dart';
import 'package:cms/ui/meta_lead/widgets/lead_actions.dart';
import 'package:cms/ui/meta_lead/widgets/update_status_dialog.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_list_viewmodel.dart';

class AllLeadsScreen extends StatefulWidget {
  const AllLeadsScreen({super.key});

  @override
  State<AllLeadsScreen> createState() => _AllLeadsScreenState();
}

class _AllLeadsScreenState extends State<AllLeadsScreen> {
  late final LeadActions _actions = LeadActions(
    onOpen: (l) => context.go(RouterNames.leadDetailsPath(l.id)),
    onEdit: _edit,
    onCall: (l) => callLead(context, l.phone, name: l.name),
    onStatus: (l, s) => _changeStatus(l, s),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaLeadListViewModel>().ensureLoaded();
    });
  }

  Future<void> _changeStatus(MetaLead lead, LeadStatus preselect) async {
    final vm = context.read<MetaLeadListViewModel>();
    final input = await showUpdateStatusDialog(
      context,
      lead,
      preselect: preselect,
    );
    if (input == null || !mounted) return;
    final res = await vm.quickUpdateStatus(lead, input.status, input.remarks);
    if (mounted) AppToast.show(context, res.message, isError: !res.ok);
  }

  Future<void> _edit(MetaLead lead) async {
    final vm = context.read<MetaLeadListViewModel>();
    final updated = await showEditLeadDialog(context, lead);
    if (updated == null || !mounted) return;
    final res = await vm.updateLead(updated);
    if (mounted) AppToast.show(context, res.message, isError: !res.ok);
  }

  Future<void> _export() async {
    final res = await context.read<MetaLeadListViewModel>().exportToExcel();
    if (mounted) AppToast.show(context, res.message, isError: !res.ok);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaLeadListViewModel>();
    final pad = AppResponsive.pagePadding(context);
    final result = vm.result;

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: vm.reload,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              pad,
              pad,
              pad,
              pad + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(vm, result),
                    const SizedBox(height: 12),
                    LeadsFilterBar(vm: vm),
                    const SizedBox(height: 18),
                    _body(vm),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (vm.refreshing || vm.isActionBusy)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
      ],
    );
  }

  Widget _header(MetaLeadListViewModel vm, dynamic result) {
    final subtitle = result == null
        ? 'Leads captured from Meta lead ads'
        : '${result.total} lead${result.total == 1 ? '' : 's'} found';
    final export = result == null ? null : _export;
    if (AppResponsive.isMobile(context)) {
      return Row(
        children: [
          Expanded(
            child: Text(
              subtitle,
              style: AppTextTheme.style(
                size: 13,
                weight: FontWeight.w700,
                color: AppColorData.textSecondary,
              ),
            ),
          ),
          AppTonalButton(
            label: vm.exporting ? 'Exporting…' : 'Export',
            icon: Icons.file_download_outlined,
            onPressed: vm.exporting ? null : export,
          ),
        ],
      );
    }
    return PageHeader(
      title: 'All Leads',
      subtitle: subtitle,
      actions: [
        AppButton(
          label: 'Export to Excel',
          icon: Icons.file_download_outlined,
          loading: vm.exporting,
          onPressed: export,
        ),
      ],
    );
  }

  Widget _body(MetaLeadListViewModel vm) {
    final result = vm.result;
    if (result == null) {
      return vm.state == ViewState.error
          ? ErrorState(message: vm.errorMsg, onRetry: vm.reload)
          : const LoadingState(message: 'Loading leads…');
    }
    if (result.items.isEmpty) {
      return EmptyState(
        icon: Icons.person_search_rounded,
        title: vm.query.hasFilters
            ? 'No leads match your filters'
            : 'No leads yet',
        message: vm.query.hasFilters
            ? 'Try changing or clearing the filters.'
            : 'New leads from your Meta campaigns will show up here.',
        action: vm.query.hasFilters
            ? AppOutlineButton(
                label: 'Clear filters',
                icon: Icons.filter_alt_off_rounded,
                onPressed: vm.clearFilters,
              )
            : null,
      );
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth >= 900) {
              return LeadsTable(leads: result.items, actions: _actions);
            }
            final columns = c.maxWidth >= 640 ? 2 : 1;
            const gap = 14.0;
            final w = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final l in result.items)
                  SizedBox(
                    width: w,
                    child: LeadCard(lead: l, actions: _actions),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        LeadsPagination(
          page: result,
          pageSize: vm.pageSize,
          onPage: vm.goToPage,
          onPageSize: vm.setPageSize,
        ),
      ],
    );
  }
}
