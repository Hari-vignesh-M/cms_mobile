import 'package:flutter/foundation.dart';
import 'package:cms/data/models/meta_lead/lead_dashboard_model.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_dummy_data.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// In-memory implementation of [MetaLeadRepository] (placeholder data).
///
/// For now it is backed by in-memory dummy data ([MetaLeadDummyData]) but the
/// public surface is async and exception based, exactly like an API client, so
/// the view models do not change when the real endpoints are plugged in.
///
/// It is registered as a singleton so every screen sees the same data, and
/// [changes] ticks after every write so loaded screens can refresh themselves.
class MetaLeadDummyRepository implements MetaLeadRepository {
  // ignore: prefer_initializing_formals
  MetaLeadDummyRepository({required SessionService session})
    : _session = session {
    final store = MetaLeadDummyData.generate();
    _leads = store.leads;
    _followUps = store.followUps;
    _demos = store.demos;
    _history = store.history;
    _seq = store.sequence;
  }

  static const Duration _latency = Duration(milliseconds: 350);

  late List<MetaLead> _leads;
  late List<LeadFollowUp> _followUps;
  late List<LeadDemo> _demos;
  late List<LeadStatusHistory> _history;
  late int _seq;

  /// Incremented after every successful write.
  @override
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  final SessionService _session;

  @override
  List<String> get teamMembers => MetaLeadDummyData.team;

  Future<T> _run<T>(T Function() fn) async {
    await Future<void>.delayed(_latency);
    return fn();
  }

  void _commit() => changes.value++;

  String _id(String prefix) => '$prefix${_seq++}';

  MetaLead _lead(String id) => _leads.firstWhere(
    (l) => l.id == id,
    orElse: () => throw const NotFoundException('Lead not found.'),
  );

  // ---------------------------------------------------------------- reads --

  @override
  Future<LeadDashboardData> fetchDashboard(LeadDateRange range) => _run(() {
    final now = DateTime.now();
    final inRange = _leads.where((l) => range.contains(l.createdAt)).toList();

    final counts = {for (final s in LeadStatus.values) s: 0};
    for (final l in inRange) {
      counts[l.status] = counts[l.status]! + 1;
    }

    // Trailing six months, independent of the quick filter.
    final monthly = <MonthlyLeadPoint>[];
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final count = _leads
          .where(
            (l) =>
                l.createdAt.year == month.year &&
                l.createdAt.month == month.month,
          )
          .length;
      monthly.add(MonthlyLeadPoint(month, count));
    }

    final byCampaign = <String, int>{};
    for (final l in inRange) {
      byCampaign[l.campaignName] = (byCampaign[l.campaignName] ?? 0) + 1;
    }
    final campaigns =
        byCampaign.entries
            .map((e) => CampaignLeadPoint(e.key, e.value))
            .toList()
          ..sort((a, b) => b.count.compareTo(a.count));

    const demoStages = {
      LeadStatus.demoScheduled,
      LeadStatus.demoCompleted,
      LeadStatus.converted,
    };
    final funnel = [
      ConversionStage('Leads received', inRange.length),
      ConversionStage(
        'Contacted',
        inRange.where((l) => l.status != LeadStatus.newLead).length,
      ),
      ConversionStage(
        'Reached demo',
        inRange.where((l) => demoStages.contains(l.status)).length,
      ),
      ConversionStage('Converted', counts[LeadStatus.converted]!),
    ];

    final upcoming = _demos.where((d) => d.isUpcoming).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final pending = _followUps.where((f) => f.isPending).toList()
      ..sort((a, b) => a.nextFollowUpDate!.compareTo(b.nextFollowUpDate!));
    final recent = ([
      ..._leads,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt))).take(5).toList();

    return LeadDashboardData(
      statusCounts: counts,
      monthly: monthly,
      campaigns: campaigns,
      funnel: funnel,
      upcomingDemos: upcoming.take(5).toList(),
      pendingFollowUps: pending.take(5).toList(),
      recentLeads: recent,
    );
  });

  List<MetaLead> _filtered(LeadQuery q) {
    final term = q.search.trim().toLowerCase();
    final termDigits = term.replaceAll(RegExp(r'[^0-9]'), '');
    final list = _leads.where((l) {
      if (term.isNotEmpty) {
        final phoneDigits = l.phone.replaceAll(RegExp(r'[^0-9]'), '');
        final hit =
            l.name.toLowerCase().contains(term) ||
            l.email.toLowerCase().contains(term) ||
            (termDigits.isNotEmpty && phoneDigits.contains(termDigits));
        if (!hit) return false;
      }
      if (q.status != null && l.status != q.status) return false;
      if (q.location != null && l.location != q.location) return false;
      if (q.demo == DemoFilter.yes && !l.needDemo) return false;
      if (q.demo == DemoFilter.no && l.needDemo) return false;
      if (q.dateRange != null && !q.dateRange!.contains(l.createdAt)) {
        return false;
      }
      return true;
    }).toList();

    switch (q.sort) {
      case LeadSort.latest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case LeadSort.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case LeadSort.nameAsc:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return list;
  }

  @override
  Future<LeadPage> fetchLeads(LeadQuery q) => _run(() {
    final all = _filtered(q);
    final totalPages = all.isEmpty ? 1 : (all.length / q.pageSize).ceil();
    final page = q.page.clamp(1, totalPages);
    final start = (page - 1) * q.pageSize;
    final items = all.skip(start).take(q.pageSize).toList();
    return LeadPage(
      items: items,
      total: all.length,
      page: page,
      pageSize: q.pageSize,
    );
  });

  /// Every lead matching [q], ignoring pagination (used for Excel export).
  @override
  Future<List<MetaLead>> fetchAllMatching(LeadQuery q) =>
      _run(() => _filtered(q));

  /// Lightweight list for lead pickers.
  @override
  Future<List<MetaLead>> fetchAllLeads() => _run(() => List.of(_leads));

  @override
  Future<MetaLead> fetchLead(String id) => _run(() => _lead(id));

  @override
  Future<List<String>> fetchLocations() =>
      _run(() => (_leads.map((l) => l.location).toSet().toList()..sort()));

  @override
  Future<List<LeadFollowUp>> fetchFollowUps({String? leadId}) => _run(() {
    final list =
        _followUps.where((f) => leadId == null || f.leadId == leadId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  });

  @override
  Future<List<LeadDemo>> fetchDemos({String? leadId}) => _run(() {
    final list =
        _demos.where((d) => leadId == null || d.leadId == leadId).toList()
          ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return list;
  });

  @override
  Future<List<LeadStatusHistory>> fetchStatusHistory(String leadId) => _run(() {
    final list = _history.where((h) => h.leadId == leadId).toList()
      ..sort((a, b) => b.changedAt.compareTo(a.changedAt));
    return list;
  });

  // ---------------------------------------------------------------- writes -

  @override
  Future<MetaLead> updateLead(MetaLead updated) => _run(() {
    final idx = _leads.indexWhere((l) => l.id == updated.id);
    if (idx < 0) throw const NotFoundException('Lead not found.');
    _leads[idx] = updated;
    // Keep the denormalised names on follow-ups / demos in step.
    for (var i = 0; i < _followUps.length; i++) {
      if (_followUps[i].leadId == updated.id) {
        _followUps[i] = _followUps[i].copyWith(leadName: updated.name);
      }
    }
    for (var i = 0; i < _demos.length; i++) {
      if (_demos[i].leadId == updated.id) {
        _demos[i] = _demos[i].copyWith(
          leadName: updated.name,
          leadLocation: updated.location,
        );
      }
    }
    _commit();
    return updated;
  });

  void _applyStatus(String leadId, LeadStatus to, String remarks, String by) {
    final idx = _leads.indexWhere((l) => l.id == leadId);
    final from = _leads[idx].status;
    _leads[idx] = _leads[idx].copyWith(status: to);
    _history.add(
      LeadStatusHistory(
        id: _id('H'),
        leadId: leadId,
        fromStatus: from,
        toStatus: to,
        changedAt: DateTime.now(),
        changedBy: by,
        remarks: remarks,
      ),
    );
  }

  @override
  Future<MetaLead> updateStatus(
    String leadId,
    LeadStatus to, {
    String remarks = '',
  }) => _run(() {
    final lead = _lead(leadId);
    if (lead.status == to) {
      throw ValidationException('Lead is already marked as "${to.label}".');
    }
    _applyStatus(leadId, to, remarks.trim(), _session.user.name);
    _commit();
    return _lead(leadId);
  });

  @override
  Future<LeadFollowUp> addFollowUp({
    required String leadId,
    required String remarks,
    DateTime? nextDate,
    required String assignedTo,
  }) => _run(() {
    final lead = _lead(leadId);
    if (remarks.trim().isEmpty) {
      throw const ValidationException('Please add follow-up remarks.');
    }
    final today = DateTime.now();
    if (nextDate != null &&
        nextDate.isBefore(DateTime(today.year, today.month, today.day))) {
      throw const ValidationException(
        'Next follow-up date cannot be in the past.',
      );
    }
    final fu = LeadFollowUp(
      id: _id('F'),
      leadId: leadId,
      leadName: lead.name,
      remarks: remarks.trim(),
      createdAt: DateTime.now(),
      createdBy: _session.user.name,
      assignedTo: assignedTo,
      nextFollowUpDate: nextDate == null
          ? null
          : DateTime(nextDate.year, nextDate.month, nextDate.day),
    );
    _followUps.add(fu);
    _commit();
    return fu;
  });

  @override
  Future<void> completeFollowUp(String id, {String remarks = ''}) => _run(() {
    final idx = _followUps.indexWhere((f) => f.id == id);
    if (idx < 0) throw const NotFoundException('Follow-up not found.');
    _followUps[idx] = _followUps[idx].copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
      completionRemarks: remarks.trim().isEmpty
          ? 'Marked as done.'
          : remarks.trim(),
    );
    _commit();
  });

  @override
  Future<LeadDemo> scheduleDemo({
    required String leadId,
    required DateTime scheduledAt,
    required String assignedTo,
    String remarks = '',
  }) => _run(() {
    final lead = _lead(leadId);
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw const ValidationException(
        'Demo date and time must be in the future.',
      );
    }
    final already = _demos.any(
      (d) => d.leadId == leadId && d.status == DemoStatus.scheduled,
    );
    if (already) {
      throw const ValidationException(
        'This lead already has a scheduled demo. Reschedule it instead.',
      );
    }
    final demo = LeadDemo(
      id: _id('D'),
      leadId: leadId,
      leadName: lead.name,
      leadLocation: lead.location,
      scheduledAt: scheduledAt,
      status: DemoStatus.scheduled,
      assignedTo: assignedTo,
      createdAt: DateTime.now(),
      remarks: remarks.trim(),
    );
    _demos.add(demo);

    final idx = _leads.indexWhere((l) => l.id == leadId);
    _leads[idx] = _leads[idx].copyWith(needDemo: true);
    if (lead.status != LeadStatus.converted &&
        lead.status != LeadStatus.lost &&
        lead.status != LeadStatus.demoScheduled) {
      _applyStatus(
        leadId,
        LeadStatus.demoScheduled,
        'Demo scheduled.',
        _session.user.name,
      );
    }
    _commit();
    return demo;
  });

  @override
  Future<LeadDemo> rescheduleDemo(
    String demoId,
    DateTime scheduledAt, {
    String remarks = '',
  }) => _run(() {
    final idx = _demos.indexWhere((d) => d.id == demoId);
    if (idx < 0) throw const NotFoundException('Demo not found.');
    final demo = _demos[idx];
    if (demo.status != DemoStatus.scheduled) {
      throw const ValidationException(
        'Only scheduled demos can be rescheduled.',
      );
    }
    if (!scheduledAt.isAfter(DateTime.now())) {
      throw const ValidationException(
        'Demo date and time must be in the future.',
      );
    }
    _demos[idx] = demo.copyWith(
      scheduledAt: scheduledAt,
      remarks: remarks.trim().isEmpty ? demo.remarks : remarks.trim(),
      rescheduleCount: demo.rescheduleCount + 1,
    );
    _commit();
    return _demos[idx];
  });

  @override
  Future<LeadDemo> updateDemoStatus(
    String demoId,
    DemoStatus to, {
    String remarks = '',
  }) => _run(() {
    final idx = _demos.indexWhere((d) => d.id == demoId);
    if (idx < 0) throw const NotFoundException('Demo not found.');
    final demo = _demos[idx];
    if (demo.status != DemoStatus.scheduled) {
      throw ValidationException(
        'This demo is already ${demo.status.label.toLowerCase()}.',
      );
    }
    if (to == DemoStatus.scheduled) {
      throw const ValidationException(
        'Use reschedule to change the demo time.',
      );
    }
    _demos[idx] = demo.copyWith(
      status: to,
      remarks: remarks.trim().isEmpty ? demo.remarks : remarks.trim(),
    );

    final lead = _lead(demo.leadId);
    final open =
        lead.status != LeadStatus.converted && lead.status != LeadStatus.lost;
    if (open &&
        to == DemoStatus.completed &&
        lead.status != LeadStatus.demoCompleted) {
      _applyStatus(
        lead.id,
        LeadStatus.demoCompleted,
        'Demo completed.',
        _session.user.name,
      );
    } else if (open &&
        to == DemoStatus.cancelled &&
        lead.status == LeadStatus.demoScheduled) {
      _applyStatus(
        lead.id,
        LeadStatus.followUpRequired,
        'Demo cancelled – follow up needed.',
        _session.user.name,
      );
    }
    _commit();
    return _demos[idx];
  });
}
