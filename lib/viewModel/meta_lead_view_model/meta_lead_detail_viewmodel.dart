import 'package:cms/data/models/meta_lead/lead_demo_model.dart';
import 'package:cms/data/models/meta_lead/lead_follow_up_model.dart';
import 'package:cms/data/models/meta_lead/lead_status.dart';
import 'package:cms/data/models/meta_lead/lead_status_history_model.dart';
import 'package:cms/data/models/meta_lead/meta_lead_model.dart';
import 'package:cms/data/repositories/meta_lead/meta_lead_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Everything shown on the Lead Details screen, plus the actions available
/// from it (status, follow-ups, demos, edit).
class MetaLeadDetailViewModel extends BaseViewModel {
  MetaLeadDetailViewModel({MetaLeadRepository? repository})
    : _repo = repository ?? locator<MetaLeadRepository>() {
    _repo.changes.addListener(_onDataChanged);
  }

  final MetaLeadRepository _repo;

  String? leadId;
  MetaLead? lead;
  List<LeadFollowUp> followUps = [];
  List<LeadDemo> demos = [];
  List<LeadStatusHistory> history = [];

  bool _loaded = false;
  int _request = 0;
  Future<void>? _inflight;

  List<String> get teamMembers => _repo.teamMembers;

  List<LeadFollowUp> get pendingFollowUps =>
      followUps.where((f) => f.isPending).toList()
        ..sort((a, b) => a.nextFollowUpDate!.compareTo(b.nextFollowUpDate!));

  int get overdueCount => followUps.where((f) => f.isOverdue()).length;

  /// The demo that is still to happen, if any.
  LeadDemo? get activeDemo {
    for (final d in demos) {
      if (d.status == DemoStatus.scheduled) return d;
    }
    return null;
  }

  /// The earliest follow-up still to do, if any.
  LeadFollowUp? get nextFollowUp {
    final p = pendingFollowUps;
    return p.isEmpty ? null : p.first;
  }

  /// Sales pipeline shown as a progress bar ("Lost" is shown separately).
  static const List<LeadStatus> pipeline = [
    LeadStatus.newLead,
    LeadStatus.contacted,
    LeadStatus.followUpRequired,
    LeadStatus.demoScheduled,
    LeadStatus.demoCompleted,
    LeadStatus.converted,
  ];

  /// 1-based position of the lead in [pipeline]; 0 when the lead is lost.
  int get pipelineStep {
    final s = lead?.status;
    if (s == null || s == LeadStatus.lost) return 0;
    return pipeline.indexOf(s) + 1;
  }

  bool get isLost => lead?.status == LeadStatus.lost;

  /// Follow-ups + status changes, for the Activity tab badge.
  int get activityCount => followUps.length + history.length;

  /// Opens a lead. Re-opening the same lead keeps what is already loaded.
  Future<void> load(String id, {bool force = false}) {
    if (id != leadId) {
      leadId = id;
      lead = null;
      followUps = [];
      demos = [];
      history = [];
      _loaded = false;
    }
    if (_loaded && !force) return Future.value();
    return _inflight ?? _start(true);
  }

  Future<void> reload() => _start(true);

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
    final id = leadId;
    if (id == null) return;
    final request = ++_request;
    if (showLoader || lead == null) setState(ViewState.busy);
    try {
      final r = await Future.wait([
        _repo.fetchLead(id),
        _repo.fetchFollowUps(leadId: id),
        _repo.fetchDemos(leadId: id),
        _repo.fetchStatusHistory(id),
      ]);
      if (request != _request) return;
      lead = r[0] as MetaLead;
      followUps = r[1] as List<LeadFollowUp>;
      demos = r[2] as List<LeadDemo>;
      history = r[3] as List<LeadStatusHistory>;
      _loaded = true;
      errorMsg = '';
      setState(ViewState.success);
    } catch (e) {
      if (request != _request) return;
      if (lead == null) {
        errorMsg = messageOf(e);
        setState(ViewState.error);
      } else {
        setState(ViewState.success);
      }
    }
  }

  // ------------------------------------------------------------- actions --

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

  Future<ActionResult> updateStatus(LeadStatus to, String remarks) => _act(
    () => _repo.updateStatus(leadId!, to, remarks: remarks),
    'Status updated to ${to.label}.',
  );

  Future<ActionResult> updateLead(MetaLead updated) =>
      _act(() => _repo.updateLead(updated), 'Lead updated successfully.');

  Future<ActionResult> addFollowUp({
    required String remarks,
    DateTime? nextDate,
    required String assignedTo,
  }) => _act(
    () => _repo.addFollowUp(
      leadId: leadId!,
      remarks: remarks,
      nextDate: nextDate,
      assignedTo: assignedTo,
    ),
    'Follow-up added.',
  );

  Future<ActionResult> completeFollowUp(LeadFollowUp f, String remarks) => _act(
    () => _repo.completeFollowUp(f.id, remarks: remarks),
    'Follow-up marked as done.',
  );

  Future<ActionResult> scheduleDemo({
    required DateTime scheduledAt,
    required String assignedTo,
    String remarks = '',
  }) => _act(
    () => _repo.scheduleDemo(
      leadId: leadId!,
      scheduledAt: scheduledAt,
      assignedTo: assignedTo,
      remarks: remarks,
    ),
    'Demo scheduled.',
  );

  Future<ActionResult> rescheduleDemo(
    LeadDemo d,
    DateTime at,
    String remarks,
  ) => _act(
    () => _repo.rescheduleDemo(d.id, at, remarks: remarks),
    'Demo rescheduled.',
  );

  Future<ActionResult> updateDemoStatus(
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
