import 'package:flutter/material.dart';
import 'package:cms/common_widgets/toast_widget/app_toast.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';

/// Opens the device dialer with `tel:`. Only reports a problem: if the dialer
/// opens, that *is* the confirmation – no fake "calling…" message.
Future<void> callLead(BuildContext context, String phone) async {
  final result = await AppLauncher.call(phone);
  if (!result.success && context.mounted) {
    AppToast.error(context, result.message ?? 'Could not start the call.');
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
