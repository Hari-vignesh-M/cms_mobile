import 'package:cms/data/models/meta_lead/lead_status.dart';

/// One row of a lead's status audit trail.
class LeadStatusHistory {
  const LeadStatusHistory({
    required this.id,
    required this.leadId,
    required this.fromStatus,
    required this.toStatus,
    required this.changedAt,
    required this.changedBy,
    this.remarks = '',
  });

  final String id;
  final String leadId;

  /// Null for the very first entry (the lead was just created).
  final LeadStatus? fromStatus;
  final LeadStatus toStatus;
  final DateTime changedAt;
  final String changedBy;
  final String remarks;
}
