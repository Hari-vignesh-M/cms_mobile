import 'package:cms/data/models/meta_lead/lead_status.dart';

class LeadDemo {
  const LeadDemo({
    required this.id,
    required this.leadId,
    required this.leadName,
    required this.leadLocation,
    required this.scheduledAt,
    required this.status,
    required this.assignedTo,
    required this.createdAt,
    this.remarks = '',
    this.rescheduleCount = 0,
  });

  final String id;
  final String leadId;
  final String leadName;
  final String leadLocation;
  final DateTime scheduledAt;
  final DemoStatus status;
  final String assignedTo;
  final DateTime createdAt;
  final String remarks;
  final int rescheduleCount;

  factory LeadDemo.fromJson(Map<String, dynamic> json) => LeadDemo(
    id: json['id'].toString(),
    leadId: json['leadId'].toString(),
    leadName: json['leadName'] as String? ?? '',
    leadLocation: json['leadLocation'] as String? ?? '',
    scheduledAt: DateTime.parse(json['scheduledAt'] as String),
    status: DemoStatus.fromName(json['status'] as String?),
    assignedTo: json['assignedTo'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    remarks: json['remarks'] as String? ?? '',
    rescheduleCount: (json['rescheduleCount'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'leadId': leadId,
    'leadName': leadName,
    'leadLocation': leadLocation,
    'scheduledAt': scheduledAt.toIso8601String(),
    'status': status.name,
    'assignedTo': assignedTo,
    'createdAt': createdAt.toIso8601String(),
    'remarks': remarks,
    'rescheduleCount': rescheduleCount,
  };

  bool get isUpcoming =>
      status == DemoStatus.scheduled && !scheduledAt.isBefore(DateTime.now());

  /// Scheduled but its time has already passed without being updated.
  bool get isMissed =>
      status == DemoStatus.scheduled && scheduledAt.isBefore(DateTime.now());

  LeadDemo copyWith({
    String? leadName,
    String? leadLocation,
    DateTime? scheduledAt,
    DemoStatus? status,
    String? remarks,
    int? rescheduleCount,
  }) => LeadDemo(
    id: id,
    leadId: leadId,
    leadName: leadName ?? this.leadName,
    leadLocation: leadLocation ?? this.leadLocation,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    status: status ?? this.status,
    assignedTo: assignedTo,
    createdAt: createdAt,
    remarks: remarks ?? this.remarks,
    rescheduleCount: rescheduleCount ?? this.rescheduleCount,
  );
}
