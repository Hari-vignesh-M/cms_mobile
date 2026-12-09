import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';

enum DateFilterType {
  today('Today'),
  thisWeek('This Week'),
  thisMonth('This Month'),
  custom('Custom Range');

  const DateFilterType(this.label);
  final String label;
}

/// An inclusive [start]..[end] day range resolved from a quick filter or a
/// custom pick.
class LeadDateRange {
  const LeadDateRange._(this.type, this.start, this.end);

  final DateFilterType type;
  final DateTime start;
  final DateTime end;

  factory LeadDateRange.quick(DateFilterType type, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    switch (type) {
      case DateFilterType.today:
        return LeadDateRange._(type, today, today);
      case DateFilterType.thisWeek:
        final start = today.subtract(Duration(days: today.weekday - 1));
        return LeadDateRange._(type, start, start.add(const Duration(days: 6)));
      case DateFilterType.thisMonth:
        return LeadDateRange._(
          type,
          DateTime(today.year, today.month, 1),
          DateTime(today.year, today.month + 1, 0),
        );
      case DateFilterType.custom:
        return LeadDateRange._(type, today, today);
    }
  }

  factory LeadDateRange.custom(DateTime start, DateTime end) => LeadDateRange._(
    DateFilterType.custom,
    DateTime(start.year, start.month, start.day),
    DateTime(end.year, end.month, end.day),
  );

  bool contains(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}

enum DemoFilter {
  all('All'),
  yes('Yes'),
  no('No');

  const DemoFilter(this.label);
  final String label;
}

enum LeadSort {
  latest('Latest first'),
  oldest('Oldest first'),
  nameAsc('Name A–Z');

  const LeadSort(this.label);
  final String label;
}

/// Everything the All Leads screen can ask the data layer for.
class LeadQuery {
  const LeadQuery({
    this.search = '',
    this.status,
    this.location,
    this.demo = DemoFilter.all,
    this.dateRange,
    this.sort = LeadSort.latest,
    this.page = 1,
    this.pageSize = 10,
  });

  final String search;
  final LeadStatus? status;
  final String? location;
  final DemoFilter demo;
  final LeadDateRange? dateRange;
  final LeadSort sort;
  final int page;
  final int pageSize;

  bool get hasFilters =>
      search.isNotEmpty ||
      status != null ||
      location != null ||
      demo != DemoFilter.all ||
      dateRange != null;
}

class LeadPage {
  const LeadPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<MetaLead> items;
  final int total;
  final int page;
  final int pageSize;

  int get totalPages => total == 0 ? 1 : (total / pageSize).ceil();
  int get fromIndex => total == 0 ? 0 : (page - 1) * pageSize + 1;
  int get toIndex => total == 0 ? 0 : fromIndex + items.length - 1;
}
