import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';

abstract class CrmDashboardRepository {
  /// Key numbers, pipeline, revenue and customers.
  Future<DashboardData> load();

  /// Team productivity, demo trend and sales status for a period.
  Future<TeamData> loadTeam(DateTime from, DateTime to, TeamScope scope);

  /// The leads and customers behind one number.
  Future<DrillPage> drill(
    DrillQuery q, {
    int page = 1,
    int limit = 10,
    String search = '',
  });
}
