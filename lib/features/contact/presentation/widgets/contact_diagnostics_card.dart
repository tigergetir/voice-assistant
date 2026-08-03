import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../controllers/contact_state.dart';

class ContactDiagnosticsCard extends StatelessWidget {
  final ContactState state;
  final VoidCallback onRefreshCache;
  final Function(String query)? onSearchTest;

  const ContactDiagnosticsCard({
    super.key,
    required this.state,
    required this.onRefreshCache,
    this.onSearchTest,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('HH:mm:ss');
    final cacheTimeStr = state.lastCachedAt != null
        ? dateFormat.format(state.lastCachedAt!)
        : 'Bilinmiyor';

    final lastResult = state.lastSearchResult;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: const Color(0xFF141419),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.cyan.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.05),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.contacts_rounded,
                      size: 16,
                      color: Colors.cyanAccent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Rehber Motoru (Contact Engine)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.cyanAccent),
                tooltip: 'Cache Yenile',
                onPressed: onRefreshCache,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Diagnostic Metrics Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Toplam Kişi',
                  value: '${state.totalContacts}',
                  icon: Icons.people_outline,
                  accentColor: Colors.cyanAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Cache Durumu',
                  value: state.isCached ? 'Aktif ($cacheTimeStr)' : 'Boş',
                  icon: Icons.cached_rounded,
                  accentColor: state.isCached ? Colors.greenAccent : Colors.orangeAccent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'Favoriler',
                  value: '${state.favorites.length} kişi',
                  icon: Icons.star_border_rounded,
                  accentColor: Colors.amberAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'Özel Alias',
                  value: '${state.aliases.length} tanım',
                  icon: Icons.label_outlined,
                  accentColor: Colors.purpleAccent,
                ),
              ),
            ],
          ),

          if (lastResult != null || state.lastSearchQuery != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white10, height: 1),
            const SizedBox(height: 8),

            // Last Search Details
            Row(
              children: [
                const Icon(Icons.search_rounded, size: 14, color: Colors.white54),
                const SizedBox(width: 6),
                Text(
                  'Son Arama: "${state.lastSearchQuery ?? ''}"',
                  style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),

            if (lastResult != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lastResult.contact != null
                                ? 'Bulunan: ${lastResult.contact!.displayName}'
                                : 'Sonuç: Kişi Bulunamadı',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: lastResult.contact != null ? Colors.white : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Durum: ${lastResult.status.label} • Süre: ${lastResult.searchTime.inMilliseconds}ms',
                            style: const TextStyle(fontSize: 10, color: Colors.white38),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '%${(lastResult.matchScore * 100).toStringAsFixed(0)} Eşleşme',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyanAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
                    fontSize: 12,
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
