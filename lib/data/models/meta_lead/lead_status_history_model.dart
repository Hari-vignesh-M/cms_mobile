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

  factory LeadStatusHistory.fromJson(Map<String, dynamic> json) =>
      LeadStatusHistory(
        id: json['id'].toString(),
        leadId: json['leadId'].toString(),
        fromStatus: json['fromStatus'] == null
            ? null
            : LeadStatus.fromName(json['fromStatus'] as String?),
        toStatus: LeadStatus.fromName(json['toStatus'] as String?),
        changedAt: DateTime.parse(json['changedAt'] as String),
        changedBy: json['changedBy'] as String? ?? '',
        remarks: json['remarks'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'leadId': leadId,
    'fromStatus': fromStatus?.name,
    'toStatus': toStatus.name,
    'changedAt': changedAt.toIso8601String(),
    'changedBy': changedBy,
    'remarks': remarks,
  };
}
