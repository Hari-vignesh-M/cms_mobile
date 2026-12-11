import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';
import 'package:cms/data/repositories/crm_dashboard/crm_dashboard_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Sales dashboard: the main sections load once; the team section has its
/// own period and scope, like the web.
class CrmDashboardViewModel extends BaseViewModel {
  CrmDashboardViewModel({CrmDashboardRepository? repo})
    : _repo = repo ?? locator<CrmDashboardRepository>();

  final CrmDashboardRepository _repo;

  DashboardData? data;
  bool loading = false;
  String? error;
  DateTime? updatedAt;

  TeamRange range = TeamRange.today;
  DateTime? customFrom;
  DateTime? customTo;
  TeamScope scope = TeamScope.all;
  TeamData? team;
  bool teamLoading = false;
  int _teamToken = 0;

  (DateTime, DateTime) get teamDates =>
      range.resolve(from: customFrom, to: customTo);

  Future<void> load() async {
    loading = true;
    error = null;
    notify();
    try {
      data = await _repo.load();
      updatedAt = DateTime.now();
    } catch (e) {
      error = messageOf(e);
    }
    loading = false;
    notify();
    await loadTeam();
  }

  Future<void> loadTeam() async {
    final token = ++_teamToken;
    teamLoading = true;
    notify();
    final (from, to) = teamDates;
    try {
      final t = await _repo.loadTeam(from, to, scope);
      if (token != _teamToken) return;
      team = t;
    } catch (e) {
      if (token != _teamToken) return;
      team = TeamData(failed: [messageOf(e)]);
    }
    teamLoading = false;
    notify();
  }

  Future<void> setRange(TeamRange r, {DateTime? from, DateTime? to}) {
    range = r;
    if (r == TeamRange.custom) {
      customFrom = from;
      customTo = to;
    }
    return loadTeam();
  }

  Future<void> setScope(TeamScope s) {
    if (s == scope) return Future.value();
    scope = s;
    return loadTeam();
  }

  Future<DrillPage> drill(
    DrillQuery q, {
    int page = 1,
    String search = '',
    int limit = 10,
  }) => _repo.drill(q, page: page, search: search, limit: limit);

  /// A drill-down over the team's current period and scope.
  DrillQuery teamQuery(String metric, {int? userId, DateTime? date}) {
    final (from, to) = teamDates;
    return DrillQuery(
      metric: metric,
      userId: userId,
      from: from,
      to: to,
      scope: scope,
      date: date,
    );
  }

  /// The pipeline funnel covers the last 30 days.
  DrillQuery funnelQuery(String metric) {
    final now = DateTime.now();
    return DrillQuery(
      metric: metric,
      from: now.subtract(const Duration(days: 29)),
      to: now,
    );
  }
}
