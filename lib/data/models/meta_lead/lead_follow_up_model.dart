/// One follow-up entry: the remark that was logged, and (optionally) when the
/// next follow-up is due.
class LeadFollowUp {
  const LeadFollowUp({
    required this.id,
    required this.leadId,
    required this.leadName,
    required this.remarks,
    required this.createdAt,
    required this.createdBy,
    required this.assignedTo,
    this.nextFollowUpDate,
    this.isCompleted = false,
    this.completedAt,
    this.completionRemarks,
  });

  final String id;
  final String leadId;
  final String leadName;
  final String remarks;
  final DateTime createdAt;
  final String createdBy;
  final String assignedTo;

  /// Date (no time) the next follow-up is due; null when nothing is scheduled.
  final DateTime? nextFollowUpDate;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completionRemarks;

  factory LeadFollowUp.fromJson(Map<String, dynamic> json) {
    DateTime? date(String key) =>
        json[key] == null ? null : DateTime.parse(json[key] as String);
    return LeadFollowUp(
      id: json['id'].toString(),
      leadId: json['leadId'].toString(),
      leadName: json['leadName'] as String? ?? '',
      remarks: json['remarks'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdBy: json['createdBy'] as String? ?? '',
      assignedTo: json['assignedTo'] as String? ?? '',
      nextFollowUpDate: date('nextFollowUpDate'),
      isCompleted: json['isCompleted'] as bool? ?? false,
      completedAt: date('completedAt'),
      completionRemarks: json['completionRemarks'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'leadId': leadId,
    'leadName': leadName,
    'remarks': remarks,
    'createdAt': createdAt.toIso8601String(),
    'createdBy': createdBy,
    'assignedTo': assignedTo,
    'nextFollowUpDate': nextFollowUpDate?.toIso8601String(),
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
    'completionRemarks': completionRemarks,
  };

  /// A follow-up the team still has to act on.
  bool get isPending => !isCompleted && nextFollowUpDate != null;

  bool isOverdue([DateTime? now]) {
    if (!isPending) return false;
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    return nextFollowUpDate!.isBefore(today);
  }

  LeadFollowUp copyWith({
    String? leadName,
    bool? isCompleted,
    DateTime? completedAt,
    String? completionRemarks,
  }) => LeadFollowUp(
    id: id,
    leadId: leadId,
    leadName: leadName ?? this.leadName,
    remarks: remarks,
    createdAt: createdAt,
    createdBy: createdBy,
    assignedTo: assignedTo,
    nextFollowUpDate: nextFollowUpDate,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt ?? this.completedAt,
    completionRemarks: completionRemarks ?? this.completionRemarks,
  );
}
