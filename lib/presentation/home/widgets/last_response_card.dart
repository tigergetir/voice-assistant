import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_card.dart';

class LastResponseCard extends StatelessWidget {
  final String responseText;
  final String? time;

  const LastResponseCard({
    super.key,
    required this.responseText,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.smart_toy_rounded,
              color: context.colors.primary,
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
                      'Son Cevap',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (time != null)
                      Text(
                        time!,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  responseText.isNotEmpty ? responseText : 'Henüz yanıt üretilmedi.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    color: responseText.isNotEmpty ? const Color(0xFFE5E5EA) : Colors.white38,
                    height: 1.3,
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
