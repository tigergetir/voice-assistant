import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../controllers/workflow_controller.dart';

class WorkflowDiagnosticsCard extends ConsumerWidget {
  const WorkflowDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workflowControllerProvider);

    final durationStr = state.lastDurationMs > 0 ? '${state.lastDurationMs} ms' : '0 ms';
    final successRateStr = '${state.successRate.toStringAsFixed(1)}%';

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.account_tree_rounded, color: Colors.orangeAccent),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Workflow & Routine Engine',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            _buildRow(context, 'Toplam Workflow', '${state.totalWorkflows} Adet'),
            _buildRow(context, 'Son Çalıştırılan Workflow', state.lastExecutedWorkflow),
            _buildRow(context, 'Çalışma Süresi', durationStr),
            _buildRow(
              context,
              'Başarı Oranı',
              successRateStr,
              isSuccess: state.successRate >= 90.0,
            ),
            _buildRow(
              context,
              'Son Hata',
              state.lastError,
              isSuccess: state.lastError == 'Yok',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, String label, String value, {bool? isSuccess}) {
    final theme = Theme.of(context);
    final valueColor = isSuccess == true
        ? Colors.green
        : isSuccess == false
            ? Colors.red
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
