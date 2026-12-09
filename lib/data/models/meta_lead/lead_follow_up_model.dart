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
