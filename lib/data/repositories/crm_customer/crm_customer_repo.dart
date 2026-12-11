import 'package:cms/data/models/crm_customer/crm_customer_model.dart';

/// Contract between the Customer view model and its data source. The API
/// version is in `crm_customer_api_repo.dart`. Throws `AppException`s.
abstract class CrmCustomerRepository {
  Future<CustomerLookups> fetchLookups();

  Future<CustomerPage> fetchPage(
    CustomerFilter filter, {
    required int page,
    int limit,
  });

  /// Creates (no id) or updates (has id) and returns the server's message.
  Future<String> save(CustomerDraft draft);

  Future<List<CustomerComment>> fetchComments(int customerId);

  Future<void> addComment(int customerId, String text);

  Future<void> deleteComment(int commentId);

  Future<List<CustomerHistoryEntry>> fetchHistory(int customerId);

  /// Existing customer with this mobile number or email, if any (the web's
  /// "Fetch" on the create screen).
  Future<Customer?> lookupByContact(String contact);

  /// City names for the filter (`Customer/GetCities`).
  Future<List<String>> fetchCities(String search);

  /// `Customer/DeleteUser/{id}`, or with [force] `Customer/ForceDeleteUser/{id}`
  /// which also removes the linked records. Throws with the server's message
  /// (e.g. "... linked to: Invoices, Tickets.") when it cannot delete.
  Future<String> delete(int customerId, {bool force = false});
}
