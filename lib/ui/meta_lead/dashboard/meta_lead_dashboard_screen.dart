import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/button_widgets/common_elevated_button.dart';
import 'package:cms/common_widgets/widgets/common_date_filter_bar.dart';
import 'package:cms/common_widgets/widgets/common_page_header.dart';
import 'package:cms/common_widgets/widgets/common_state_widgets.dart';
import 'package:cms/common_widgets/widgets/common_two_column.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/meta_lead/dashboard/widgets/dashboard_charts.dart';
import 'package:cms/ui/meta_lead/dashboard/widgets/dashboard_lists.dart';
import 'package:cms/ui/meta_lead/dashboard/widgets/dashboard_summary_cards.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/responsive/app_responsive.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_dashboard_viewmodel.dart';
import 'package:cms/viewModel/meta_lead_view_model/meta_lead_list_viewmodel.dart';

class MetaLeadDashboardScreen extends StatefulWidget {
  const MetaLeadDashboardScreen({super.key});

  @override
  State<MetaLeadDashboardScreen> createState() =>
      _MetaLeadDashboardScreenState();
}

class _MetaLeadDashboardScreenState extends State<MetaLeadDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MetaLeadDashboardViewModel>().ensureLoaded();
    });
  }

  void _openLead(String id) => context.go(RouterNames.leadDetailsPath(id));

  void _openLeadsFiltered(LeadStatus? status) {
    final vm = context.read<MetaLeadDashboardViewModel>();
    context.read<MetaLeadListViewModel>().applyDashboardFilter(
      status,
      vm.range,
    );
    context.go(RouterNames.metaLeads);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaLeadDashboardViewModel>();
    final pad = AppResponsive.pagePadding(context);
    final data = vm.data;
    final mobile = AppResponsive.isMobile(context);
    final gap = mobile ? 12.0 : 20.0;

    Widget body;
    if (data == null) {
      body = vm.state == ViewState.error
          ? ErrorState(message: vm.errorMsg, onRetry: vm.reload)
          : const LoadingState(message: 'Loading dashboard…');
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardSummaryCards(data: data, onTap: _openLeadsFiltered),
          SizedBox(height: gap),
          TwoColumn(
            leftFlex: 5,
            rightFlex: 6,
            left: StatusDonutCard(data: data),
            right: MonthlyLeadsCard(data: data),
          ),
          SizedBox(height: gap),
          TwoColumn(
            leftFlex: 6,
            rightFlex: 5,
            left: CampaignBarCard(data: data),
            right: ConversionOverviewCard(data: data),
          ),
          SizedBox(height: gap),
          TwoColumn(
            left: UpcomingDemosCard(
              demos: data.upcomingDemos,
              onOpenLead: _openLead,
              onViewAll: () => context.go(RouterNames.metaLeadDemoSchedule),
            ),
            right: PendingFollowUpsCard(
              followUps: data.pendingFollowUps,
              onOpenLead: _openLead,
              onViewAll: () => context.go(RouterNames.metaLeadFollowUps),
            ),
          ),
          SizedBox(height: gap),
          RecentLeadsCard(
            leads: data.recentLeads,
            onOpenLead: _openLead,
            onViewAll: () => context.go(RouterNames.metaLeads),
          ),
        ],
      );
    }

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
                    if (mobile)
                      MobileRangeTabs(
                        range: vm.range,
                        onQuick: vm.setFilter,
                        onCustom: vm.setCustomRange,
                      )
                    else ...[
                      PageHeader(
                        title: 'Meta Lead Dashboard',
                        subtitle:
                            'Showing leads created ${vm.range.start == vm.range.end ? 'on ${AppFormat.date(vm.range.start)}' : 'between ${AppFormat.date(vm.range.start)} and ${AppFormat.date(vm.range.end)}'}',
                        actions: [
                          AppOutlineButton(
                            label: 'Refresh',
                            icon: Icons.refresh_rounded,
                            onPressed: vm.isBusy ? null : vm.reload,
                          ),
                          AppButton(
                            label: 'View All Leads',
                            icon: Icons.people_alt_rounded,
                            onPressed: () => context.go(RouterNames.metaLeads),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      DateFilterBar(
                        range: vm.range,
                        onQuick: vm.setFilter,
                        onCustom: vm.setCustomRange,
                      ),
                    ],
                    SizedBox(height: gap),
                    body,
                  ],
                ),
              ),
            ),
          ),
        ),
        if (data != null && vm.isBusy)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 3),
          ),
      ],
    );
  }
}
