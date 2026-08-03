import 'package:flutter/material.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/media_state.dart';

class MediaDiagnosticsCard extends StatelessWidget {
  final MediaState state;

  const MediaDiagnosticsCard({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final mediaState = state.mediaState;
    final lastResult = state.lastResult;
    final isPlaying = mediaState?.isPlaying ?? false;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purpleAccent.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.music_note_rounded : Icons.pause_circle_outline_rounded,
                  size: 16,
                  color: Colors.purpleAccent,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Medya Motoru (Media Engine)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPlaying ? Colors.green.withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isPlaying ? Colors.greenAccent : Colors.amberAccent,
                    width: 1,
                  ),
                ),
                child: Text(
                  isPlaying ? 'Çalıyor' : 'Duraklatıldı',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isPlaying ? Colors.greenAccent : Colors.amberAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Metrics Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Aktif Uygulama',
                  value: mediaState?.applicationName ?? 'Yok',
                  icon: Icons.apps_rounded,
                  accentColor: Colors.purpleAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Ses Seviyesi',
                  value: '%${mediaState?.volume ?? 50}',
                  icon: Icons.volume_up_rounded,
                  accentColor: Colors.deepPurpleAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Şarkı Adı',
                  value: mediaState?.title ?? 'Yok',
                  icon: Icons.library_music_rounded,
                  accentColor: Colors.lightBlueAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Sanatçı',
                  value: mediaState?.artist ?? 'Bilinmiyor',
                  icon: Icons.person_outline_rounded,
                  accentColor: Colors.pinkAccent,
                ),
              ),
            ],
          ),

          if (lastResult != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  Icon(
                    lastResult.success ? Icons.check_circle_outline : Icons.error_outline_rounded,
                    size: 16,
                    color: lastResult.success ? Colors.purpleAccent : Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lastResult.responseMessage,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: lastResult.success ? Colors.white : Colors.redAccent,
                          ),
                        ),
                        Text(
                          'Süre: ${lastResult.executionTime.inMilliseconds}ms • Durum: ${lastResult.status}',
                          style: const TextStyle(fontSize: 10, color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accentColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 10, color: Colors.white38),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
