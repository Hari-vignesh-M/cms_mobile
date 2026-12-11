import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/data/models/crm_lead/crm_lead_model.dart';
import 'package:cms/data/repositories/crm_customer/crm_customer_repo.dart';
import 'package:cms/services/api/api_client.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Customers over the CMS web API (`/api/Customer/...`).
class CrmCustomerApiRepository implements CrmCustomerRepository {
  CrmCustomerApiRepository(this._api);

  final ApiClient _api;

  static const _dd = 'DropDownforLeadCommunicationCompany';

  Future<List<dynamic>> _list(String path) async {
    final d = (await _api.get(path))['data'];
    return d is List ? d : const [];
  }

  @override
  Future<CustomerLookups> fetchLookups() async {
    final r = await Future.wait([
      _list('$_dd/lifecycle-stages'),
      _api.post(
        'Product/GetByPagination',
        body: {
          'pagination': {'page': 1, 'limit': 200},
        },
      ),
      _list('RoleSpecialAccess/users?accessKey=SalesPerson'),
      _list('$_dd/company-types'),
      _list('$_dd/communication-types'),
      _list('$_dd/customer-SubStage'),
    ]);
    final products = ((r[1] as Map)['data'] as Map?)?['customer'] as List?;
    return CustomerLookups(
      stages: [
        for (final s in r[0] as List)
          if (s is Map &&
              s['isActive'] != false &&
              '${s['appliesTo']}'.toLowerCase().contains('customer'))
            Lookup(
              (s['lifeCycleStageId'] as num).toInt(),
              '${s['lifeCycleStageName']}',
            ),
      ],
      products: [
        for (final p in products ?? const [])
          if (p is Map && p['isDeleted'] != true && p['status'] != false)
            Lookup((p['productId'] as num).toInt(), '${p['productName']}'),
      ],
      salesPeople: [
        for (final u in r[2] as List)
          if (u is Map<String, dynamic>) SalesPerson.fromJson(u),
      ],
      companyTypes: Lookup.list(r[3], 'companyTypeId', 'companyTypeName'),
      communicationTypes: Lookup.list(
        r[4],
        'communicationTypeId',
        'communicationTypeName',
      ),
      subStages: Lookup.list(
        r[5],
        'customerSubStageId',
        'customerSubStageName',
      ),
    );
  }

  @override
  Future<CustomerPage> fetchPage(
    CustomerFilter filter, {
    required int page,
    int limit = 20,
  }) async {
    final json = await _api.post(
      'Customer/GetAllCustomers',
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
    return CustomerPage(
      customers: [
        for (final c in (d['customer'] as List?) ?? const [])
          if (c is Map<String, dynamic>) Customer.fromJson(c),
      ],
      total: (p['total'] as num?)?.toInt() ?? 0,
      page: (p['page'] as num?)?.toInt() ?? page,
      totalPages: (p['totalPages'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<String> save(CustomerDraft draft) async {
    final json = await _api.postForm(
      draft.isEdit ? 'Customer/UpdateCustomer' : 'Customer/createCustomer',
      draft.toFields(),
      files: draft.toFiles(),
    );
    return json['message'] as String? ??
        (draft.isEdit ? 'Customer updated' : 'Customer created');
  }

  @override
  Future<List<CustomerComment>> fetchComments(int customerId) async {
    final json = await _api.get(
      'CustomerDiscussion/GetByCustomerId/$customerId',
    );
    // Answers `{success, data: [...]}`.
    final d = json['data'];
    return [
      for (final e in d is List ? d : const [])
        if (e is Map<String, dynamic>) CustomerComment.fromJson(e),
    ];
  }

  @override
  Future<void> addComment(int customerId, String text) async {
    await _api.post(
      'CustomerDiscussion/Add',
      body: {'customerId': customerId, 'ticketId': null, 'comment': text},
    );
  }

  @override
  Future<void> deleteComment(int commentId) async {
    await _api.post('CustomerDiscussion/Delete/$commentId');
  }

  @override
  Future<String> delete(int customerId, {bool force = false}) async {
    final json = await _api.post(
      force
          ? 'Customer/ForceDeleteUser/$customerId'
          : 'Customer/DeleteUser/$customerId',
    );
    final message = json['message'] as String?;
    // Some endpoints answer 200 with a failure flag instead of an error code.
    if (json['success'] == false ||
        json['isSuccess'] == false ||
        json['status'] == false) {
      throw ServerException(message ?? 'Could not delete the customer.');
    }
    return message ??
        (force
            ? 'Customer and all linked records deleted successfully.'
            : 'Customer deleted successfully.');
  }

  @override
  Future<List<CustomerHistoryEntry>> fetchHistory(int customerId) async {
    final d = (await _api.get('Customer/History/$customerId'))['data'];
    final list = d is List ? d : (d is Map ? d['data'] : null);
    return [
      for (final e in (list is List ? list : const []))
        if (e is Map<String, dynamic>) CustomerHistoryEntry.fromJson(e),
    ];
  }

  @override
  Future<Customer?> lookupByContact(String contact) async {
    final json = await _api.get(
      'Customer/LookupByContact',
      query: {'contact': contact},
    );
    final d = json['data'];
    return d is Map<String, dynamic> ? Customer.fromJson(d) : null;
  }

  @override
  Future<List<String>> fetchCities(String search) async {
    final json = await _api.get(
      'Customer/GetCities',
      query: {if (search.isNotEmpty) 'search': search, 'limit': '20'},
    );
    final d = json['data'];
    return [for (final c in (d is List ? d : const [])) '$c'];
  }
}
