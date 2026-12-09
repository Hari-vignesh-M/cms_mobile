import 'package:cms/data/models/meta_lead/lead_dashboard_model.dart';
import 'package:cms/data/models/meta_lead/lead_filter_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

class MetaLeadDashboardViewModel extends BaseViewModel {
  MetaLeadDashboardViewModel({MetaLeadRepository? repository})
    : _repo = repository ?? locator<MetaLeadRepository>() {
    _repo.changes.addListener(_onDataChanged);
  }

  final MetaLeadRepository _repo;

  LeadDateRange _range = LeadDateRange.quick(DateFilterType.thisMonth);
  LeadDashboardData? data;
  bool _loaded = false;
  int _request = 0;
  Future<void>? _inflight;

  LeadDateRange get range => _range;
  bool get hasData => data != null;

  /// Loads once; later visits reuse the data (no duplicate calls).
  Future<void> ensureLoaded() =>
      _loaded ? Future.value() : _inflight ?? _start(true);

  Future<void> reload() => _start(true);

  Future<void> setFilter(DateFilterType type) {
    if (type == DateFilterType.custom) return Future.value();
    _range = LeadDateRange.quick(type);
    return _start(true);
  }

  Future<void> setCustomRange(DateTime start, DateTime end) {
    _range = LeadDateRange.custom(start, end);
    return _start(true);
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
    if (showLoader || data == null) setState(ViewState.busy);
    try {
      final result = await _repo.fetchDashboard(_range);
      if (id != _request) return;
      data = result;
      _loaded = true;
      errorMsg = '';
      setState(ViewState.success);
    } catch (e) {
      if (id != _request) return;
      if (data == null) {
        errorMsg = messageOf(e);
        setState(ViewState.error);
      }
    }
  }

  @override
  void dispose() {
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }
}
