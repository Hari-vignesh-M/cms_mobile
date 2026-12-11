import 'package:cms/data/models/lead_inbox/lead_inbox_model.dart';

/// Whether Meta is hooked up on the server, and how much is waiting.
class InboxConfig {
  const InboxConfig({
    this.metaCanSync = false,
    this.lastReceivedDate,
    this.pendingCount = 0,
  });

  final bool metaCanSync;
  final DateTime? lastReceivedDate;
  final int pendingCount;
}

/// Contract between the Lead Inbox view model and its data source
/// (`AuthApiRepository`-style: the API version is in
/// `lead_inbox_api_repo.dart`). Throws `AppException` subclasses.
abstract class LeadInboxRepository {
  Future<InboxOptions> fetchOptions();
  Future<InboxConfig> fetchConfig();

  /// Whether this user has write access to the "Lead Inbox" menu.
  Future<bool> fetchCanWrite();

  /// Board: every stage with up to [perStageLimit] leads.
  Future<InboxPipeline> fetchPipeline(
    InboxFilter filter, {
    int perStageLimit = 50,
  });

  /// List: one page, newest first.
  Future<InboxPage> fetchPage(
    InboxFilter filter, {
    required int page,
    int limit = 20,
  });

  Future<InboxLead> fetchLead(int id);

  /// [userId] null unassigns.
  Future<void> assign(List<int> ids, int? userId);

  Future<void> setStatus(int id, InboxStatus status, {String? note});

  Future<ConvertOutcome> convert(
    int id, {
    String? phone,
    int? linkExistingLeadId,
  });

  /// Pulls the last [days] days of leads from Meta.
  Future<String> syncMeta({int days = 30});
}
