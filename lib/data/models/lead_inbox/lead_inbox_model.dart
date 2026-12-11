/// Lead Inbox: enquiries from Meta ads (and other sources) waiting to be
/// picked up, called, and converted into CMS leads.
///
/// Field names follow the web API (`/api/LeadInbox/...`). Parsing is lenient:
/// the web ignores missing fields, so we do too.
library;

enum InboxStatus {
  newLead('New', 'New'),
  assigned('Assigned', 'Assigned'),
  contacted('Contacted', 'Contacted'),
  converted('Converted', 'Converted'),
  notInterested('NotInterested', 'Not Interested');

  const InboxStatus(this.api, this.label);

  /// Value sent to / received from the API.
  final String api;
  final String label;

  static InboxStatus parse(String? v) => InboxStatus.values.firstWhere(
    (s) => s.api.toLowerCase() == (v ?? '').toLowerCase(),
    orElse: () => InboxStatus.newLead,
  );
}

String? _s(dynamic v) {
  final t = v?.toString().trim();
  return (t == null || t.isEmpty || t == 'null') ? null : t;
}

DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

/// One enquiry (a row on the list, a card on the board, or the full detail).
class InboxLead {
  const InboxLead({
    required this.id,
    required this.status,
    this.fullName,
    this.companyName,
    this.phone,
    this.email,
    this.city,
    this.source,
    this.platform,
    this.adType,
    this.campaignName,
    this.formName,
    this.adsetName,
    this.adName,
    this.fetchStatus,
    this.fetchError,
    this.assignedTo,
    this.assignedToName,
    this.assignedByName,
    this.receivedDate,
    this.receivedVia,
    this.sourceCreatedTime,
    this.leadCode,
    this.leadName,
    this.leadSourceName,
    this.message,
    this.notInterestedReason,
    this.fields = const [],
    this.consents = const [],
    this.activities = const [],
  });

  final int id;
  final InboxStatus status;
  final String? fullName;
  final String? companyName;
  final String? phone;
  final String? email;
  final String? city;
  final String? source;

  /// `fb` / `ig` for Meta leads.
  final String? platform;

  /// `Paid` / `Organic`.
  final String? adType;
  final String? campaignName;
  final String? formName;
  final String? adsetName;
  final String? adName;

  /// `Pending` (waiting for Meta's form answers), `Fetched` or `Failed`.
  final String? fetchStatus;
  final String? fetchError;
  final int? assignedTo;
  final String? assignedToName;
  final String? assignedByName;
  final DateTime? receivedDate;
  final String? receivedVia;
  final DateTime? sourceCreatedTime;

  /// Set once converted to a CMS lead.
  final String? leadCode;
  final String? leadName;
  final String? leadSourceName;
  final String? message;
  final String? notInterestedReason;

  // Detail only.
  final List<InboxField> fields;
  final List<InboxConsent> consents;
  final List<InboxActivity> activities;

  /// Name shown on cards: same fallbacks as the web.
  String get displayName {
    if (fullName != null) return fullName!;
    if (companyName != null) return companyName!;
    return fetchStatus == 'Fetched' ? 'Lead $id' : 'New $sourceLabel lead';
  }

  /// "Instagram" / "Facebook" / "Meta" / the plain source name.
  String get sourceLabel {
    if (source != 'Meta') return source ?? '';
    return switch (platform) {
      'ig' => 'Instagram',
      'fb' => 'Facebook',
      _ => 'Meta',
    };
  }

  bool get isAssigned => assignedTo != null;
  bool get isPending => fetchStatus == 'Pending';
  bool get hasFailed => fetchStatus == 'Failed';

  /// Campaign and form joined like the web's subtitle.
  String get campaignLine =>
      [campaignName, formName].whereType<String>().join(' · ');

  factory InboxLead.fromJson(Map<String, dynamic> j) => InboxLead(
    id: _i(j['leadInboxId']),
    status: InboxStatus.parse(_s(j['status'])),
    fullName: _s(j['fullName']),
    companyName: _s(j['companyName']),
    phone: _s(j['phoneRaw']) ?? _s(j['phoneNo']),
    email: _s(j['email']),
    city: _s(j['city']),
    source: _s(j['source']),
    platform: _s(j['platform']),
    adType: _s(j['adType']),
    campaignName: _s(j['campaignName']),
    formName: _s(j['formName']),
    adsetName: _s(j['adsetName']),
    adName: _s(j['adName']),
    fetchStatus: _s(j['fetchStatus']),
    fetchError: _s(j['fetchError']),
    assignedTo: j['assignedTo'] == null ? null : _i(j['assignedTo']),
    assignedToName: _s(j['assignedToName']),
    assignedByName: _s(j['assignedByName']),
    receivedDate: _d(j['receivedDate']),
    receivedVia: _s(j['receivedVia']),
    sourceCreatedTime: _d(j['sourceCreatedTime']),
    leadCode: _s(j['leadCode']),
    leadName: _s(j['leadName']),
    leadSourceName: _s(j['leadSourceName']),
    message: _s(j['message']),
    notInterestedReason: _s(j['notInterestedReason']),
    fields: [
      for (final f in (j['fields'] as List?) ?? const [])
        if (f is Map<String, dynamic>) InboxField.fromJson(f),
    ],
    consents: [
      for (final c in (j['consents'] as List?) ?? const [])
        if (c is Map<String, dynamic>) InboxConsent.fromJson(c),
    ],
    activities: [
      for (final a in (j['activities'] as List?) ?? const [])
        if (a is Map<String, dynamic>) InboxActivity.fromJson(a),
    ],
  );
}

/// A question and answer from the Meta lead form.
class InboxField {
  const InboxField(this.label, this.value);
  final String label;
  final String value;

  factory InboxField.fromJson(Map<String, dynamic> j) =>
      InboxField(_s(j['label']) ?? _s(j['name']) ?? '', _s(j['value']) ?? '');
}

class InboxConsent {
  const InboxConsent(this.label, this.checked);
  final String label;
  final bool checked;

  factory InboxConsent.fromJson(Map<String, dynamic> j) =>
      InboxConsent(_s(j['label']) ?? _s(j['key']) ?? '', j['checked'] == true);
}

/// One line of the lead's history (Received, Assigned, Status changed, …).
class InboxActivity {
  const InboxActivity({
    required this.action,
    this.fromValue,
    this.toValue,
    this.note,
    this.createdByName,
    this.createdDate,
  });

  final String action;
  final String? fromValue;
  final String? toValue;
  final String? note;
  final String? createdByName;
  final DateTime? createdDate;

  static const _titles = {
    'Received': 'Received',
    'Assigned': 'Assigned',
    'Unassigned': 'Unassigned',
    'StatusChanged': 'Status changed',
    'Converted': 'Converted to CMS lead',
    'Linked': 'Linked to CMS lead',
  };

  String get title => _titles[action] ?? action;

  /// "New → Assigned · note · by Name".
  String get detail => [
    if (fromValue != null && toValue != null)
      '$fromValue → $toValue'
    else
      toValue ?? fromValue,
    note,
    if (createdByName != null) 'by $createdByName',
  ].whereType<String>().join(' · ');

  factory InboxActivity.fromJson(Map<String, dynamic> j) => InboxActivity(
    action: _s(j['action']) ?? '',
    fromValue: _s(j['fromValue']),
    toValue: _s(j['toValue']),
    note: _s(j['note']),
    createdByName: _s(j['createdByName']),
    createdDate: _d(j['createdDate']),
  );
}

class InboxSummary {
  const InboxSummary({
    this.total = 0,
    this.newCount = 0,
    this.assigned = 0,
    this.contacted = 0,
    this.converted = 0,
    this.notInterested = 0,
    this.conversionRate,
  });

  final int total;
  final int newCount;
  final int assigned;
  final int contacted;
  final int converted;
  final int notInterested;

  /// Percent, or null when there is nothing to compare yet.
  final double? conversionRate;

  int countFor(InboxStatus s) => switch (s) {
    InboxStatus.newLead => newCount,
    InboxStatus.assigned => assigned,
    InboxStatus.contacted => contacted,
    InboxStatus.converted => converted,
    InboxStatus.notInterested => notInterested,
  };

  factory InboxSummary.fromJson(Map<String, dynamic>? j) => j == null
      ? const InboxSummary()
      : InboxSummary(
          total: _i(j['total']),
          newCount: _i(j['new']),
          assigned: _i(j['assigned']),
          contacted: _i(j['contacted']),
          converted: _i(j['converted']),
          notInterested: _i(j['notInterested']),
          conversionRate: (j['conversionRate'] as num?)?.toDouble(),
        );
}

/// One column of the board.
class InboxStage {
  const InboxStage({
    required this.status,
    required this.count,
    required this.leads,
  });

  final InboxStatus status;
  final int count;
  final List<InboxLead> leads;
}

class InboxPipeline {
  const InboxPipeline({required this.stages, required this.summary});

  final List<InboxStage> stages;
  final InboxSummary summary;

  InboxStage stage(InboxStatus s) => stages.firstWhere(
    (x) => x.status == s,
    orElse: () => InboxStage(status: s, count: 0, leads: const []),
  );
}

class InboxPage {
  const InboxPage({
    required this.leads,
    required this.total,
    required this.page,
    required this.totalPages,
    required this.summary,
  });

  final List<InboxLead> leads;
  final int total;
  final int page;
  final int totalPages;
  final InboxSummary summary;

  bool get hasMore => page < totalPages;
}

/// Filters shared by the board and the list. Serialises exactly like the
/// web's `filter` object (dates as `yyyy-MM-dd`).
class InboxFilter {
  const InboxFilter({
    this.search = '',
    this.source,
    this.assignedTo,
    this.adType,
    this.campaignId,
    this.formId,
    this.from,
    this.to,
    this.status,
  });

  final String search;
  final String? source;

  /// `me`, `unassigned` or a user id.
  final String? assignedTo;
  final String? adType;
  final String? campaignId;
  final String? formId;
  final DateTime? from;
  final DateTime? to;

  /// List only; the board shows every stage.
  final InboxStatus? status;

  static const InboxFilter none = InboxFilter();

  /// Filters other than search and status (what the filter sheet edits).
  int get activeCount => [
    source,
    assignedTo,
    adType,
    campaignId,
    formId,
    from,
  ].where((e) => e != null).length;

  InboxFilter copyWith({
    String? search,
    Object? source = _keep,
    Object? assignedTo = _keep,
    Object? adType = _keep,
    Object? campaignId = _keep,
    Object? formId = _keep,
    Object? from = _keep,
    Object? to = _keep,
    Object? status = _keep,
  }) => InboxFilter(
    search: search ?? this.search,
    source: identical(source, _keep) ? this.source : source as String?,
    assignedTo: identical(assignedTo, _keep)
        ? this.assignedTo
        : assignedTo as String?,
    adType: identical(adType, _keep) ? this.adType : adType as String?,
    campaignId: identical(campaignId, _keep)
        ? this.campaignId
        : campaignId as String?,
    formId: identical(formId, _keep) ? this.formId : formId as String?,
    from: identical(from, _keep) ? this.from : from as DateTime?,
    to: identical(to, _keep) ? this.to : to as DateTime?,
    status: identical(status, _keep) ? this.status : status as InboxStatus?,
  );

  static const Object _keep = Object();

  static String? _day(DateTime? d) => d == null
      ? null
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  /// The `filter` object (without `status`, which the list adds itself).
  Map<String, dynamic> toJson() => {
    'search': search.trim().isEmpty ? null : search.trim(),
    'source': source,
    'assignedTo': assignedTo,
    'adType': adType,
    'campaignId': campaignId,
    'formId': formId,
    'fromDate': _day(from),
    'toDate': _day(to ?? from),
  };
}

/// A pick-list entry (source, campaign, form).
class InboxOption {
  const InboxOption(this.value, this.label);
  final String value;
  final String label;

  /// The API gave plain strings or `{id|value, name|label}` objects; the
  /// shape was not visible (staging has no data), so accept both.
  static List<InboxOption> parseList(dynamic raw) {
    final out = <InboxOption>[];
    for (final e in (raw as List?) ?? const []) {
      if (e is String) {
        out.add(InboxOption(e, e));
      } else if (e is Map) {
        final value = _s(
          e['id'] ?? e['value'] ?? e['campaignId'] ?? e['formId'],
        );
        final label = _s(
          e['name'] ?? e['label'] ?? e['campaignName'] ?? e['formName'],
        );
        if (value != null || label != null) {
          out.add(InboxOption(value ?? label!, label ?? value!));
        }
      }
    }
    return out;
  }
}

class InboxUser {
  const InboxUser(this.id, this.name, this.role);
  final int id;
  final String name;
  final String role;

  factory InboxUser.fromJson(Map<String, dynamic> j) => InboxUser(
    _i(j['userId']),
    (_s(j['fullName']) ?? '').replaceAll(RegExp(r'\s+'), ' '),
    _s(j['roleName']) ?? '',
  );
}

/// Pick-lists and who-can-do-what for the signed-in user.
class InboxOptions {
  const InboxOptions({
    this.sources = const [],
    this.forms = const [],
    this.campaigns = const [],
    this.users = const [],
    this.currentUserId = 0,
    this.canAllocate = false,
  });

  final List<InboxOption> sources;
  final List<InboxOption> forms;
  final List<InboxOption> campaigns;
  final List<InboxUser> users;
  final int currentUserId;
  final bool canAllocate;

  /// Only people in [users] can pick leads up.
  bool get isSalesPerson => users.any((u) => u.id == currentUserId);

  factory InboxOptions.fromJson(Map<String, dynamic> j) => InboxOptions(
    sources: InboxOption.parseList(j['sources']),
    forms: InboxOption.parseList(j['forms']),
    campaigns: InboxOption.parseList(j['campaigns']),
    users: [
      for (final u in (j['assignableUsers'] as List?) ?? const [])
        if (u is Map<String, dynamic>) InboxUser.fromJson(u),
    ],
    currentUserId: _i(j['currentUserId']),
    canAllocate: j['canAllocate'] == true,
  );
}

/// Result of "Convert to CMS lead". The API answers 200 in three ways.
sealed class ConvertOutcome {
  const ConvertOutcome();
}

/// A CMS lead was created.
class ConvertCreated extends ConvertOutcome {
  const ConvertCreated(this.leadCode);
  final String? leadCode;
}

/// A CMS lead with this phone number already exists: offer to link to it.
class ConvertDuplicate extends ConvertOutcome {
  const ConvertDuplicate({required this.leadId, this.leadCode, this.leadName});
  final int leadId;
  final String? leadCode;
  final String? leadName;
}

/// The enquiry has no phone number: ask for one and retry.
class ConvertNeedsPhone extends ConvertOutcome {
  const ConvertNeedsPhone();
}

/// What the signed-in user may do to an enquiry (same rules as the web).
class InboxPermissions {
  const InboxPermissions(this.lead, this.options, {required this.canWrite});

  final InboxLead lead;
  final InboxOptions options;
  final bool canWrite;

  bool get _open => lead.status != InboxStatus.converted;
  bool get _mine =>
      lead.assignedTo != null && lead.assignedTo == options.currentUserId;
  bool get _manage => canWrite && _open && (options.canAllocate || _mine);

  bool get canPickUp =>
      canWrite && _open && !lead.isAssigned && options.isSalesPerson;
  bool get canAssign => canWrite && _open && options.canAllocate;
  bool get canRelease =>
      canWrite && _open && lead.isAssigned && (_mine || options.canAllocate);
  bool get canMarkContacted =>
      _manage && lead.isAssigned && lead.status != InboxStatus.contacted;
  bool get canMarkNotInterested =>
      _manage && lead.status != InboxStatus.notInterested;
  bool get canReopen => _manage && lead.status == InboxStatus.notInterested;
  bool get canConvert => _manage;
}
