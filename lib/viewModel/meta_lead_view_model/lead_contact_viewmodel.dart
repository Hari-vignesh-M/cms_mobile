import 'package:cms/services/call_log/call_log_service.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/config/di/locator.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';

/// Result of a call to a lead: what to tell the user afterwards.
class CallResult {
  const CallResult(this.message, {this.isError = false});

  /// Empty when there is nothing to report (call not tracked).
  final String message;
  final bool isError;
}

/// Contacting a lead: phone call (with optional call-log check), email,
/// WhatsApp and SMS. Screens only show the permission dialogs and toasts.
class LeadContactViewModel extends BaseViewModel {
  LeadContactViewModel({CallLogService? callLog})
    : _callLog = callLog ?? locator<CallLogService>();

  final CallLogService _callLog;

  /// Call tracking needs the Android call log.
  bool get callTrackingSupported => _callLog.supported;

  Future<bool> hasCallLogPermission() => _callLog.hasPermission();
  Future<bool> requestCallLogPermission() => _callLog.requestPermission();

  /// False once Android stops showing the permission popup.
  Future<bool> canAskCallLogAgain() => _callLog.canAskAgain();
  Future<void> openAppSettings() => _callLog.openSettings();

  /// Opens the dialer. With [track], waits until the user is back in the app
  /// and checks the call log to see whether the call connected.
  Future<CallResult> call(
    String phone, {
    required bool track,
    String? name,
  }) async {
    final startedAt = DateTime.now();
    final launched = await AppLauncher.call(phone);
    if (!launched.success) {
      return CallResult(
        launched.message ?? 'Could not start the call.',
        isError: true,
      );
    }
    if (!track) return const CallResult('');

    await _callLog.waitUntilAppResumed();
    // The call log is written a moment after the call ends.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    final check = await _callLog.check(phone, startedAt);
    final who = (name == null || name.isEmpty) ? 'the lead' : name;
    switch (check.outcome) {
      case CallOutcome.connected:
        final d = check.duration;
        final text = d.inMinutes > 0
            ? '${d.inMinutes}m ${d.inSeconds % 60}s'
            : '${d.inSeconds}s';
        return CallResult('Call with $who connected · $text');
      case CallOutcome.notConnected:
        return CallResult('Call to $who was not connected.', isError: true);
      case CallOutcome.notFound:
        return CallResult(
          'No call to $who found in the call log.',
          isError: true,
        );
    }
  }

  Future<ActionResult> email(String address) async {
    final r = await AppLauncher.email(address);
    return r.success
        ? const ActionResult.ok()
        : ActionResult.fail(r.message ?? 'Could not open the email app.');
  }

  Future<ActionResult> whatsapp(String phone) async {
    final r = await AppLauncher.whatsapp(phone);
    return r.success
        ? const ActionResult.ok()
        : ActionResult.fail(r.message ?? 'Could not open WhatsApp.');
  }

  Future<ActionResult> openMap(String place) async {
    final r = await AppLauncher.maps(place);
    return r.success
        ? const ActionResult.ok()
        : ActionResult.fail(r.message ?? 'Could not open maps.');
  }

  Future<ActionResult> sms(String phone) async {
    final r = await AppLauncher.sms(phone);
    return r.success
        ? const ActionResult.ok()
        : ActionResult.fail(r.message ?? 'Could not open the messaging app.');
  }
}
