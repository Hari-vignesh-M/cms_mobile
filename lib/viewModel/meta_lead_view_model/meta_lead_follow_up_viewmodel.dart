import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

enum FollowUpTab {
  pending('Pending'),
  overdue('Overdue'),
  completed('Completed'),
  all('All');

  const FollowUpTab(this.label);
  final String label;
}

class MetaLeadFollowUpViewModel extends BaseViewModel {
  MetaLeadFollowUpViewModel({MetaLeadRepository? repository})
    : _repo = repository ?? locator<MetaLeadRepository>() {
    _repo.changes.addListener(_onDataChanged);
  }

  final MetaLeadRepository _repo;

  List<LeadFollowUp> followUps = [];
  FollowUpTab tab = FollowUpTab.pending;
  String search = '';

  bool _loaded = false;
  int _request = 0;
  Future<void>? _inflight;

  List<String> get teamMembers => _repo.teamMembers;

  bool _inTab(LeadFollowUp f, FollowUpTab t) {
    switch (t) {
      case FollowUpTab.pending:
        return f.isPending;
      case FollowUpTab.overdue:
        return f.isOverdue();
      case FollowUpTab.completed:
        return f.isCompleted;
      case FollowUpTab.all:
        return true;
    }
  }

  int countOf(FollowUpTab t) => followUps.where((f) => _inTab(f, t)).length;

  List<LeadFollowUp> get visible {
    final term = search.trim().toLowerCase();
    final list = followUps.where((f) {
      if (!_inTab(f, tab)) return false;
      if (term.isEmpty) return true;
      return f.leadName.toLowerCase().contains(term) ||
          f.remarks.toLowerCase().contains(term) ||
          f.assignedTo.toLowerCase().contains(term);
    }).toList();
    if (tab == FollowUpTab.pending || tab == FollowUpTab.overdue) {
      list.sort((a, b) => a.nextFollowUpDate!.compareTo(b.nextFollowUpDate!));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  void setTab(FollowUpTab t) {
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
      final r = await _repo.fetchFollowUps();
      if (id != _request) return;
      followUps = r;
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

  Future<ActionResult> addFollowUp({
    required String leadId,
    required String remarks,
    DateTime? nextDate,
    required String assignedTo,
  }) => _act(
    () => _repo.addFollowUp(
      leadId: leadId,
      remarks: remarks,
      nextDate: nextDate,
      assignedTo: assignedTo,
    ),
    'Follow-up added.',
  );

  Future<ActionResult> complete(LeadFollowUp f, String remarks) => _act(
    () => _repo.completeFollowUp(f.id, remarks: remarks),
    'Follow-up marked as done.',
  );

  @override
  void dispose() {
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }
}
