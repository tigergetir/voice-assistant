import 'package:flutter/material.dart';
import '../theme/tokens/app_spacing.dart';
import '../utils/extensions/context_extensions.dart';
import 'app_button.dart';

class AppSuccessView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onContinue;
  final String? buttonText;

  const AppSuccessView({
    super.key,
    required this.title,
    required this.message,
    this.onContinue,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingLg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: AppSpacing.paddingMd,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 64,
                color: Colors.greenAccent,
              ),
            ),
            AppSpacing.gapMd,
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineMedium,
            ),
            AppSpacing.gapSm,
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium,
            ),
            if (onContinue != null) ...[
              AppSpacing.gapXl,
              SizedBox(
                width: 180,
                child: AppButton(
                  text: buttonText ?? 'Devam Et',
                  onPressed: onContinue,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
