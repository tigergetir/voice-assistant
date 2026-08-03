import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../presentation/controllers/voice_experience_controller.dart';

class VoiceExperienceDiagnosticsCard extends ConsumerWidget {
  const VoiceExperienceDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(voiceExperienceControllerProvider);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.record_voice_over, color: Colors.blue),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Voice Experience Engine',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                _buildStatusBadge(
                  state.isListening ? 'ACTIVE' : 'IDLE',
                  state.isListening ? Colors.green : Colors.grey,
                ),
              ],
            ),
            const Divider(),
            _buildMetricRow(
              context,
              'Dinleme Durumu',
              state.isListening
                  ? (state.isContinuous ? 'Sürekli Dinliyor' : 'Dinliyor')
                  : 'Kapalı',
              state.isListening ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Son Algılanan Komut',
              state.lastCommand.isNotEmpty ? state.lastCommand : 'Henüz komut algılanmadı',
              Colors.blue,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Mikrofon Durumu',
              state.isListening ? 'Mikrofon Açık' : 'Hazır',
              state.isListening ? Colors.orange : Colors.green,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'TTS Durumu',
              state.ttsStatus,
              state.ttsStatus == 'Konuşuyor' ? Colors.purple : Colors.grey,
            ),
            const SizedBox(height: 6),
            _buildMetricRow(
              context,
              'Accessibility Durumu',
              state.isAccessibilityEnabled ? 'Etkin' : 'Devre Dışı',
              state.isAccessibilityEnabled ? Colors.green : Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    Color statusColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
