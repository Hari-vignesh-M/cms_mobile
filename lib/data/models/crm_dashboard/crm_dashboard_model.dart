/// CMS "Sales Dashboard" (web: `/api/Dashboard/...`). Every section is
/// optional: one that fails to load leaves the rest of the screen usable.
library;

import 'package:cms/data/models/crm_customer/crm_customer_model.dart';

num _n(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => _n(v).toInt();
String? _s(dynamic v) {
  final t = '${v ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();
  return t.isEmpty ? null : t;
}

DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse('$v');
List<Map<String, dynamic>> _list(dynamic v) => [
  for (final e in (v is List ? v : const []))
    if (e is Map<String, dynamic>) e,
];

// ------------------------------------------------------------- key numbers

/// Second number inside a card (the web's "Live | Agreement Signed").
class KpiSplit {
  const KpiSplit({
    required this.label,
    required this.value,
    this.hint,
    this.change,
    this.up = true,
  });
  final String label;
  final String value;
  final String? hint;
  final String? change;
  final bool up;
}

/// A headline card: value, change vs last period, 30-day sparkline, the
/// explanation the web shows on hover, and the customer list it opens.
class DashKpi {
  const DashKpi({
    required this.key,
    required this.label,
    required this.value,
    this.change,
    this.up = true,
    this.spark = const [],
    this.tooltip,
    this.hint,
    this.split,
    this.preset,
  });

  final String key;
  final String label;
  final String value;
  final String? change;
  final bool up;
  final List<num> spark;
  final String? tooltip;
  final String? hint;
  final KpiSplit? split;
  final CustomerPreset? preset;
}

/// `GetCustomerMetrics` as the web's four cards, with the same drill-downs.
List<DashKpi> parseKpis(Map<String, dynamic> j) {
  Map<String, dynamic> m(String k) =>
      j[k] is Map<String, dynamic> ? j[k] as Map<String, dynamic> : const {};
  String? change(Map<String, dynamic> x) => _s(x['change']);
  List<num> spark(Map<String, dynamic> x) => [
    for (final v in (x['spark'] as List?) ?? const []) _n(v),
  ];
  String? join(List<String?> parts) {
    final t = parts.whereType<String>().join(' + ');
    return t.isEmpty ? null : t;
  }

  String? count(dynamic v, String label) => v == null ? null : '$v $label';

  final active = m('activeCustomers');
  final pilot = m('pilotRunCustomers');
  final nego = m('negotiationCustomers');
  final disc = m('discontinuedCustomers');
  final paid = join([
    count(active['paidCount'], 'Paid'),
    count(active['partialCount'], 'Partial'),
  ]);
  final pilotSplit = join([
    count(pilot['trialCount'], 'Trial'),
    count(pilot['unpaidCount'], 'Unpaid'),
  ]);
  final negoSplit = join([
    count(nego['negotiationCount'], 'Negotiation'),
    count(nego['holdCount'], 'Hold'),
  ]);

  return [
    if (j.containsKey('activeCustomers'))
      DashKpi(
        key: 'live',
        label: 'Live Customer',
        value: '${active['value'] ?? 0}',
        change: change(active),
        up: active['up'] != false,
        spark: spark(active),
        hint: paid ?? 'Paid + partial',
        tooltip:
            'Customers with a Paid or Partial invoice (excludes Live & UnPaid).'
            '${paid == null ? '' : ' $paid.'}',
        split: KpiSplit(
          label: 'Agreement Signed',
          value: '${pilot['agreementSignedCount'] ?? 0}',
          hint: 'Awaiting go-live',
          change: _s(pilot['agreementSignedChange']),
          up: pilot['agreementSignedUp'] != false,
        ),
        preset: const CustomerPreset(
          label: 'Live customers',
          lifeCycleStages: '9',
          paymentStatusIds: [1, 3],
          matchPaymentOrStage: true,
        ),
      ),
    if (j.containsKey('pilotRunCustomers'))
      DashKpi(
        key: 'pilot',
        label: 'Pilot Run Customer',
        value: '${pilot['value'] ?? 0}',
        change: change(pilot),
        up: pilot['up'] != false,
        spark: spark(pilot),
        hint: pilotSplit,
        tooltip:
            'Customers in the pilot stages: Trial + Live & UnPaid'
            '${pilotSplit == null ? '' : ' ($pilotSplit)'}.',
        preset: const CustomerPreset(
          label: 'Pilot run customers',
          lifeCycleStages: '1,10',
        ),
      ),
    if (j.containsKey('negotiationCustomers'))
      DashKpi(
        key: 'negotiation',
        label: 'Negotiation Customer',
        value: '${nego['value'] ?? 0}',
        change: change(nego),
        up: nego['up'] != false,
        spark: spark(nego),
        hint: negoSplit,
        tooltip: 'Customers in the Negotiation & Hold stages.',
        preset: CustomerPreset(
          label: 'Negotiation customers',
          lifeCycleStages: _s(nego['stageIds']) ?? '5',
        ),
      ),
    if (j.containsKey('discontinuedCustomers'))
      DashKpi(
        key: 'discontinued',
        label: 'Discontinue Customers',
        value: '${disc['value'] ?? 0}',
        change: change(disc),
        // More discontinued customers is bad news.
        up: disc['up'] != false,
        spark: spark(disc),
        tooltip: 'Customers who have discontinued the service.',
        preset: const CustomerPreset(
          label: 'Discontinued customers',
          lifeCycleStages: '4',
        ),
      ),
  ];
}

// ---------------------------------------------------------------- pipeline

class LeadTemperature {
  const LeadTemperature({this.hot = 0, this.warm = 0, this.cold = 0});
  final int hot;
  final int warm;
  final int cold;
  int get total => hot + warm + cold;

  factory LeadTemperature.fromJson(Map<String, dynamic> j) {
    int c(String k) => j[k] is Map ? _i((j[k] as Map)['count']) : 0;
    return LeadTemperature(hot: c('Hot'), warm: c('Warm'), cold: c('Cold'));
  }
}

/// Sales activity for a period (`GetSalesStatusSummary`).
class SalesFunnel {
  const SalesFunnel({
    this.visited = 0,
    this.freshVisit = 0,
    this.revisit = 0,
    this.demonstrated = 0,
    this.trialStarted = 0,
    this.agreementSigned = 0,
    this.live = 0,
    this.communications = 0,
  });

  final int visited;
  final int freshVisit;
  final int revisit;
  final int demonstrated;
  final int trialStarted;
  final int agreementSigned;
  final int live;
  final int communications;

  bool get isEmpty =>
      visited + demonstrated + trialStarted + agreementSigned + live == 0;

  /// (drill metric, label, value) in funnel order.
  List<(String, String, int)> get stages => [
    ('visited', 'Visited', visited),
    ('demonstrated', 'Demonstrated', demonstrated),
    ('trialStarted', 'Trial started', trialStarted),
    ('agreementSigned', 'Agreement signed', agreementSigned),
    ('live', 'Live', live),
  ];

  factory SalesFunnel.fromJson(Map<String, dynamic> j) => SalesFunnel(
    visited: _i(j['visited']),
    freshVisit: _i(j['freshVisit']),
    revisit: _i(j['revisit']),
    demonstrated: _i(j['demonstrated']),
    trialStarted: _i(j['trialStarted']),
    agreementSigned: _i(j['agreementSigned']),
    live: _i(j['live']),
    communications: _i(j['communications']),
  );
}

// -------------------------------------------------------------------- team

class TeamDay {
  const TeamDay(this.date, this.visited);
  final DateTime date;
  final int visited;
}

class TeamMember {
  const TeamMember({
    required this.name,
    this.userId,
    this.visited = 0,
    this.freshVisit = 0,
    this.revisitVisit = 0,
    this.communications = 0,
    this.demos = 0,
    this.trials = 0,
    this.agreements = 0,
    this.onboarded = 0,
    this.live = 0,
    this.leadsHandled = 0,
    this.days = const [],
  });

  final int? userId;
  final String name;
  final int visited;
  final int freshVisit;
  final int revisitVisit;
  final int communications;
  final int demos;
  final int trials;
  final int agreements;
  final int onboarded;
  final int live;
  final int leadsHandled;
  final List<TeamDay> days;

  int get score => communications + demos + trials + agreements + live;

  /// Visit → demo conversion, in percent.
  int get visitToDemo => visited == 0 ? 0 : (demos / visited * 100).round();

  int metric(TeamMetric m) => switch (m) {
    TeamMetric.visits => visited,
    TeamMetric.comms => communications,
    TeamMetric.demos => demos,
    TeamMetric.trials => trials,
    TeamMetric.agreements => agreements,
    TeamMetric.onboarded => onboarded,
    TeamMetric.live => live,
    TeamMetric.leads => leadsHandled,
  };

  factory TeamMember.fromJson(Map<String, dynamic> j) => TeamMember(
    userId: j['userId'] == null ? null : _i(j['userId']),
    name: _s(j['fullName']) ?? 'Unknown',
    visited: _i(j['visited']),
    freshVisit: _i(j['freshVisit']),
    revisitVisit: _i(j['revisitVisit']),
    communications: _i(j['totalCommunications']),
    demos: _i(j['demosConducted']),
    trials: _i(j['trialStarted']),
    agreements: _i(j['agreementSigned']),
    onboarded: _i(j['onboarded']),
    live: _i(j['live']),
    leadsHandled: _i(j['leadsHandled']),
    days: [
      for (final d in _list(j['days']))
        if (_d(d['date']) != null) TeamDay(_d(d['date'])!, _i(d['visited'])),
    ],
  );
}

/// The web's productivity columns; [drill] is the drill-down metric name
/// (null where the web has no drill-down).
enum TeamMetric {
  visits('Visits', 'visited'),
  comms('Comms', null),
  demos('Demos', 'demonstrated'),
  trials('Trials', 'trialStarted'),
  agreements('Agreements', 'agreementSigned'),
  onboarded('Onboarded', null),
  live('Live', 'live'),
  leads('Leads handled', 'leadsHandled');

  const TeamMetric(this.label, this.drill);
  final String label;
  final String? drill;
}

/// "Leads and customers", "leads only" or "customers only".
enum TeamScope {
  all('All', 'all'),
  leads('Leads', 'leads'),
  customers('Customers', 'customers');

  const TeamScope(this.label, this.api);
  final String label;
  final String api;
}

/// Team date presets (web: Today / Yesterday / Last Week / Last Month /
/// Custom Date).
enum TeamRange {
  today('Today'),
  yesterday('Yesterday'),
  lastWeek('Last week'),
  lastMonth('Last month'),
  custom('Custom');

  const TeamRange(this.label);
  final String label;

  /// Inclusive day range for a preset ([custom] needs explicit dates).
  (DateTime, DateTime) resolve({DateTime? now, DateTime? from, DateTime? to}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    return switch (this) {
      TeamRange.today => (today, today),
      TeamRange.yesterday => (
        today.subtract(const Duration(days: 1)),
        today.subtract(const Duration(days: 1)),
      ),
      TeamRange.lastWeek => (today.subtract(const Duration(days: 6)), today),
      TeamRange.lastMonth => (today.subtract(const Duration(days: 29)), today),
      TeamRange.custom => (from ?? today, to ?? from ?? today),
    };
  }
}

class DemoDay {
  const DemoDay(this.date, this.demos, this.onboarded);
  final DateTime date;
  final int demos;
  final int onboarded;
}

class DemoTrend {
  const DemoTrend({this.demos = 0, this.onboarded = 0, this.days = const []});
  final int demos;
  final int onboarded;
  final List<DemoDay> days;

  factory DemoTrend.fromJson(Map<String, dynamic> j) => DemoTrend(
    demos: _i(j['totalDemoConducted']),
    onboarded: _i(j['totalOnboarded']),
    days: [
      for (final d in _list(j['days']))
        if (_d(d['date']) != null)
          DemoDay(_d(d['date'])!, _i(d['demoConducted']), _i(d['onboarded'])),
    ],
  );
}

/// One lead or customer behind a number (`GetSalesProductivityDrillDown`).
class DrillItem {
  const DrillItem({
    required this.entityType,
    required this.entityId,
    required this.name,
    this.date,
    this.detail,
  });

  final String entityType;
  final int entityId;
  final String name;
  final DateTime? date;
  final String? detail;

  bool get isLead => entityType.toLowerCase() == 'lead';

  factory DrillItem.fromJson(Map<String, dynamic> j) => DrillItem(
    entityType: _s(j['entityType']) ?? '',
    entityId: _i(j['entityId']),
    name: _s(j['name']) ?? '—',
    date: _d(j['date']),
    detail: _s(j['detail']),
  );
}

class DrillPage {
  const DrillPage(this.items, this.total);
  final List<DrillItem> items;
  final int total;
}

/// What a drill-down asks for: one person or everyone, a metric, a period,
/// optionally one day.
class DrillQuery {
  const DrillQuery({
    required this.metric,
    required this.from,
    required this.to,
    this.userId,
    this.scope = TeamScope.all,
    this.date,
  });

  final String metric;
  final int? userId;
  final DateTime from;
  final DateTime to;
  final TeamScope scope;
  final DateTime? date;
}

// ----------------------------------------------------------------- revenue

class RevenueMonth {
  const RevenueMonth(this.month, this.value);
  final DateTime month;
  final num value;
}

/// `GetRevenueTrend`: the last months up to this one, oldest first.
List<RevenueMonth> parseRevenueTrend(Map<String, dynamic> j, {DateTime? now}) {
  final rows = _list(j['monthWishData']);
  final n = now ?? DateTime.now();
  return [
    for (var i = 0; i < rows.length; i++)
      RevenueMonth(
        DateTime(n.year, n.month - (rows.length - 1 - i)),
        _n(rows[i]['totalRevenue']),
      ),
  ];
}

class ProductRevenue {
  const ProductRevenue(this.name, this.revenue, this.percent);
  final String name;
  final num revenue;
  final num percent;
}

class AgingBucket {
  const AgingBucket(this.label, this.amount, this.count);
  final String label;
  final num amount;
  final int count;
}

class OverdueInvoice {
  const OverdueInvoice({
    required this.customer,
    this.invoice,
    this.amount = 0,
    this.daysLate = 0,
  });
  final String customer;
  final String? invoice;
  final num amount;
  final int daysLate;
}

class PaymentOverview {
  const PaymentOverview({
    this.outstanding = 0,
    this.overdue = 0,
    this.outstandingInvoices = 0,
    this.overdueInvoices = 0,
    this.aging = const [],
    this.overdueList = const [],
  });

  final num outstanding;
  final num overdue;
  final int outstandingInvoices;
  final int overdueInvoices;
  final List<AgingBucket> aging;
  final List<OverdueInvoice> overdueList;

  factory PaymentOverview.fromJson(Map<String, dynamic> j) => PaymentOverview(
    outstanding: _n(j['outstandingPayment']),
    overdue: _n(j['overdueAmount']),
    outstandingInvoices: _i(j['outstandingInvoices']),
    overdueInvoices: _i(j['overdueInvoices']),
    aging: [
      for (final a in _list(j['aging']))
        AgingBucket('${a['label']}', _n(a['amount']), _i(a['count'])),
    ],
    overdueList: [
      for (final o in _list(j['overdueList']))
        OverdueInvoice(
          customer: _s(o['customer']) ?? '—',
          invoice: _s(o['invoice']),
          amount: _n(o['amount']),
          daysLate: _i(o['daysLate']),
        ),
    ],
  );
}

// --------------------------------------------------------------- customers

class CityStat {
  const CityStat(this.city, this.total, this.active);
  final String city;
  final int total;
  final int active;
}

class TopCustomer {
  const TopCustomer({
    required this.name,
    this.city,
    this.revenue = 0,
    this.products = const [],
  });

  final String name;
  final String? city;
  final num revenue;
  final List<String> products;

  factory TopCustomer.fromJson(Map<String, dynamic> j) => TopCustomer(
    name: '${j['customerName'] ?? ''}',
    city: _s(j['city']),
    revenue: _n(j['revenue']),
    products: [
      for (final p in (j['products'] as List?) ?? const [])
        if (p is Map) '${p['productName']}',
    ],
  );
}

class ActiveClient {
  const ActiveClient({
    required this.property,
    this.userName,
    this.device,
    this.appVersion,
    this.lastLogin,
    this.logins = 0,
  });
  final String property;
  final String? userName;
  final String? device;
  final String? appVersion;
  final DateTime? lastLogin;
  final int logins;
}

class ActiveDay {
  const ActiveDay(this.date, this.clients, this.logins);
  final DateTime date;
  final int clients;
  final int logins;
}

/// Customers' staff logging in to the product (`UserActivity/GetActiveClients`).
class ActiveClients {
  const ActiveClients({
    this.total = 0,
    this.clients = const [],
    this.daily = const [],
  });
  final int total;
  final List<ActiveClient> clients;
  final List<ActiveDay> daily;

  int get logins => daily.fold(0, (a, d) => a + d.logins);

  factory ActiveClients.fromJson(Map<String, dynamic> j) => ActiveClients(
    total: _i(j['totalActiveClients']),
    clients: [
      for (final c in _list(j['clients']))
        ActiveClient(
          property: _s(c['propertyName']) ?? _s(c['propertyId']) ?? '—',
          userName: _s(c['userName']),
          device: _s(c['deviceName']),
          appVersion: _s(c['appVersion']),
          lastLogin: _d(c['lastLogin'])?.toLocal(),
          logins: _i(c['loginCount']),
        ),
    ],
    daily: [
      for (final d in _list(j['daily']))
        if (_d(d['date']) != null)
          ActiveDay(
            _d(d['date'])!,
            _i(d['activeClients']),
            _i(d['totalLogins']),
          ),
    ],
  );
}

// -------------------------------------------------------------- the screen

/// Everything except the team section (which has its own period).
class DashboardData {
  const DashboardData({
    this.kpis = const [],
    this.temperature,
    this.funnel,
    this.revenue = const [],
    this.products = const [],
    this.payments,
    this.cities = const [],
    this.topCustomers = const [],
    this.activeClients,
    this.failed = const [],
  });

  final List<DashKpi> kpis;
  final LeadTemperature? temperature;

  /// Last 30 days.
  final SalesFunnel? funnel;
  final List<RevenueMonth> revenue;
  final List<ProductRevenue> products;
  final PaymentOverview? payments;
  final List<CityStat> cities;
  final List<TopCustomer> topCustomers;
  final ActiveClients? activeClients;

  /// Sections that could not be loaded, for a quiet notice.
  final List<String> failed;
}

class TeamData {
  const TeamData({
    this.members = const [],
    this.demo,
    this.status,
    this.failed = const [],
  });
  final List<TeamMember> members;
  final DemoTrend? demo;
  final SalesFunnel? status;
  final List<String> failed;
}
