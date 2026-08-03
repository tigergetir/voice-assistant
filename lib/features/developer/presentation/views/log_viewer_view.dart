import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jarvis/core/theme/tokens/app_spacing.dart';
import 'package:jarvis/core/widgets/app_card.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import '../../domain/services/export/log_exporter_service.dart';
import '../controllers/developer_controller.dart';

class LogViewerView extends ConsumerStatefulWidget {
  const LogViewerView({super.key});

  @override
  ConsumerState<LogViewerView> createState() => _LogViewerViewState();
}

class _LogViewerViewState extends ConsumerState<LogViewerView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(developerControllerProvider);
    final controller = ref.read(developerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Log Viewer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => controller.clearLogs(),
            tooltip: 'Logları Temizle',
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => _showExportDialog(context, controller),
            tooltip: 'Dışa Aktar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search Header
          Padding(
            padding: AppSpacing.paddingMd,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Loglarda ara (modül, mesaj)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              controller.setSearchQuery('');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (val) => controller.setSearchQuery(val),
                ),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Tümü'),
                        selected: state.selectedLevelFilter == null,
                        onSelected: (_) => controller.setLevelFilter(null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('INFO'),
                        selected: state.selectedLevelFilter == LogLevel.info,
                        onSelected: (_) => controller.setLevelFilter(LogLevel.info),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('WARNING'),
                        selected: state.selectedLevelFilter == LogLevel.warning,
                        onSelected: (_) => controller.setLevelFilter(LogLevel.warning),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('ERROR'),
                        selected: state.selectedLevelFilter == LogLevel.error,
                        onSelected: (_) => controller.setLevelFilter(LogLevel.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Log Entries List
          Expanded(
            child: state.logs.isEmpty
                ? const Center(child: Text('Kayıtlı log bulunamadı.'))
                : ListView.builder(
                    padding: AppSpacing.paddingMd,
                    itemCount: state.logs.length,
                    itemBuilder: (context, index) {
                      final log = state.logs[state.logs.length - 1 - index];
                      return _buildLogTile(context, log);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTile(BuildContext context, DeveloperLogEntry log) {
    Color levelColor;
    switch (log.level) {
      case LogLevel.error:
        levelColor = Colors.red;
        break;
      case LogLevel.warning:
        levelColor = Colors.orange;
        break;
      case LogLevel.info:
      case LogLevel.debug:
        levelColor = Colors.blue;
        break;
    }

    final timeStr =
        '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: levelColor.withOpacity(0.2),
                          border: Border.all(color: levelColor),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          log.level.name.toUpperCase(),
                          style: TextStyle(color: levelColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(log.module, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Text(timeStr, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 4),
              Text(log.message, style: Theme.of(context).textTheme.bodyMedium),
              if (log.payload != null && log.payload!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Payload: ${log.payload}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context, DeveloperController controller) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Logları Dışa Aktar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('JSON Formatı'),
                onTap: () {
                  Navigator.pop(ctx);
                  final content = controller.exportLogs(ExportFormat.json);
                  _showExportResultModal(context, 'JSON Log Export', content);
                },
              ),
              ListTile(
                leading: const Icon(Icons.text_snippet),
                title: const Text('TXT Formatı'),
                onTap: () {
                  Navigator.pop(ctx);
                  final content = controller.exportLogs(ExportFormat.txt);
                  _showExportResultModal(context, 'TXT Log Export', content);
                },
              ),
              ListTile(
                leading: const Icon(Icons.table_chart),
                title: const Text('CSV Formatı'),
                onTap: () {
                  Navigator.pop(ctx);
                  final content = controller.exportLogs(ExportFormat.csv);
                  _showExportResultModal(context, 'CSV Log Export', content);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showExportResultModal(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: AppSpacing.paddingLg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    content,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
