import 'package:cms/data/models/crm_dashboard/crm_dashboard_model.dart';
import 'package:cms/data/repositories/crm_dashboard/crm_dashboard_repo.dart';
import 'package:cms/services/api/api_client.dart';

/// Sales dashboard over `/api/Dashboard/...`. Every call is independent, so a
/// failing section (for example one the user may not read) is skipped.
class CrmDashboardApiRepository implements CrmDashboardRepository {
  CrmDashboardApiRepository(this._api);

  final ApiClient _api;

  static String _p(int v) => v.toString().padLeft(2, '0');

  /// Local time without a zone, as the web sends it.
  static String stamp(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_p(d.month)}-${_p(d.day)}T'
      '${_p(d.hour)}:${_p(d.minute)}:${_p(d.second)}';

  static DateTime _start(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _end(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59);

  static String _range(DateTime from, DateTime to) =>
      'startDate=${stamp(_start(from))}&endDate=${stamp(_end(to))}';

  Future<T?> Function<T>(String, Future<T> Function()) _guard(
    List<String> failed,
  ) => <T>(String name, Future<T> Function() f) async {
    try {
      return await f();
    } catch (_) {
      failed.add(name);
      return null;
    }
  };

  @override
  Future<DashboardData> load() async {
    final now = DateTime.now();
    final failed = <String>[];
    final guard = _guard(failed);
    final last30 = _range(now.subtract(const Duration(days: 29)), now);
    final year = _range(DateTime(now.year), now);

    final r = await Future.wait<Object?>([
      guard('Key numbers', () async {
        return parseKpis(
          await _api.post('Dashboard/GetCustomerMetrics', body: {}),
        );
      }),
      guard('Lead temperature', () async {
        return LeadTemperature.fromJson(
          await _api.post('Dashboard/GetLeadMonthlyDetails'),
        );
      }),
      guard('Sales funnel', () async {
        return SalesFunnel.fromJson(
          await _api.post('Dashboard/GetSalesStatusSummary?$last30'),
        );
      }),
      guard('Revenue trend', () async {
        return parseRevenueTrend(
          await _api.post('Dashboard/GetRevenueTrend?$year'),
        );
      }),
      guard('Revenue by product', () async {
        final j = await _api.post('Dashboard/GetProductRevenue?$year');
        return [
          for (final p in (j['products'] as List?) ?? const [])
            if (p is Map)
              ProductRevenue(
                '${p['productName'] ?? ''}',
                num.tryParse('${p['revenue']}') ?? 0,
                num.tryParse('${p['percentage']}') ?? 0,
              ),
        ];
      }),
      guard('Collections', () async {
        final j = await _api.post('Dashboard/PaymentOverview', body: {});
        final d = j['data'];
        return PaymentOverview.fromJson(
          d is Map<String, dynamic> ? d : const {},
        );
      }),
      guard('Top cities', () async {
        final j = await _api.post('Dashboard/GetCityBreakdown', body: {});
        return [
          for (final c in (j['cities'] as List?) ?? const [])
            if (c is Map)
              CityStat(
                '${c['city'] ?? '—'}',
                num.tryParse('${c['totalCustomers']}')?.toInt() ?? 0,
                num.tryParse('${c['activeCustomers']}')?.toInt() ?? 0,
              ),
        ];
      }),
      guard('Top customers', () async {
        final j = await _api.post('Dashboard/GetTopCustomer', body: {});
        return [
          for (final c in (j['customers'] as List?) ?? const [])
            if (c is Map<String, dynamic>) TopCustomer.fromJson(c),
        ];
      }),
      guard('Active clients', () async {
        final j = await _api.get('UserActivity/GetActiveClients?days=7');
        final d = j['data'];
        return ActiveClients.fromJson(d is Map<String, dynamic> ? d : j);
      }),
    ]);

    return DashboardData(
      kpis: (r[0] as List<DashKpi>?) ?? const [],
      temperature: r[1] as LeadTemperature?,
      funnel: r[2] as SalesFunnel?,
      revenue: (r[3] as List<RevenueMonth>?) ?? const [],
      products: (r[4] as List<ProductRevenue>?) ?? const [],
      payments: r[5] as PaymentOverview?,
      cities: (r[6] as List<CityStat>?) ?? const [],
      topCustomers: (r[7] as List<TopCustomer>?) ?? const [],
      activeClients: r[8] as ActiveClients?,
      failed: failed,
    );
  }

  @override
  Future<TeamData> loadTeam(DateTime from, DateTime to, TeamScope scope) async {
    final failed = <String>[];
    final guard = _guard(failed);
    final range = _range(from, to);
    final r = await Future.wait<Object?>([
      guard('Sales productivity', () async {
        final j = await _api.post(
          'Dashboard/GetSalesProductivity?$range&scope=${scope.api}',
        );
        return [
          for (final p in (j['salesPersons'] as List?) ?? const [])
            if (p is Map<String, dynamic>) TeamMember.fromJson(p),
        ];
      }),
      guard('Demo vs onboarded', () async {
        return DemoTrend.fromJson(
          await _api.post('Dashboard/GetDemoOnboardingTrend?$range'),
        );
      }),
      guard('Sales status', () async {
        return SalesFunnel.fromJson(
          await _api.post('Dashboard/GetSalesStatusSummary?$range'),
        );
      }),
    ]);
    return TeamData(
      members: (r[0] as List<TeamMember>?) ?? const [],
      demo: r[1] as DemoTrend?,
      status: r[2] as SalesFunnel?,
      failed: failed,
    );
  }

  @override
  Future<DrillPage> drill(
    DrillQuery q, {
    int page = 1,
    int limit = 10,
    String search = '',
  }) async {
    final j = await _api.post(
      'Dashboard/GetSalesProductivityDrillDown',
      body: {
        // The server wants a number here even for "everyone".
        'userId': q.userId ?? 0,
        'allSalesPersons': q.userId == null,
        'startDate': stamp(_start(q.from)),
        'endDate': stamp(_end(q.to)),
        'scope': q.scope.api,
        'metric': q.metric,
        'date': q.date == null ? null : stamp(_start(q.date!)),
        'pagination': {'page': page, 'limit': limit},
        'search': search,
      },
    );
    return DrillPage([
      for (final e in (j['items'] as List?) ?? const [])
        if (e is Map<String, dynamic>) DrillItem.fromJson(e),
    ], num.tryParse('${j['totalCount']}')?.toInt() ?? 0);
  }
}
