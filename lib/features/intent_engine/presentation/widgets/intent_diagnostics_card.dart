import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/intent_controller.dart';

class IntentDiagnosticsCard extends ConsumerWidget {
  const IntentDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(intentControllerProvider);
    final lastIntent = state.lastIntentResult;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.alt_route, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Intent Intelligence Engine',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            _buildStatRow(context, 'Toplam Intent', '${state.totalIntents}'),
            _buildStatRow(context, 'Başarılı Intent', '${state.successfulIntents}'),
            _buildStatRow(context, 'Fallback Sayısı', '${state.fallbackCount}'),
            _buildStatRow(
              context,
              'Son Intent',
              lastIntent != null
                  ? '${lastIntent.intentType.label} (${lastIntent.priorityUsed.label})'
                  : 'Henüz yok',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }
}
