import 'package:flutter/foundation.dart';
import 'package:cms/data/models/crm_customer/crm_customer_model.dart';
import 'package:cms/utils/export/csv_export.dart';
import 'package:cms/data/repositories/crm_customer/crm_customer_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// CMS Customer list, lookups, save, and the discussion thread.
class CrmCustomerViewModel extends BaseViewModel {
  CrmCustomerViewModel({CrmCustomerRepository? repo})
    : _repo = repo ?? locator<CrmCustomerRepository>();

  final CrmCustomerRepository _repo;

  @visibleForTesting
  CrmCustomerRepository get repo => _repo;

  CustomerFilter filter = const CustomerFilter();
  CustomerLookups lookups = const CustomerLookups();
  bool _lookupsLoaded = false;

  final List<Customer> customers = [];
  int total = 0;
  int _page = 0;
  bool hasMore = false;
  bool loading = false;
  bool loadingMore = false;
  bool saving = false;
  String? error;
  int _token = 0;

  List<CustomerComment> comments = const [];
  bool commentsLoading = false;
  String? commentsError;

  Customer? byId(int id) {
    for (final c in customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// The customer with [id], paging through the list until it turns up (it may
  /// be past page 1 when opened from the dashboard, a follow-up or a link).
  Future<Customer?> find(int id) async {
    if (byId(id) == null && customers.isEmpty) await load();
    while (byId(id) == null && hasMore && error == null) {
      await loadMore();
    }
    return byId(id);
  }

  Future<void> ensureLookups() async {
    if (_lookupsLoaded) return;
    _lookupsLoaded = true;
    try {
      lookups = await _repo.fetchLookups();
      notify();
    } catch (_) {
      _lookupsLoaded = false;
    }
  }

  Future<void> load() async {
    final token = ++_token;
    loading = true;
    error = null;
    notify();
    try {
      final p = await _repo.fetchPage(filter, page: 1, limit: 20);
      if (token != _token) return;
      customers
        ..clear()
        ..addAll(p.customers);
      _page = p.page;
      hasMore = p.hasMore;
      total = p.total;
    } catch (e) {
      if (token != _token) return;
      error = messageOf(e);
    }
    loading = false;
    notify();
  }

  Future<void> loadMore() async {
    if (!hasMore || loadingMore || loading) return;
    final token = _token;
    loadingMore = true;
    notify();
    try {
      final p = await _repo.fetchPage(filter, page: _page + 1, limit: 20);
      if (token != _token) return;
      customers.addAll(p.customers);
      _page = p.page;
      hasMore = p.hasMore;
    } catch (e) {
      if (token == _token) error = messageOf(e);
    }
    loadingMore = false;
    notify();
  }

  Future<void> applyFilter(CustomerFilter next) {
    filter = next;
    return load();
  }

  Future<void> setSearch(String text) => text == filter.search
      ? Future.value()
      : applyFilter(filter.copyWith(search: text));

  Future<void> clearFilters() =>
      applyFilter(CustomerFilter(search: filter.search));

  /// Validates (same rules as the web) then saves and reloads the list.
  Future<ActionResult> save(CustomerDraft draft) async {
    final problem = draft.firstError;
    if (problem != null) return ActionResult.fail(problem);
    saving = true;
    notify();
    try {
      final msg = await _repo.save(draft);
      await load();
      saving = false;
      notify();
      return ActionResult.ok(msg);
    } catch (e) {
      saving = false;
      notify();
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<void> loadComments(int customerId) async {
    commentsLoading = true;
    commentsError = null;
    notify();
    try {
      comments = await _repo.fetchComments(customerId);
    } catch (e) {
      commentsError = messageOf(e);
    }
    commentsLoading = false;
    notify();
  }

  Future<ActionResult> addComment(int customerId, String text) async {
    if (text.trim().isEmpty)
      return const ActionResult.fail('Write a comment first');
    try {
      await _repo.addComment(customerId, text.trim());
      await loadComments(customerId);
      return const ActionResult.ok('Comment added');
    } catch (e) {
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<ActionResult> deleteComment(int customerId, CustomerComment c) async {
    try {
      await _repo.deleteComment(c.id);
      await loadComments(customerId);
      return const ActionResult.ok('Comment deleted');
    } catch (e) {
      return ActionResult.fail(messageOf(e));
    }
  }

  /// Deletes a customer like the web. When the server refuses because of
  /// linked records, [linked] lists them so the UI can offer a force delete.
  Future<CustomerDeleteResult> delete(Customer c, {bool force = false}) async {
    try {
      final msg = await _repo.delete(c.id, force: force);
      customers.removeWhere((e) => e.id == c.id);
      if (total > 0) total--;
      notify();
      return CustomerDeleteResult(ok: true, message: msg);
    } catch (e) {
      final msg = messageOf(e);
      final m = RegExp(
        r'linked to:\s*(.+?)\.?$',
        caseSensitive: false,
      ).firstMatch(msg);
      return CustomerDeleteResult(
        ok: false,
        message: msg,
        linked: m == null
            ? const []
            : [
                for (final s in m.group(1)!.split(','))
                  if (s.trim().isNotEmpty) s.trim(),
              ],
      );
    }
  }

  Future<Customer?> lookupByContact(String contact) =>
      _repo.lookupByContact(contact);

  Future<List<CustomerHistoryEntry>> history(int customerId) =>
      _repo.fetchHistory(customerId);

  Future<List<String>> cities(String search) async {
    try {
      return await _repo.fetchCities(search);
    } catch (_) {
      return const [];
    }
  }

  /// Every customer matching the current filter (not just the pages shown),
  /// as CSV rows for the Export button.
  Future<ActionResult> exportCsv() async {
    try {
      final all = <Customer>[];
      var page = 1;
      while (true) {
        final p = await _repo.fetchPage(filter, page: page, limit: 200);
        all.addAll(p.customers);
        if (page >= p.totalPages || p.customers.isEmpty) break;
        page++;
      }
      if (all.isEmpty) return const ActionResult.fail('Nothing to export');
      String d(DateTime? v) =>
          v == null ? '' : v.toLocal().toString().substring(0, 10);
      await shareCsv(
        'customers',
        const [
          'Code',
          'Client name',
          'Company',
          'Company type',
          'Mobile',
          'Alternate mobile',
          'Email',
          'City',
          'Life cycle stage',
          'Converted by',
          'Last communication',
          'Products',
          'Status',
          'Created',
        ],
        [
          for (final c in all)
            [
              c.code,
              c.name,
              c.companyName ?? '',
              c.companyType ?? '',
              c.phone ?? '',
              c.altPhone ?? '',
              c.email ?? '',
              c.city ?? '',
              lookups.stageName(c.stageId) ?? '',
              c.convertedByName ?? '',
              d(c.lastCommunication?.communicationDate),
              c.products.map((p) => p.productName ?? '').join('; '),
              c.active ? 'Active' : 'Inactive',
              d(c.createdDate),
            ],
        ],
      );
      return ActionResult.ok('Exported ${all.length} customers');
    } catch (e) {
      return ActionResult.fail(messageOf(e));
    }
  }
}

class CustomerDeleteResult {
  const CustomerDeleteResult({
    required this.ok,
    required this.message,
    this.linked = const [],
  });
  final bool ok;
  final String message;

  /// Record types blocking the delete ("Invoices", "Tickets"...).
  final List<String> linked;
}
