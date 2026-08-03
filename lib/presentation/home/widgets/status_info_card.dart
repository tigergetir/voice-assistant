import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_card.dart';

class StatusInfoCard extends StatelessWidget {
  final bool isListening;
  final String statusText;

  const StatusInfoCard({
    super.key,
    required this.isListening,
    this.statusText = 'Boşta • Komut Bekleniyor',
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isListening
        ? const Color(0xFFFF3B30)
        : context.colors.primary;

    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isListening ? Icons.hearing_rounded : Icons.radio_button_checked_rounded,
              color: statusColor,
              size: 20,
            ),
          ),
          AppSpacing.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dinleme Durumu',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  isListening ? 'Sizi Dinliyor...' : statusText,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isListening ? statusColor : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
