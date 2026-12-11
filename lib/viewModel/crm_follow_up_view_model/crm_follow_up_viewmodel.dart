import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/data/repositories/crm_follow_up/crm_follow_up_repo.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Upcoming follow-ups: server window (period) + client-side filters,
/// multi-select, and reminders.
class CrmFollowUpViewModel extends BaseViewModel {
  CrmFollowUpViewModel({CrmFollowUpRepository? repo})
    : _repo = repo ?? locator<CrmFollowUpRepository>();

  final CrmFollowUpRepository _repo;

  FollowUpQuery query = const FollowUpQuery();
  FollowUpFilter filter = const FollowUpFilter();

  List<UpcomingFollowUp> all = const [];
  final Set<String> selected = {};
  bool loading = false;
  bool sending = false;
  String? error;
  int _token = 0;

  List<ReminderUser> recipients = const [];
  bool _recipientsLoaded = false;

  /// What the list shows: everything fetched that passes the filters.
  List<UpcomingFollowUp> get visible {
    final v = all.where(filter.matches).toList()
      ..sort(
        (a, b) => (a.nextFollowUpDate ?? DateTime(9999)).compareTo(
          b.nextFollowUpDate ?? DateTime(9999),
        ),
      );
    return v;
  }

  /// Counters over the fetched list, ignoring the "due" chip itself so the
  /// numbers stay meaningful while one is selected.
  int count(FollowUpDue d) => all
      .where(filter.copyWith(due: null).matches)
      .where((f) => f.inBucket(d))
      .length;

  List<String> get salesPeople => {
    for (final f in all)
      if ((f.salesPersonName ?? '').isNotEmpty) f.salesPersonName!,
  }.toList()..sort();

  List<UpcomingFollowUp> get selectedItems =>
      all.where((f) => selected.contains(f.key)).toList();

  Future<void> load() async {
    final token = ++_token;
    loading = true;
    error = null;
    notify();
    try {
      final rows = await _repo.fetchUpcoming(query);
      if (token != _token) return;
      all = rows;
      selected.removeWhere((k) => !rows.any((f) => f.key == k));
    } catch (e) {
      if (token != _token) return;
      error = messageOf(e);
    }
    loading = false;
    notify();
  }

  Future<void> setQuery(FollowUpQuery next) {
    query = next;
    return load();
  }

  void setFilter(FollowUpFilter next) {
    filter = next;
    notify();
  }

  void toggle(UpcomingFollowUp f) {
    selected.contains(f.key) ? selected.remove(f.key) : selected.add(f.key);
    notify();
  }

  void selectAllVisible() {
    selected
      ..clear()
      ..addAll(visible.map((f) => f.key));
    notify();
  }

  void clearSelection() {
    selected.clear();
    notify();
  }

  Future<void> ensureRecipients() async {
    if (_recipientsLoaded) return;
    _recipientsLoaded = true;
    try {
      recipients = await _repo.fetchRecipients();
      notify();
    } catch (_) {
      _recipientsLoaded = false;
    }
  }

  Future<ActionResult> send(ReminderRequest request) async {
    final problem = request.error;
    if (problem != null) return ActionResult.fail(problem);
    sending = true;
    notify();
    try {
      final msg = await _repo.sendReminder(request);
      selected.clear();
      await load();
      sending = false;
      notify();
      return ActionResult.ok(msg);
    } catch (e) {
      sending = false;
      notify();
      return ActionResult.fail(messageOf(e));
    }
  }

  Future<List<ReminderLog>> history(UpcomingFollowUp item) =>
      _repo.fetchHistory(item);

  /// What the WhatsApp reminder would say; throws on a server error.
  Future<ReminderPreview> preview(ReminderRequest request) =>
      _repo.previewReminder(request);
}
