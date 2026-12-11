import 'package:cms/data/models/crm_lead/crm_lead_model.dart';

/// Contract between the Lead view model and its data source. The API
/// version is in `crm_lead_api_repo.dart`. Throws `AppException` subclasses.
abstract class CrmLeadRepository {
  Future<LeadLookups> fetchLookups();

  Future<LeadPage> fetchPage(LeadFilter filter, {required int page, int limit});

  /// Creates (no id) or updates (has id) the lead and returns the message
  /// the server gave.
  Future<String> save(LeadDraft draft);

  Future<void> delete(int leadId);
}
