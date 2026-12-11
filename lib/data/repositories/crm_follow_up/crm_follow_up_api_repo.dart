import 'package:cms/data/models/crm_follow_up/crm_follow_up_model.dart';
import 'package:cms/data/repositories/crm_follow_up/crm_follow_up_repo.dart';
import 'package:cms/services/api/api_client.dart';

/// Upcoming follow-ups and reminders (`/api/FollowUpReminder/...`).
class CrmFollowUpApiRepository implements CrmFollowUpRepository {
  CrmFollowUpApiRepository(this._api);

  final ApiClient _api;

  List<Map<String, dynamic>> _rows(Map<String, dynamic> json) {
    final d = json['data'];
    return [
      for (final e in d is List ? d : const [])
        if (e is Map<String, dynamic>) e,
    ];
  }

  @override
  Future<List<UpcomingFollowUp>> fetchUpcoming(FollowUpQuery query) async {
    final body = query.toJson();
    // A custom range with no dates picked yet loads nothing, like the web.
    if (body == null) return const [];
    final json = await _api.post('FollowUpReminder/GetUpcoming', body: body);
    return _rows(json).map(UpcomingFollowUp.fromJson).toList();
  }

  @override
  Future<List<ReminderUser>> fetchRecipients() async {
    final json = await _api.get('FollowUpReminder/GetRecipientUsers');
    return _rows(json).map(ReminderUser.fromJson).toList();
  }

  @override
  Future<String> sendReminder(ReminderRequest request) async {
    final json = await _api.post(
      'FollowUpReminder/SendReminder',
      body: request.toJson(),
    );
    return json['message'] as String? ?? 'Reminder sent';
  }

  @override
  Future<List<ReminderLog>> fetchHistory(UpcomingFollowUp item) async {
    final json = await _api.get(
      'FollowUpReminder/GetReminderHistory/'
      '${Uri.encodeComponent(item.entityType)}/${item.followUpId}',
    );
    return _rows(json).map(ReminderLog.fromJson).toList();
  }

  @override
  Future<ReminderPreview> previewReminder(ReminderRequest request) async {
    final json = await _api.post(
      'FollowUpReminder/PreviewReminder',
      body: request.toJson(),
    );
    final d = json['data'];
    final data = d is Map<String, dynamic> ? d : const <String, dynamic>{};
    final msgs = data['messages'];
    final warns = data['warnings'];
    return ReminderPreview(
      messages: [
        for (final m in (msgs is List ? msgs : const []))
          if (m is Map<String, dynamic>) ReminderPreviewMessage.fromJson(m),
      ],
      warnings: [for (final w in (warns is List ? warns : const [])) '$w'],
    );
  }
}
