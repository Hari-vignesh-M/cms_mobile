import 'dart:async';

import 'package:intl/intl.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/commonFunctions/xlsx_export.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/utils/constants/app_constant.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

class MetaLeadListViewModel extends BaseViewModel {
  MetaLeadListViewModel({MetaLeadRepository? repository})
    : _repo = repository ?? locator<MetaLeadRepository>() {
    _repo.changes.addListener(_onDataChanged);
  }

  final MetaLeadRepository _repo;

  // ---- filters ------------------------------------------------------------
  String search = '';
  LeadStatus? status;
  String? location;
  DemoFilter demo = DemoFilter.all;
  LeadDateRange? dateRange;
  LeadSort sort = LeadSort.latest;
  int page = 1;
  int pageSize = AppConstant.defaultPageSize;

  // ---- data ---------------------------------------------------------------
  LeadPage? result;
  List<String> locations = [];
  bool exporting = false;

  /// True while a filter/page change is re-fetching behind existing rows.
  bool refreshing = false;

  bool _loaded = false;
  int _request = 0;
  Timer? _debounce;
  Future<void>? _inflight;

  List<MetaLead> get leads => result?.items ?? const [];

  LeadQuery get query => LeadQuery(
    search: search,
    status: status,
    location: location,
    demo: demo,
    dateRange: dateRange,
    sort: sort,
    page: page,
    pageSize: pageSize,
  );

  Future<void> ensureLoaded() =>
      _loaded ? Future.value() : _inflight ?? _start(true);

  Future<void> reload() => _start(true);

  void setSearch(String value) {
    search = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      page = 1;
      _start(false);
    });
  }

  void setStatus(LeadStatus? value) {
    status = value;
    page = 1;
    _start(false);
  }

  void setLocation(String? value) {
    location = value;
    page = 1;
    _start(false);
  }

  void setDemo(DemoFilter value) {
    demo = value;
    page = 1;
    _start(false);
  }

  void setDateRange(LeadDateRange? value) {
    dateRange = value;
    page = 1;
    _start(false);
  }

  void setSort(LeadSort value) {
    sort = value;
    page = 1;
    _start(false);
  }

  void setPageSize(int value) {
    pageSize = value;
    page = 1;
    _start(false);
  }

  void goToPage(int value) {
    if (result == null || value == page) return;
    page = value.clamp(1, result!.totalPages);
    _start(false);
  }

  /// Used by the dashboard cards: jump to the list pre-filtered to a status
  /// and the dashboard's date range.
  void applyDashboardFilter(LeadStatus? statusFilter, LeadDateRange range) {
    _debounce?.cancel();
    search = '';
    status = statusFilter;
    location = null;
    demo = DemoFilter.all;
    dateRange = range;
    page = 1;
    if (_loaded) _start(false);
  }

  void clearFilters() {
    _debounce?.cancel();
    search = '';
    status = null;
    location = null;
    demo = DemoFilter.all;
    dateRange = null;
    page = 1;
    _start(false);
  }

  Future<ActionResult> quickUpdateStatus(
    MetaLead lead,
    LeadStatus to,
    String remarks,
  ) async {
    setState(ViewState.secondaryLoader);
    try {
      await _repo.updateStatus(lead.id, to, remarks: remarks);
      await (_inflight ?? _start(false));
      return ActionResult.ok('${lead.name} marked as ${to.label}.');
    } catch (e) {
      setState(result == null ? ViewState.error : ViewState.success);
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<ActionResult> updateLead(MetaLead lead) async {
    setState(ViewState.secondaryLoader);
    try {
      await _repo.updateLead(lead);
      await (_inflight ?? _start(false));
      return const ActionResult.ok('Lead updated successfully.');
    } catch (e) {
      setState(ViewState.success);
      return ActionResult.fail(messageOf(e));
    }
  }

  /// Exports every lead matching the current filters (not just this page).
  Future<ActionResult> exportToExcel() async {
    if (exporting) {
      return const ActionResult.fail('An export is already running.');
    }
    exporting = true;
    notify();
    try {
      final all = await _repo.fetchAllMatching(query);
      if (all.isEmpty) {
        return const ActionResult.fail('There are no leads to export.');
      }
      final rows = <List<Object?>>[
        [
          'Email',
          'Contact Number',
          'Contact Person Name',
          'No. of Rooms',
          'No. of Properties',
          'Need to Schedule Demo',
          'Status',
          'Location',
          'Created Date',
        ],
        for (final l in all)
          [
            l.email,
            l.phone,
            l.name,
            l.rooms,
            l.properties,
            l.needDemo ? 'Yes' : 'No',
            l.status.label,
            l.location,
            AppFormat.date(l.createdAt),
          ],
      ];
      final saved = await saveXlsx(
        dialogTitle: 'Export leads',
        fileName:
            'meta_leads_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}',
        sheetName: 'Meta Leads',
        rows: rows,
      );
      return saved
          ? ActionResult.ok('Exported ${all.length} leads to Excel.')
          : const ActionResult.ok(); // user dismissed the save dialog: stay quiet
    } catch (_) {
      return const ActionResult.fail(
        'Could not export the leads. Please try again.',
      );
    } finally {
      exporting = false;
      notify();
    }
  }

  void _onDataChanged() {
    if (_loaded) _inflight ?? _start(false);
  }

  Future<void> _start(bool showLoader) {
    final f = _load(showLoader);
    _inflight = f;
    f.whenComplete(() {
      if (identical(_inflight, f)) _inflight = null;
    });
    return f;
  }

  Future<void> _load(bool showLoader) async {
    final id = ++_request;
    if (showLoader || result == null) {
      setState(ViewState.busy);
    } else {
      refreshing = true;
      notify();
    }
    try {
      final q = query;
      final futures = await Future.wait([
        _repo.fetchLeads(q),
        if (locations.isEmpty || showLoader) _repo.fetchLocations(),
      ]);
      if (id != _request) return;
      refreshing = false;
      result = futures[0] as LeadPage;
      page = result!.page;
      if (futures.length > 1) locations = futures[1] as List<String>;
      _loaded = true;
      errorMsg = '';
      setState(ViewState.success);
    } catch (e) {
      if (id != _request) return;
      refreshing = false;
      if (result == null) {
        errorMsg = messageOf(e);
        setState(ViewState.error);
      } else {
        setState(ViewState.success);
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }
}
