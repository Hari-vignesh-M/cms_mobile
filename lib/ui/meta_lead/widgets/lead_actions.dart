import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/services/call_log/call_log_service.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';

final _callLog = CallLogService();

/// Opens the device dialer with `tel:`, then (with the user's permission)
/// checks the device call log when they come back to see whether the call
/// actually connected.
Future<void> callLead(
  BuildContext context,
  String phone, {
  String? name,
}) async {
  var track = await _callLog.hasPermission();
  if (!track && _callLog.supported && context.mounted) {
    track = await _askForCallLog(context);
  }

  final startedAt = DateTime.now();
  final result = await AppLauncher.call(phone);
  if (!result.success) {
    if (context.mounted) {
      AppToast.error(context, result.message ?? 'Could not start the call.');
    }
    return;
  }
  if (!track) return;

  await _waitUntilResumed();
  // The call log is written a moment after the call ends.
  await Future<void>.delayed(const Duration(milliseconds: 1500));
  final check = await _callLog.check(phone, startedAt);
  if (!context.mounted) return;
  final who = (name == null || name.isEmpty) ? 'the lead' : name;
  switch (check.outcome) {
    case CallOutcome.connected:
      final d = check.duration;
      final text = d.inMinutes > 0
          ? '${d.inMinutes}m ${d.inSeconds % 60}s'
          : '${d.inSeconds}s';
      AppToast.success(context, 'Call with $who connected · $text');
    case CallOutcome.notConnected:
      AppToast.error(context, 'Call to $who was not connected.');
    case CallOutcome.notFound:
      AppToast.error(context, 'No call to $who found in the call log.');
  }
}

/// Explains why the call log is needed, then shows the system permission popup.
Future<bool> _askForCallLog(BuildContext context) async {
  final agree = await showConfirmDialog(
    context,
    title: 'Allow call log access?',
    message:
        "After you call a lead, we check your phone's call log to see whether "
        'the call connected. Only calls to that lead are looked at.',
    confirmLabel: 'Allow',
    cancelLabel: 'Not now',
    icon: Icons.phone_in_talk_rounded,
  );
  if (!agree) return false;
  if (await _callLog.requestPermission()) return true;
  // Android no longer shows the popup: offer app settings instead.
  if (!await _callLog.canAskAgain() && context.mounted) {
    final open = await showConfirmDialog(
      context,
      title: 'Permission blocked',
      message: 'Enable "Call logs" for this app in Settings to track calls.',
      confirmLabel: 'Open settings',
      cancelLabel: 'Skip',
      icon: Icons.settings_rounded,
    );
    if (open) await _callLog.openSettings();
  }
  return false;
}

/// Completes when the app returns to the foreground (user left for the dialer).
Future<void> _waitUntilResumed() {
  final done = Completer<void>();
  late final _ResumeObserver obs;
  obs = _ResumeObserver(() {
    WidgetsBinding.instance.removeObserver(obs);
    if (!done.isCompleted) done.complete();
  });
  WidgetsBinding.instance.addObserver(obs);
  return done.future.timeout(
    const Duration(minutes: 30),
    onTimeout: () => WidgetsBinding.instance.removeObserver(obs),
  );
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this.onResume);
  final VoidCallback onResume;
  bool _left = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _left = true;
    } else if (state == AppLifecycleState.resumed && _left) {
      onResume();
    }
  }
}

Future<void> emailLead(BuildContext context, String email) async {
  final result = await AppLauncher.email(email);
  if (!result.success && context.mounted) {
    AppToast.error(context, result.message ?? 'Could not open the email app.');
  }
}

Future<void> whatsappLead(BuildContext context, String phone) async {
  final result = await AppLauncher.whatsapp(phone);
  if (!result.success && context.mounted) {
    AppToast.error(context, result.message ?? 'Could not open WhatsApp.');
  }
}

Future<void> smsLead(BuildContext context, String phone) async {
  final result = await AppLauncher.sms(phone);
  if (!result.success && context.mounted) {
    AppToast.error(
      context,
      result.message ?? 'Could not open the messaging app.',
    );
  }
}
