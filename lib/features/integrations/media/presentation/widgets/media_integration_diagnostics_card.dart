import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import '../controllers/media_integration_controller.dart';

class MediaIntegrationDiagnosticsCard extends ConsumerWidget {
  const MediaIntegrationDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediaIntegrationControllerProvider);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.music_note, color: Colors.deepPurpleAccent),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Media Integration Engine',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            _buildRow(context, 'Varsayılan Medya Uygulaması', state.defaultApp.applicationName),
            _buildRow(
              context,
              'Aktif Medya Uygulaması',
              state.activeApp?.applicationName ?? 'Seçilmedi',
            ),
            _buildRow(
              context,
              'Son Açılan Medya Uygulaması',
              state.lastOpenedApp?.applicationName ?? 'Yok',
            ),
            _buildRow(
              context,
              'Oynatma Durumu',
              state.playbackState,
              isSuccess: state.playbackState == 'PLAYING',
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
