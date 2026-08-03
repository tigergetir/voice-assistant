import 'package:flutter/material.dart';
import '../theme/tokens/app_radius.dart';
import '../theme/tokens/app_spacing.dart';
import '../utils/extensions/context_extensions.dart';
import 'app_button.dart';

abstract final class AppDialog {
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    VoidCallback? onConfirm,
    IconData icon = Icons.info_outline_rounded,
    Color? iconColor,
  }) {
    return showDialog<T>(
      context: context,
      builder: (ctx) {
        final icClr = iconColor ?? ctx.colors.primary;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          backgroundColor: ctx.colors.surface,
          surfaceTintColor: Colors.transparent,
          contentPadding: AppSpacing.paddingLg,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: icClr.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: icClr),
              ),
              AppSpacing.gapMd,
              Text(
                title,
                textAlign: TextAlign.center,
                style: ctx.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              AppSpacing.gapSm,
              Text(
                message,
                textAlign: TextAlign.center,
                style: ctx.textTheme.bodyMedium,
              ),
              AppSpacing.gapLg,
              Row(
                children: [
                  if (cancelText != null) ...[
                    Expanded(
                      child: AppButton(
                        text: cancelText,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => Navigator.of(ctx).pop(false),
                      ),
                    ),
                    AppSpacing.gapSm,
                  ],
                  Expanded(
                    child: AppButton(
                      text: confirmText ?? 'Tamam',
                      onPressed: () {
                        Navigator.of(ctx).pop(true);
                        if (onConfirm != null) onConfirm();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
