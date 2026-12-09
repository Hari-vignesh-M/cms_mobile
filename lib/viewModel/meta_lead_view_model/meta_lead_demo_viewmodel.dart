import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

enum DemoTab {
  upcoming('Upcoming'),
  completed('Completed'),
  cancelled('Cancelled');

  const DemoTab(this.label);
  final String label;
}

class MetaLeadDemoViewModel extends BaseViewModel {
  MetaLeadDemoViewModel({MetaLeadRepository? repository})
    : _repo = repository ?? locator<MetaLeadRepository>() {
    _repo.changes.addListener(_onDataChanged);
  }

  final MetaLeadRepository _repo;

  List<LeadDemo> demos = [];
  DemoTab tab = DemoTab.upcoming;
  String search = '';

  bool _loaded = false;
  int _request = 0;
  Future<void>? _inflight;

  List<String> get teamMembers => _repo.teamMembers;

  bool _inTab(LeadDemo d, DemoTab t) {
    switch (t) {
      case DemoTab.upcoming:
        return d.status == DemoStatus.scheduled;
      case DemoTab.completed:
        return d.status == DemoStatus.completed;
      case DemoTab.cancelled:
        return d.status == DemoStatus.cancelled;
    }
  }

  int countOf(DemoTab t) => demos.where((d) => _inTab(d, t)).length;

  int get missedCount => demos.where((d) => d.isMissed).length;

  List<LeadDemo> get visible {
    final term = search.trim().toLowerCase();
    final list = demos.where((d) {
      if (!_inTab(d, tab)) return false;
      if (term.isEmpty) return true;
      return d.leadName.toLowerCase().contains(term) ||
          d.leadLocation.toLowerCase().contains(term) ||
          d.assignedTo.toLowerCase().contains(term);
    }).toList();
    // Upcoming reads soonest first; the rest newest first.
    list.sort(
      (a, b) => tab == DemoTab.upcoming
          ? a.scheduledAt.compareTo(b.scheduledAt)
          : b.scheduledAt.compareTo(a.scheduledAt),
    );
    return list;
  }

  void setTab(DemoTab t) {
    tab = t;
    notify();
  }

  void setSearch(String v) {
    search = v;
    notify();
  }

  Future<void> ensureLoaded() =>
      _loaded ? Future.value() : _inflight ?? _start(true);

  Future<void> reload() => _start(true);

  Future<List<MetaLead>> leadOptions() => _repo.fetchAllLeads();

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
    if (showLoader || !_loaded) setState(ViewState.busy);
    try {
      final r = await _repo.fetchDemos();
      if (id != _request) return;
      demos = r;
      _loaded = true;
      errorMsg = '';
      setState(ViewState.success);
    } catch (e) {
      if (id != _request) return;
      if (!_loaded) {
        errorMsg = messageOf(e);
        setState(ViewState.error);
      } else {
        setState(ViewState.success);
      }
    }
  }

  Future<ActionResult> _act(
    Future<void> Function() fn,
    String okMessage,
  ) async {
    setState(ViewState.secondaryLoader);
    try {
      await fn();
      await (_inflight ?? _start(false));
      setState(ViewState.success);
      return ActionResult.ok(okMessage);
    } catch (e) {
      setState(ViewState.success);
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<ActionResult> schedule({
    required String leadId,
    required DateTime scheduledAt,
    required String assignedTo,
    String remarks = '',
  }) => _act(
    () => _repo.scheduleDemo(
      leadId: leadId,
      scheduledAt: scheduledAt,
      assignedTo: assignedTo,
      remarks: remarks,
    ),
    'Demo scheduled.',
  );

  Future<ActionResult> reschedule(LeadDemo d, DateTime at, String remarks) =>
      _act(
        () => _repo.rescheduleDemo(d.id, at, remarks: remarks),
        'Demo rescheduled.',
      );

  Future<ActionResult> updateStatus(
    LeadDemo d,
    DemoStatus to,
    String remarks,
  ) => _act(
    () => _repo.updateDemoStatus(d.id, to, remarks: remarks),
    'Demo marked as ${to.label.toLowerCase()}.',
  );

  @override
  void dispose() {
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }
}
