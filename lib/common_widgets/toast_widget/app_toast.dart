import 'package:flutter/material.dart';
import 'package:cms/utils/components/color/app_color.dart';

/// Floating SnackBar toast (success = green, error = red).
class AppToast {
  AppToast._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (!context.mounted || message.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? AppColorData.danger : AppColorData.success,
          duration: const Duration(seconds: 3),
          margin: const EdgeInsets.all(16),
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message);
  static void error(BuildContext context, String message) =>
      show(context, message, isError: true);
}
