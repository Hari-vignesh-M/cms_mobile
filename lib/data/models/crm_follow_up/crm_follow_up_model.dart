/// Upcoming follow-ups (web: Sales > CRM > Upcoming Follow-ups): the pending
/// follow-ups of Leads and Customers in one list, with reminders.
library;

String? _s(dynamic v) {
  final t = v?.toString().trim();
  return (t == null || t.isEmpty || t == 'null') ? null : t;
}

DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

int? _n(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The web's "period" picker. Maps to the server's date window.
enum FollowUpPeriod {
  week('Overdue + next 7 days'),
  today('Due today'),
  tomorrow('Due tomorrow'),
  month('Overdue + next 30 days'),
  overdue('Overdue only'),
  custom('Custom range');

  const FollowUpPeriod(this.label);
  final String label;
}

/// Body of `FollowUpReminder/GetUpcoming`.
class FollowUpQuery {
  const FollowUpQuery({this.period = FollowUpPeriod.week, this.from, this.to});

  final FollowUpPeriod period;
  final DateTime? from;
  final DateTime? to;

  FollowUpQuery copyWith({
    FollowUpPeriod? period,
    DateTime? from,
    DateTime? to,
  }) => FollowUpQuery(
    period: period ?? this.period,
    from: from ?? this.from,
    to: to ?? this.to,
  );

  /// Null for a custom period with no dates yet (the web loads nothing).
  Map<String, dynamic>? toJson({DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    DateTime plus(int d) => today.add(Duration(days: d));
    Map<String, dynamic> body(DateTime a, DateTime b, bool overdue) => {
      'fromDate': _day(a),
      'toDate': _day(b),
      'includeOverdue': overdue,
    };
    switch (period) {
      case FollowUpPeriod.today:
        return body(today, today, false);
      case FollowUpPeriod.tomorrow:
        return body(plus(1), plus(1), false);
      case FollowUpPeriod.month:
        return body(today, plus(30), true);
      case FollowUpPeriod.overdue:
        return body(plus(-1), plus(-1), true);
      case FollowUpPeriod.custom:
        return from == null ? null : body(from!, to ?? from!, false);
      case FollowUpPeriod.week:
        return body(today, plus(7), true);
    }
  }
}

enum FollowUpDue {
  overdue('Overdue'),
  today('Today'),
  upcoming('Upcoming'),
  notReminded('Not reminded');

  const FollowUpDue(this.label);
  final String label;
}

class UpcomingFollowUp {
  const UpcomingFollowUp({
    required this.entityType,
    required this.followUpId,
    required this.entityId,
    required this.name,
    this.code,
    this.companyName,
    this.contactPerson,
    this.phone,
    this.city,
    this.stage,
    this.nextFollowUpDate,
    this.lastCommunicationDate,
    this.communicationTypeName,
    this.followUpStatus,
    this.followUpNotes,
    this.communicationNotes,
    this.salesPersonId,
    this.salesPersonName,
    this.salesPersonPhone,
    this.salesPersonEmail,
    this.daysToGo = 0,
    this.lastReminderDate,
    this.lastReminderStatus,
    this.reminderCount = 0,
  });

  /// `Lead` or `Customer`.
  final String entityType;
  final int followUpId;

  /// The lead's / customer's id.
  final int entityId;
  final String name;
  final String? code;
  final String? companyName;
  final String? contactPerson;
  final String? phone;
  final String? city;
  final String? stage;
  final DateTime? nextFollowUpDate;
  final DateTime? lastCommunicationDate;
  final String? communicationTypeName;
  final String? followUpStatus;
  final String? followUpNotes;
  final String? communicationNotes;
  final int? salesPersonId;
  final String? salesPersonName;
  final String? salesPersonPhone;
  final String? salesPersonEmail;

  /// Negative when overdue.
  final int daysToGo;
  final DateTime? lastReminderDate;
  final String? lastReminderStatus;
  final int reminderCount;

  bool get isLead => entityType.toLowerCase() == 'lead';

  /// Web's row key: `${entityType}-${followUpId}`.
  String get key => '$entityType-$followUpId';

  bool get isOverdue => daysToGo < 0;

  bool inBucket(FollowUpDue d) => switch (d) {
    FollowUpDue.overdue => daysToGo < 0,
    FollowUpDue.today => daysToGo == 0,
    FollowUpDue.upcoming => daysToGo > 0,
    FollowUpDue.notReminded => reminderCount == 0,
  };

  factory UpcomingFollowUp.fromJson(Map<String, dynamic> j) => UpcomingFollowUp(
    entityType: _s(j['entityType']) ?? 'Lead',
    followUpId: _n(j['followUpId']) ?? 0,
    entityId: _n(j['entityId']) ?? 0,
    name: _s(j['name']) ?? 'Unnamed',
    code: _s(j['code']),
    companyName: _s(j['companyName']),
    contactPerson: _s(j['contactPerson']),
    phone: _s(j['phone']),
    city: _s(j['city']),
    stage: _s(j['stage']),
    nextFollowUpDate: _d(j['nextFollowUpDate']),
    lastCommunicationDate: _d(j['lastCommunicationDate']),
    communicationTypeName: _s(j['communicationTypeName']),
    followUpStatus: _s(j['followUpStatus']),
    followUpNotes: _s(j['followUpNotes']),
    communicationNotes: _s(j['communicationNotes']),
    salesPersonId: _n(j['salesPersonId']),
    salesPersonName: (_s(j['salesPersonName']) ?? '').replaceAll(
      RegExp(r'\s+'),
      ' ',
    ),
    salesPersonPhone: _s(j['salesPersonPhone']),
    salesPersonEmail: _s(j['salesPersonEmail']),
    daysToGo: _n(j['daysToGo']) ?? 0,
    lastReminderDate: _d(j['lastReminderDate']),
    lastReminderStatus: _s(j['lastReminderStatus']),
    reminderCount: _n(j['reminderCount']) ?? 0,
  );
}

/// Client-side filters (the web filters the fetched list in the page).
class FollowUpFilter {
  const FollowUpFilter({
    this.search = '',
    this.type,
    this.salesPerson,
    this.status,
    this.due,
  });

  final String search;

  /// `Lead` / `Customer`; null = both.
  final String? type;
  final String? salesPerson;
  final String? status;
  final FollowUpDue? due;

  int get activeCount =>
      [type, salesPerson, status, due].where((e) => e != null).length;

  FollowUpFilter copyWith({
    String? search,
    Object? type = _keep,
    Object? salesPerson = _keep,
    Object? status = _keep,
    Object? due = _keep,
  }) => FollowUpFilter(
    search: search ?? this.search,
    type: identical(type, _keep) ? this.type : type as String?,
    salesPerson: identical(salesPerson, _keep)
        ? this.salesPerson
        : salesPerson as String?,
    status: identical(status, _keep) ? this.status : status as String?,
    due: identical(due, _keep) ? this.due : due as FollowUpDue?,
  );

  static const Object _keep = Object();

  bool matches(UpcomingFollowUp f) {
    if (type != null && f.entityType.toLowerCase() != type!.toLowerCase()) {
      return false;
    }
    if (salesPerson != null && f.salesPersonName != salesPerson) return false;
    if (status != null && f.followUpStatus != status) return false;
    if (due != null && !f.inBucket(due!)) return false;
    final q = search.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      f.name,
      f.code,
      f.companyName,
      f.contactPerson,
      f.phone,
      f.city,
      f.salesPersonName,
    ].whereType<String>().any((v) => v.toLowerCase().contains(q));
  }
}

/// A user a reminder can also be sent to (`GetRecipientUsers`).
class ReminderUser {
  const ReminderUser({
    required this.userId,
    required this.fullName,
    this.roleName,
    this.phone,
    this.email,
  });

  final int userId;
  final String fullName;
  final String? roleName;
  final String? phone;
  final String? email;

  String get label => roleName == null ? fullName : '$fullName · $roleName';

  factory ReminderUser.fromJson(Map<String, dynamic> j) => ReminderUser(
    userId: _n(j['userId']) ?? 0,
    fullName: (_s(j['fullName']) ?? '').replaceAll(RegExp(r'\s+'), ' '),
    roleName: _s(j['roleName']),
    phone: _s(j['phoneNo']),
    email: _s(j['email']),
  );
}

enum ExtraRecipient { none, user, other }

/// Body of `FollowUpReminder/SendReminder` (same shape as the web).
class ReminderRequest {
  const ReminderRequest({
    required this.items,
    this.sendToSalesPerson = true,
    this.extra = ExtraRecipient.none,
    this.extraUserId,
    this.extraName = '',
    this.extraPhone = '',
    this.extraEmail = '',
    this.sendWhatsApp = true,
    this.sendEmail = true,
    this.note = '',
  });

  final List<UpcomingFollowUp> items;
  final bool sendToSalesPerson;
  final ExtraRecipient extra;
  final int? extraUserId;
  final String extraName;
  final String extraPhone;
  final String extraEmail;
  final bool sendWhatsApp;
  final bool sendEmail;
  final String note;

  /// Why this can't be sent, or null (same checks as the web form).
  String? get error {
    if (items.isEmpty) return 'Select at least one follow-up';
    if (!sendWhatsApp && !sendEmail) return 'Choose WhatsApp or email';
    if (!sendToSalesPerson && extra == ExtraRecipient.none) {
      return 'Choose who should get the reminder';
    }
    if (extra == ExtraRecipient.user && extraUserId == null) {
      return 'Pick the extra person';
    }
    if (extra == ExtraRecipient.other &&
        extraPhone.trim().isEmpty &&
        extraEmail.trim().isEmpty) {
      return 'Enter a phone number or email for the extra person';
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'items': [
      for (final i in items)
        {'entityType': i.entityType, 'followUpId': i.followUpId},
    ],
    'sendToSalesPerson': sendToSalesPerson,
    'extraUserId': extra == ExtraRecipient.user ? extraUserId : null,
    'extraName': extra == ExtraRecipient.other ? extraName.trim() : null,
    'extraPhone': extra == ExtraRecipient.other ? extraPhone.trim() : null,
    'extraEmail': extra == ExtraRecipient.other ? extraEmail.trim() : null,
    'sendWhatsApp': sendWhatsApp,
    'sendEmail': sendEmail,
    'note': note.trim(),
  };
}

/// One past reminder for a follow-up.
class ReminderLog {
  const ReminderLog({
    required this.id,
    this.sentDate,
    this.notificationType,
    this.sentByName,
    this.recipient,
    this.deliveryStatus,
    this.errorMessage,
    this.channel,
    this.recipientName,
    this.recipientType,
  });

  final int id;
  final DateTime? sentDate;

  /// `Auto` (daily) or `Manual`.
  final String? notificationType;
  final String? sentByName;
  final String? recipient;
  final String? deliveryStatus;
  final String? errorMessage;
  final String? channel;
  final String? recipientName;

  /// `SalesPerson` or anything else (an extra recipient).
  final String? recipientType;

  bool get failed => deliveryStatus == 'Failed';

  factory ReminderLog.fromJson(Map<String, dynamic> j) => ReminderLog(
    id: _n(j['id']) ?? 0,
    sentDate: _d(j['sentDate']),
    notificationType: _s(j['notificationType']),
    sentByName: _s(j['sentByName']),
    recipient: _s(j['recipient']),
    deliveryStatus: _s(j['deliveryStatus']),
    errorMessage: _s(j['errorMessage']),
    channel: _s(j['channel'] ?? j['notificationChannel']),
    recipientName: _s(j['recipientName']),
    recipientType: _s(j['recipientType']),
  );
}

/// One WhatsApp message the server would send (`PreviewReminder`).
class ReminderPreviewMessage {
  const ReminderPreviewMessage({
    required this.text,
    this.recipientName,
    this.recipientType,
    this.phone,
    this.followUpCount = 0,
  });

  final String text;
  final String? recipientName;
  final String? recipientType;
  final String? phone;
  final int followUpCount;

  String get recipientLabel =>
      '${(recipientName ?? '').isNotEmpty ? recipientName : (phone ?? 'Recipient')}'
      '${recipientType == 'SalesPerson' ? ' (salesperson)' : ' (extra)'}';

  factory ReminderPreviewMessage.fromJson(Map<String, dynamic> j) =>
      ReminderPreviewMessage(
        text: '${j['text'] ?? ''}',
        recipientName: j['recipientName'] as String?,
        recipientType: j['recipientType'] as String?,
        phone: (j['phone'] as String?)?.trim().isEmpty ?? true
            ? null
            : j['phone'] as String?,
        followUpCount: (j['followUpCount'] as num?)?.toInt() ?? 0,
      );
}

class ReminderPreview {
  const ReminderPreview({this.messages = const [], this.warnings = const []});
  final List<ReminderPreviewMessage> messages;
  final List<String> warnings;
}
