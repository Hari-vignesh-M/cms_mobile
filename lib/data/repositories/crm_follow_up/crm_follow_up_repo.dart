import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';

/// Contract between the Follow-ups view model and its data source. The API
/// version is in `crm_follow_up_api_repo.dart`. Throws `AppException`s.
abstract class CrmFollowUpRepository {
  Future<List<UpcomingFollowUp>> fetchUpcoming(FollowUpQuery query);

  Future<List<ReminderUser>> fetchRecipients();

  /// Sends reminders (WhatsApp / email) and returns the server's message.
  Future<String> sendReminder(ReminderRequest request);

  Future<List<ReminderLog>> fetchHistory(UpcomingFollowUp item);

  /// The WhatsApp message(s) that would go out, without sending anything.
  Future<ReminderPreview> previewReminder(ReminderRequest request);
}
