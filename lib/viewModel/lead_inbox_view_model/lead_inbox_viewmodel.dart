import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';
import 'package:cms/data/repositories/lead_inbox/lead_inbox_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Lead Inbox for both screens: the Board (home / dashboard) and the List.
///
/// One filter drives both. The board holds every stage; the list adds a
/// status chip and pages through results. Actions (pick up, assign, status,
/// convert) reload whatever is on screen afterwards.
class LeadInboxViewModel extends BaseViewModel {
  LeadInboxViewModel({LeadInboxRepository? repo})
    : _repo = repo ?? locator<LeadInboxRepository>();

  final LeadInboxRepository _repo;

  InboxFilter filter = InboxFilter.none;
  InboxOptions options = const InboxOptions();
  InboxConfig config = const InboxConfig();
  bool canWrite = false;

  InboxPipeline? pipeline;
  String? pipelineError;
  bool loadingPipeline = false;

  final List<InboxLead> leads = [];
  InboxSummary summary = const InboxSummary();
  int total = 0;
  int _page = 0;
  bool hasMore = false;
  bool loadingList = false;
  bool loadingMore = false;
  String? listError;

  bool _optionsLoaded = false;

  // Responses can arrive out of order when filters change quickly; only the
  // newest request may write its result.
  int _pipelineToken = 0;
  int _listToken = 0;

  InboxPermissions permissionsFor(InboxLead lead) =>
      InboxPermissions(lead, options, canWrite: canWrite);

  /// Pick-lists, access rights and Meta status. Safe to call repeatedly.
  Future<void> ensureOptions() async {
    if (_optionsLoaded) return;
    _optionsLoaded = true;
    try {
      final r = await Future.wait([
        _repo.fetchOptions(),
        _repo.fetchConfig(),
        _repo.fetchCanWrite(),
      ]);
      options = r[0] as InboxOptions;
      config = r[1] as InboxConfig;
      canWrite = r[2] as bool;
      notify();
    } catch (_) {
      _optionsLoaded = false; // retry next time; screens still work read-only
    }
  }

  Future<void> loadPipeline() async {
    final token = ++_pipelineToken;
    loadingPipeline = true;
    pipelineError = null;
    notify();
    try {
      final p = await _repo.fetchPipeline(filter);
      if (token != _pipelineToken) return;
      pipeline = p;
    } catch (e) {
      if (token != _pipelineToken) return;
      pipelineError = messageOf(e);
    }
    loadingPipeline = false;
    notify();
  }

  Future<void> loadList() async {
    final token = ++_listToken;
    loadingList = true;
    listError = null;
    notify();
    try {
      final p = await _repo.fetchPage(filter, page: 1);
      if (token != _listToken) return;
      leads
        ..clear()
        ..addAll(p.leads);
      _page = p.page;
      hasMore = p.hasMore;
      total = p.total;
      summary = p.summary;
    } catch (e) {
      if (token != _listToken) return;
      listError = messageOf(e);
    }
    loadingList = false;
    notify();
  }

  Future<void> loadMore() async {
    if (!hasMore || loadingMore || loadingList) return;
    final token = _listToken;
    loadingMore = true;
    notify();
    try {
      final p = await _repo.fetchPage(filter, page: _page + 1);
      if (token != _listToken) return;
      leads.addAll(p.leads);
      _page = p.page;
      hasMore = p.hasMore;
    } catch (e) {
      if (token == _listToken) listError = messageOf(e);
    }
    loadingMore = false;
    notify();
  }

  Future<void> refreshAll({bool board = true, bool list = true}) => Future.wait(
    [if (board) loadPipeline(), if (list) loadList(), _refreshConfig()],
  );

  Future<void> _refreshConfig() async {
    try {
      config = await _repo.fetchConfig();
      notify();
    } catch (_) {}
  }

  /// Changes the filter and reloads both views.
  Future<void> applyFilter(InboxFilter next) {
    filter = next;
    return refreshAll();
  }

  Future<void> setSearch(String text) {
    if (text == filter.search) return Future.value();
    return applyFilter(filter.copyWith(search: text));
  }

  Future<void> setStatus(InboxStatus? status) =>
      applyFilter(filter.copyWith(status: status));

  Future<void> clearFilters() =>
      applyFilter(InboxFilter(search: filter.search));

  // ---- actions -------------------------------------------------------------

  Future<ActionResult> _act(Future<void> Function() call, String done) async {
    try {
      await call();
      await refreshAll();
      return ActionResult.ok(done);
    } catch (e) {
      // A 409 means somebody else changed the lead first: show fresh data.
      await refreshAll();
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<ActionResult> pickUp(InboxLead lead) => _act(
    () => _repo.assign([lead.id], options.currentUserId),
    'Lead picked up',
  );

  /// [userId] null unassigns.
  Future<ActionResult> assign(InboxLead lead, int? userId) => _act(
    () => _repo.assign([lead.id], userId),
    userId == null ? 'Lead unassigned' : 'Lead assigned',
  );

  /// Bulk assign: one call for all [leads] (the web allows several at once).
  Future<ActionResult> assignMany(List<InboxLead> leads, int userId) => _act(
    () => _repo.assign([for (final l in leads) l.id], userId),
    leads.length == 1 ? 'Lead assigned' : '${leads.length} leads assigned',
  );

  Future<ActionResult> markContacted(InboxLead lead) => _act(
    () => _repo.setStatus(lead.id, InboxStatus.contacted),
    'Marked as contacted',
  );

  Future<ActionResult> reopen(InboxLead lead) => _act(
    () => _repo.setStatus(lead.id, InboxStatus.newLead),
    'Lead reopened',
  );

  Future<ActionResult> markNotInterested(InboxLead lead, String reason) {
    if (reason.trim().isEmpty) {
      return Future.value(
        const ActionResult.fail('Give the reason the lead is not interested'),
      );
    }
    return _act(
      () => _repo.setStatus(
        lead.id,
        InboxStatus.notInterested,
        note: reason.trim(),
      ),
      'Lead marked Not Interested',
    );
  }

  /// Returns the raw outcome so the screen can ask for a phone number or
  /// offer to link to an existing lead; reloads after a successful convert.
  Future<ConvertOutcome> convert(
    InboxLead lead, {
    String? phone,
    int? linkExistingLeadId,
  }) async {
    try {
      final o = await _repo.convert(
        lead.id,
        phone: phone,
        linkExistingLeadId: linkExistingLeadId,
      );
      if (o is ConvertCreated) await refreshAll();
      return o;
    } catch (_) {
      await refreshAll();
      rethrow;
    }
  }

  Future<ActionResult> syncMeta() async {
    try {
      final msg = await _repo.syncMeta();
      await refreshAll();
      return ActionResult.ok(msg);
    } catch (e) {
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<InboxLead> fetchDetail(int id) => _repo.fetchLead(id);
}
