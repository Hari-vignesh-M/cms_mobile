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
