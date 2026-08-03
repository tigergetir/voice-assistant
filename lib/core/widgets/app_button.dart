import 'package:flutter/material.dart';
import '../theme/tokens/app_durations.dart';
import '../theme/tokens/app_radius.dart';
import '../theme/tokens/app_spacing.dart';

enum AppButtonVariant {
  primary,
  secondary,
  outlined,
  text,
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;
  final double? width;
  final double borderRadius;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.height = 48.0,
    this.width,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget childWidget = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: variant == AppButtonVariant.primary
                    ? Colors.white
                    : theme.colorScheme.primary,
              ),
            )
          : Row(
              key: const ValueKey('content'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  AppSpacing.gapSm,
                ],
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );

    switch (variant) {
      case AppButtonVariant.primary:
        return SizedBox(
          height: height,
          width: width ?? double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? theme.colorScheme.primary,
              foregroundColor: textColor ?? Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            onPressed: isLoading ? null : onPressed,
            child: childWidget,
          ),
        );

      case AppButtonVariant.secondary:
        return SizedBox(
          height: height,
          width: width ?? double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? theme.colorScheme.surface,
              foregroundColor: textColor ?? theme.colorScheme.onSurface,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            onPressed: isLoading ? null : onPressed,
            child: childWidget,
          ),
        );

      case AppButtonVariant.outlined:
        return SizedBox(
          height: height,
          width: width ?? double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: textColor ?? theme.colorScheme.primary,
              side: BorderSide(
                color: backgroundColor ?? theme.colorScheme.primary,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            onPressed: isLoading ? null : onPressed,
            child: childWidget,
          ),
        );

      case AppButtonVariant.text:
        return SizedBox(
          height: height,
          width: width,
          child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: textColor ?? theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            onPressed: isLoading ? null : onPressed,
            child: childWidget,
          ),
        );
    }
  }
}
