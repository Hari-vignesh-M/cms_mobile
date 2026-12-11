import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/data/repositories/lead_inbox/lead_inbox_repo.dart';
import 'package:cms/services/api/api_client.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Lead Inbox over the CMS web API (`/api/LeadInbox/...`).
class LeadInboxApiRepository implements LeadInboxRepository {
  LeadInboxApiRepository(this._api);

  final ApiClient _api;

  Map<String, dynamic> _data(Map<String, dynamic> json) {
    final d = json['data'];
    if (d is Map<String, dynamic>) return d;
    throw const ServerException('Unexpected response from the server.');
  }

  @override
  Future<InboxOptions> fetchOptions() async => InboxOptions.fromJson(
    _data(await _api.get('LeadInbox/GetLeadInboxFilterOptions')),
  );

  @override
  Future<InboxConfig> fetchConfig() async {
    final d = _data(await _api.get('LeadInbox/GetLeadInboxConfigStatus'));
    return InboxConfig(
      metaCanSync: d['metaCanSync'] == true,
      lastReceivedDate: DateTime.tryParse('${d['lastReceivedDate'] ?? ''}'),
      pendingCount: (d['pendingCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<bool> fetchCanWrite() async {
    final json = await _api.get('UserType/GetMyAccess');
    final apps = json['access'];
    if (apps is! List) return false;
    for (final app in apps) {
      if (app is! Map) continue;
      for (final menu in (app['menuSubmenu'] as List?) ?? const []) {
        if (menu is Map && menu['menuName'] == 'Lead Inbox') {
          return menu['write'] == true;
        }
      }
    }
    // The web treats a user with no role list as allowed; an explicit list
    // without Lead Inbox means no access.
    return apps.isEmpty;
  }

  @override
  Future<InboxPipeline> fetchPipeline(
    InboxFilter filter, {
    int perStageLimit = 50,
  }) async {
    final d = _data(
      await _api.post(
        'LeadInbox/GetLeadInboxPipeline',
        body: {'filter': filter.toJson(), 'perStageLimit': perStageLimit},
      ),
    );
    return InboxPipeline(
      stages: [
        for (final s in (d['stages'] as List?) ?? const [])
          if (s is Map<String, dynamic>)
            InboxStage(
              status: InboxStatus.parse(s['status'] as String?),
              count: (s['count'] as num?)?.toInt() ?? 0,
              leads: _leads(s['leads']),
            ),
      ],
      summary: InboxSummary.fromJson(d['summary'] as Map<String, dynamic>?),
    );
  }

  List<InboxLead> _leads(dynamic raw) => [
    for (final l in (raw as List?) ?? const [])
      if (l is Map<String, dynamic>) InboxLead.fromJson(l),
  ];

  @override
  Future<InboxPage> fetchPage(
    InboxFilter filter, {
    required int page,
    int limit = 20,
  }) async {
    final d = _data(
      await _api.post(
        'LeadInbox/GetLeadInboxPagination',
        body: {
          'filter': {...filter.toJson(), 'status': filter.status?.api},
          'pagination': {'page': page, 'limit': limit},
          'sortColumn': 'receivedDate',
          'sortDirection': 'desc',
        },
      ),
    );
    final p = (d['pagination'] as Map<String, dynamic>?) ?? const {};
    return InboxPage(
      leads: _leads(d['leads']),
      total: (p['total'] as num?)?.toInt() ?? 0,
      page: (p['page'] as num?)?.toInt() ?? page,
      totalPages: (p['totalPages'] as num?)?.toInt() ?? 0,
      summary: InboxSummary.fromJson(d['summary'] as Map<String, dynamic>?),
    );
  }

  @override
  Future<InboxLead> fetchLead(int id) async => InboxLead.fromJson(
    _data(await _api.get('LeadInbox/GetLeadInboxById/$id')),
  );

  @override
  Future<void> assign(List<int> ids, int? userId) async {
    await _api.post(
      'LeadInbox/AssignLeadInbox',
      body: {'leadInboxIds': ids, 'assignedToUserId': userId},
    );
  }

  @override
  Future<void> setStatus(int id, InboxStatus status, {String? note}) async {
    await _api.post(
      'LeadInbox/UpdateLeadInboxStatus',
      body: {
        'leadInboxId': id,
        'status': status.api,
        if (note != null) 'note': note,
      },
    );
  }

  @override
  Future<ConvertOutcome> convert(
    int id, {
    String? phone,
    int? linkExistingLeadId,
  }) async {
    final json = await _api.post(
      'LeadInbox/ConvertLeadInbox',
      body: {
        'leadInboxId': id,
        'leadPhoneNo': (phone == null || phone.length < 6)
            ? null
            : int.tryParse(phone),
        'linkExistingLeadId': linkExistingLeadId,
      },
    );
    final d = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    if (d['leadId'] != null) {
      return ConvertCreated(d['leadCode'] as String?);
    }
    if (d['existingLeadId'] != null) {
      return ConvertDuplicate(
        leadId: (d['existingLeadId'] as num).toInt(),
        leadCode: d['existingLeadCode'] as String?,
        leadName: d['existingLeadName'] as String?,
      );
    }
    if (d['needsPhone'] == true) return const ConvertNeedsPhone();
    throw ValidationException(
      json['message'] as String? ?? 'Could not convert the lead.',
    );
  }

  @override
  Future<String> syncMeta({int days = 30}) async {
    final json = await _api.post(
      'LeadInbox/SyncMetaLeads',
      body: {'days': days},
    );
    return json['message'] as String? ?? 'Meta leads synced';
  }
}
