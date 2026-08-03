import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../controllers/nlp_controller.dart';

class NlpDiagnosticsCard extends ConsumerWidget {
  const NlpDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nlpControllerProvider);

    final confidenceStr = '${(state.confidence * 100).toStringAsFixed(0)}% (${state.confidence.toStringAsFixed(2)})';
    final durationStr = '${state.durationMs} ms';

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Colors.tealAccent),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Rule-Based NLP Engine',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            _buildRow(context, 'Son Intent', state.lastIntent),
            _buildRow(
              context,
              'Confidence',
              confidenceStr,
              isSuccess: state.confidence >= 0.70,
            ),
            _buildRow(context, 'Normalize Edilmiş Komut', state.normalizedCommand),
            _buildRow(context, 'İşlem Süresi', durationStr),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value, {bool? isSuccess}) {
    final theme = Theme.of(context);
    final valueColor = isSuccess == true
        ? Colors.teal
        : isSuccess == false
            ? Colors.orange
            : theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: valueColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
