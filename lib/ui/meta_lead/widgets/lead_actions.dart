import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/common_widgets/widgets/common_confirm_dialog.dart';
import 'package:cms/viewModel/base_view_model/base_view_model.dart';
import 'package:cms/viewModel/meta_lead_view_model/lead_contact_viewmodel.dart';

// View-side helpers for contacting a lead. The work happens in
// [LeadContactViewModel]; these only show permission dialogs and toasts.

/// Opens the dialer and, with the user's permission, reports afterwards
/// whether the call connected.
Future<void> callLead(
  BuildContext context,
  String phone, {
  String? name,
}) async {
  final vm = context.read<LeadContactViewModel>();
  var track = await vm.hasCallLogPermission();
  if (!track && vm.callTrackingSupported && context.mounted) {
    track = await _askForCallLog(context, vm);
  }
  final result = await vm.call(phone, track: track, name: name);
  if (context.mounted && result.message.isNotEmpty) {
    AppToast.show(context, result.message, isError: result.isError);
  }
}

bool _askedThisRun = false;

/// Asks for call-log access once per app run, when the app opens (Android
/// only, and only if it isn't granted yet). Calling a lead asks again if the
/// user said "Not now".
Future<void> promptCallLogPermission(BuildContext context) async {
  if (_askedThisRun) return;
  _askedThisRun = true;
  final vm = context.read<LeadContactViewModel>();
  if (!vm.callTrackingSupported || await vm.hasCallLogPermission()) return;
  if (!context.mounted) return;
  await _askForCallLog(context, vm);
}

/// Explains why the call log is needed, then shows the system permission popup.
Future<bool> _askForCallLog(
  BuildContext context,
  LeadContactViewModel vm,
) async {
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
  if (await vm.requestCallLogPermission()) return true;
  // Android no longer shows the popup: offer app settings instead.
  if (!await vm.canAskCallLogAgain() && context.mounted) {
    final open = await showConfirmDialog(
      context,
      title: 'Permission blocked',
      message: 'Enable "Call logs" for this app in Settings to track calls.',
      confirmLabel: 'Open settings',
      cancelLabel: 'Skip',
      icon: Icons.settings_rounded,
    );
    if (open) await vm.openAppSettings();
  }
  return false;
}

Future<void> _report(BuildContext context, Future<ActionResult> action) async {
  final r = await action;
  if (!r.ok && context.mounted) AppToast.error(context, r.message);
}

Future<void> emailLead(BuildContext context, String email) =>
    _report(context, context.read<LeadContactViewModel>().email(email));

Future<void> whatsappLead(BuildContext context, String phone) =>
    _report(context, context.read<LeadContactViewModel>().whatsapp(phone));

Future<void> smsLead(BuildContext context, String phone) =>
    _report(context, context.read<LeadContactViewModel>().sms(phone));

Future<void> openLeadLocation(BuildContext context, String place) =>
    _report(context, context.read<LeadContactViewModel>().openMap(place));
