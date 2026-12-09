import 'package:flutter/foundation.dart';
import 'package:cms/data/models/meta_lead/lead_dashboard_model.dart';
import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';

/// Contract between the view models and the Meta Lead data source.
///
/// View models depend only on this interface. Today it is implemented by
/// `MetaLeadDummyRepository` (in-memory); when the API is ready, add a
/// `MetaLeadApiRepository` that implements it and swap the registration in
/// `locator.dart`. Implementations throw `AppException` subclasses
/// (`NotFoundException`, `ValidationException`, `NetworkException`, …).
abstract class MetaLeadRepository {
  /// Ticks after every successful write so loaded screens can refresh.
  ValueListenable<int> get changes;

  List<String> get teamMembers;

  // ---- reads ---------------------------------------------------------------
  Future<LeadDashboardData> fetchDashboard(LeadDateRange range);
  Future<LeadPage> fetchLeads(LeadQuery q);

  /// Every lead matching [q], ignoring pagination (Excel export).
  Future<List<MetaLead>> fetchAllMatching(LeadQuery q);

  /// Lightweight list for lead pickers.
  Future<List<MetaLead>> fetchAllLeads();
  Future<MetaLead> fetchLead(String id);
  Future<List<String>> fetchLocations();
  Future<List<LeadFollowUp>> fetchFollowUps({String? leadId});
  Future<List<LeadDemo>> fetchDemos({String? leadId});
  Future<List<LeadStatusHistory>> fetchStatusHistory(String leadId);

  // ---- writes --------------------------------------------------------------
  Future<MetaLead> updateLead(MetaLead updated);
  Future<MetaLead> updateStatus(
    String leadId,
    LeadStatus to, {
    String remarks = '',
  });
  Future<LeadFollowUp> addFollowUp({
    required String leadId,
    required String remarks,
    DateTime? nextDate,
    required String assignedTo,
  });
  Future<void> completeFollowUp(String id, {String remarks = ''});
  Future<LeadDemo> scheduleDemo({
    required String leadId,
    required DateTime scheduledAt,
    required String assignedTo,
    String remarks = '',
  });
  Future<LeadDemo> rescheduleDemo(
    String demoId,
    DateTime scheduledAt, {
    String remarks = '',
  });
  Future<LeadDemo> updateDemoStatus(
    String demoId,
    DemoStatus to, {
    String remarks = '',
  });
}
