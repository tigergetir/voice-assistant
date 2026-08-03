import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/wake_word/models/wake_word_state_model.dart';
import '../../../features/wake_word/models/wake_word_status.dart';

class WakeWordCard extends StatelessWidget {
  final WakeWordStateModel state;
  final VoidCallback onStartPressed;
  final VoidCallback onStopPressed;
  final VoidCallback onSimulatePressed;

  const WakeWordCard({
    super.key,
    required this.state,
    required this.onStartPressed,
    required this.onStopPressed,
    required this.onSimulatePressed,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = state.status == WakeWordStatus.listening
        ? Colors.cyanAccent
        : state.status == WakeWordStatus.cooldown
            ? Colors.orangeAccent
            : Colors.white54;

    final lastDetectionStr = state.lastDetectionTime != null
        ? DateFormat('HH:mm:ss').format(state.lastDetectionTime!)
        : 'Henüz algılanmadı';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.record_voice_over_rounded,
                  color: statusColor,
                  size: 20,
                ),
              ),
              AppSpacing.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Wake Word Engine (Uyandırma Kelimesi)',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: Colors.white54,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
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
                            state.status.label.toUpperCase(),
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
                      'Kelime: "${state.config.wakeWord}" • Son Algılama: $lastDetectionStr',
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontSize: 13,
                        color: state.isRunning ? Colors.white : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Provider Metadata Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Sağlayıcı: ${state.providerName}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'Hassasiyet: ${(state.config.sensitivity * 100).toInt()}%',
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          AppSpacing.gapSm,

          // Action Controls Group
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Dinlemeyi Başlat',
                  icon: Icons.mic_rounded,
                  variant: AppButtonVariant.primary,
                  onPressed: state.isRunning ? null : onStartPressed,
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: AppButton(
                  text: 'Durdur',
                  icon: Icons.mic_off_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: state.isRunning ? onStopPressed : null,
                ),
              ),
              AppSpacing.gapSm,
              IconButton.filled(
                tooltip: 'Simüle Algılama Tetikle',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.cyan.withValues(alpha: 0.2),
                  foregroundColor: Colors.cyanAccent,
                ),
                icon: const Icon(Icons.bolt_rounded, size: 20),
                onPressed: state.isRunning ? onSimulatePressed : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
