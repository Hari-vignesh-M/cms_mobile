import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/data/repositories/crm_lead/crm_lead_repo.dart';
import 'package:cms/services/api/api_client.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Leads over the CMS web API (`/api/Lead/...` plus the shared dropdowns).
class CrmLeadApiRepository implements CrmLeadRepository {
  CrmLeadApiRepository(this._api);

  final ApiClient _api;

  static const _dd = 'DropDownforLeadCommunicationCompany';

  /// Dropdown endpoints answer with a bare JSON array, which ApiClient hands
  /// back as `{'data': [...]}`.
  Future<List<dynamic>> _list(String path) async {
    final d = (await _api.get(path))['data'];
    return d is List ? d : const [];
  }

  @override
  Future<LeadLookups> fetchLookups() async {
    final r = await Future.wait([
      _list('$_dd/lead-sources'),
      _list('$_dd/company-types'),
      _list('$_dd/communication-types'),
      _list('$_dd/lead-SubStage'),
      _api.post(
        'LeadType/GetByPagination',
        body: {
          'pagination': {'page': 1, 'limit': 100},
        },
      ),
      _api.post(
        'Product/GetByPagination',
        body: {
          'pagination': {'page': 1, 'limit': 200},
        },
      ),
      _list('RoleSpecialAccess/users?accessKey=SalesPerson'),
    ]);
    final stages = ((r[4] as Map)['data'] as Map?)?['leadtype'] as List?;
    final products = ((r[5] as Map)['data'] as Map?)?['customer'] as List?;
    return LeadLookups(
      sources: Lookup.list(r[0], 'leadSourceId', 'leadSourceName'),
      companyTypes: Lookup.list(r[1], 'companyTypeId', 'companyTypeName'),
      communicationTypes: Lookup.list(
        r[2],
        'communicationTypeId',
        'communicationTypeName',
      ),
      subStages: Lookup.list(r[3], 'leadSubStageId', 'leadSubStageName'),
      stages: [
        for (final s in stages ?? const [])
          if (s is Map && s['isDeleted'] != true && s['status'] != false)
            Lookup((s['leadTypeId'] as num).toInt(), '${s['leadType']}'),
      ],
      products: [
        for (final p in products ?? const [])
          if (p is Map && p['isDeleted'] != true && p['status'] != false)
            Lookup((p['productId'] as num).toInt(), '${p['productName']}'),
      ],
      salesPeople: [
        for (final u in r[6] as List)
          if (u is Map<String, dynamic>) SalesPerson.fromJson(u),
      ],
    );
  }

  @override
  Future<LeadPage> fetchPage(
    LeadFilter filter, {
    required int page,
    int limit = 20,
  }) async {
    final json = await _api.post(
      'Lead/GetLeadPagination',
      body: {
        'pagination': {'page': page, 'limit': limit},
        'filter': filter.toJson(),
      },
    );
    final d = json['data'];
    if (d is! Map<String, dynamic>) {
      throw const ServerException('Unexpected response from the server.');
    }
    final p = (d['pagination'] as Map<String, dynamic>?) ?? const {};
    return LeadPage(
      leads: [
        // Contract names the array `Lead`; older builds answered `lead`.
        for (final l in ((d['Lead'] ?? d['lead']) as List?) ?? const [])
          if (l is Map<String, dynamic>) CrmLead.fromJson(l),
      ],
      total: (p['total'] as num?)?.toInt() ?? 0,
      page: (p['page'] as num?)?.toInt() ?? page,
      totalPages: (p['totalPages'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<String> save(LeadDraft draft) async {
    final json = await _api.post(
      draft.isEdit ? 'Lead/UpdateLead' : 'Lead/createLead',
      body: draft.toPayload(),
    );
    return json['message'] as String? ??
        (draft.isEdit ? 'Lead updated' : 'Lead created');
  }

  @override
  Future<void> delete(int leadId) async {
    await _api.post('Lead/DeleteLead/$leadId');
  }
}
