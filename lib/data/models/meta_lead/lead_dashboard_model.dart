import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';

class MonthlyLeadPoint {
  const MonthlyLeadPoint(this.month, this.count);
  final DateTime month;
  final int count;
}

class CampaignLeadPoint {
  const CampaignLeadPoint(this.campaign, this.count);
  final String campaign;
  final int count;
}

class ConversionStage {
  const ConversionStage(this.label, this.count);
  final String label;
  final int count;
}

class LeadDashboardData {
  const LeadDashboardData({
    required this.statusCounts,
    required this.monthly,
    required this.campaigns,
    required this.funnel,
    required this.upcomingDemos,
    required this.pendingFollowUps,
    required this.recentLeads,
  });

  final Map<LeadStatus, int> statusCounts;
  final List<MonthlyLeadPoint> monthly;
  final List<CampaignLeadPoint> campaigns;
  final List<ConversionStage> funnel;
  final List<LeadDemo> upcomingDemos;
  final List<LeadFollowUp> pendingFollowUps;
  final List<MetaLead> recentLeads;

  int countOf(LeadStatus s) => statusCounts[s] ?? 0;

  int get totalLeads => statusCounts.values.fold(0, (a, b) => a + b);

  /// Converted ÷ total, as a percentage (0 when there are no leads).
  double get conversionRate =>
      totalLeads == 0 ? 0 : countOf(LeadStatus.converted) / totalLeads * 100;

  double get lossRate =>
      totalLeads == 0 ? 0 : countOf(LeadStatus.lost) / totalLeads * 100;
}
