import 'package:flutter/material.dart';
import '../../theme/tokens/app_radius.dart';
import '../../theme/tokens/app_spacing.dart';
import '../extensions/context_extensions.dart';

enum SnackBarType { success, error, info, warning }

abstract final class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    Color bgColor;
    IconData icon;

    switch (type) {
      case SnackBarType.success:
        bgColor = const Color(0xFF34C759);
        icon = Icons.check_circle_rounded;
        break;
      case SnackBarType.error:
        bgColor = const Color(0xFFFF3B30);
        icon = Icons.error_rounded;
        break;
      case SnackBarType.warning:
        bgColor = const Color(0xFFFF9500);
        icon = Icons.warning_rounded;
        break;
      case SnackBarType.info:
        bgColor = context.colors.primary;
        icon = Icons.info_rounded;
        break;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            AppSpacing.gapSm,
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: bgColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) =>
      show(context, message: message, type: SnackBarType.success);

  static void showError(BuildContext context, String message) =>
      show(context, message: message, type: SnackBarType.error);

  static void showInfo(BuildContext context, String message) =>
      show(context, message: message, type: SnackBarType.info);

  static void showWarning(BuildContext context, String message) =>
      show(context, message: message, type: SnackBarType.warning);
}
