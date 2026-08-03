import 'package:flutter/material.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_spacing.dart';
import '../../../core/utils/extensions/context_extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/background/models/background_service_model.dart';

class BackgroundServiceCard extends StatelessWidget {
  final BackgroundServiceModel model;
  final VoidCallback onStartPressed;
  final VoidCallback onStopPressed;
  final VoidCallback onBatteryOptimizationPressed;

  const BackgroundServiceCard({
    super.key,
    required this.model,
    required this.onStartPressed,
    required this.onStopPressed,
    required this.onBatteryOptimizationPressed,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = model.isRunning ? Colors.greenAccent : Colors.white54;

    final uptimeString = model.isRunning
        ? '${model.uptime.inMinutes} dk ${model.uptime.inSeconds % 60} sn'
        : '0 dk 0 sn';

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
                  model.isRunning ? Icons.shield_rounded : Icons.shield_outlined,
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
                            'Foreground Servis (Arka Plan)',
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
                            model.status.label.toUpperCase(),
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
                      model.isRunning
                          ? 'JARVIS arka planda aktif • Süre: $uptimeString'
                          : 'Arka plan servisi durdurulmuş durumda.',
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontSize: 13,
                        color: model.isRunning ? Colors.white : Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapSm,

          // Battery Optimization Warning Banner
          if (!model.batteryOptimizationIgnored)
            InkWell(
              onTap: onBatteryOptimizationPressed,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.battery_alert_rounded, color: Colors.orangeAccent, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kesintisiz çalışma için pil optimizasyonunu kontrol edin.',
                        style: TextStyle(color: Colors.orangeAccent, fontSize: 11),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: Colors.orangeAccent, size: 16),
                  ],
                ),
              ),
            ),

          AppSpacing.gapSm,

          // Action Buttons: Start / Stop
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Servisi Başlat',
                  icon: Icons.play_arrow_rounded,
                  variant: AppButtonVariant.primary,
                  isLoading: model.status.code == 'STARTING',
                  onPressed: model.isRunning ? null : onStartPressed,
                ),
              ),
              AppSpacing.gapSm,
              Expanded(
                child: AppButton(
                  text: 'Servisi Durdur',
                  icon: Icons.stop_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: model.isRunning ? onStopPressed : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
