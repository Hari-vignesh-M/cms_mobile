import 'package:flutter/material.dart';
import 'package:cms/ui/meta_lead/meta_lead_shell.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

enum ToastKind { success, error, info }

/// Floating toast: a dark rounded card with a coloured icon, sitting above
/// the bottom navigation bar.
class AppToast {
  AppToast._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    ToastKind? kind,
  }) {
    if (!context.mounted || message.isEmpty) return;
    final k = kind ?? (isError ? ToastKind.error : ToastKind.success);
    final inShell =
        (context.widget is MetaLeadShell ||
            context.findAncestorWidgetOfExactType<MetaLeadShell>() != null) &&
        MediaQuery.sizeOf(context).width < MetaLeadShell.sidebarBreakpoint;
    final (Color color, IconData icon) = switch (k) {
      ToastKind.success => (AppColorData.success, Icons.check_rounded),
      ToastKind.error => (AppColorData.danger, Icons.priority_high_rounded),
      ToastKind.info => (AppColorData.accent, Icons.info_outline_rounded),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColorData.textPrimary,
          elevation: 6,
          duration: Duration(seconds: k == ToastKind.error ? 4 : 3),
          // Inside the app frame, sit above the bottom tab bar.
          margin: EdgeInsets.fromLTRB(16, 0, 16, inShell ? 120 : 16),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: AppTextTheme.style(
                    size: 14,
                    weight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message);
  static void error(BuildContext context, String message) =>
      show(context, message, isError: true);
  static void info(BuildContext context, String message) =>
      show(context, message, kind: ToastKind.info);
}
