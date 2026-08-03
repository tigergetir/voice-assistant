import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/action/entities/action_result_entity.dart';

class ActionInfoCard extends StatelessWidget {
  final ActionResultEntity? actionResult;

  const ActionInfoCard({
    super.key,
    required this.actionResult,
  });

  @override
  Widget build(BuildContext context) {
    final hasResult = actionResult != null;
    final isSuccess = actionResult?.success == true;
    final statusColor = !hasResult
        ? Colors.white38
        : (isSuccess ? Colors.greenAccent : Colors.orangeAccent);

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSuccess ? Icons.bolt_rounded : Icons.terminal_rounded,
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
                      'Son Eylem (Action Engine)',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (hasResult)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppRadius.circular),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${actionResult!.handlerName} • ${actionResult!.executionTime.inMilliseconds}ms',
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hasResult ? actionResult!.message : 'Henüz eylem çalıştırılmadı.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontSize: 13,
                    color: hasResult ? Colors.white : Colors.white38,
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
