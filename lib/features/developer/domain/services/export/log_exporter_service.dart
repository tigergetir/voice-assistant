import 'dart:convert';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';

enum ExportFormat { json, txt, csv }

class LogExporterService {
  String exportLogs(List<DeveloperLogEntry> logs, ExportFormat format) {
    switch (format) {
      case ExportFormat.json:
        return _exportToJson(logs);
      case ExportFormat.txt:
        return _exportToTxt(logs);
      case ExportFormat.csv:
        return _exportToCsv(logs);
    }
  }

  String _exportToJson(List<DeveloperLogEntry> logs) {
    final list = logs.map((e) => e.toJson()).toList();
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert({'logs': list, 'exportedAt': DateTime.now().toIso8601String()});
  }

  String _exportToTxt(List<DeveloperLogEntry> logs) {
    final sb = StringBuffer();
    sb.writeln('=== JARVIS DEVELOPER EVENT LOGS ===');
    sb.writeln('Exported At: ${DateTime.now().toIso8601String()}');
    sb.writeln('Total Entries: ${logs.length}');
    sb.writeln('=====================================\n');

    for (final log in logs) {
      sb.writeln('[${log.timestamp.toIso8601String()}] [${log.level.name.toUpperCase()}] [${log.module}]');
      sb.writeln('Message: ${log.message}');
      if (log.payload != null && log.payload!.isNotEmpty) {
        sb.writeln('Payload: ${jsonEncode(log.payload)}');
      }
      sb.writeln('--------------------------------------------------');
    }

    return sb.toString();
  }

  String _exportToCsv(List<DeveloperLogEntry> logs) {
    final sb = StringBuffer();
    sb.writeln('ID,Timestamp,Module,Level,Message,IsSuccess,Payload');

    for (final log in logs) {
      final safeMessage = '"${log.message.replaceAll('"', '""')}"';
      final safePayload = log.payload != null ? '"${jsonEncode(log.payload).replaceAll('"', '""')}"' : '""';
      sb.writeln('${log.id},${log.timestamp.toIso8601String()},${log.module},${log.level.name.toUpperCase()},$safeMessage,${log.isSuccess},$safePayload');
    }

    return sb.toString();
  }
}
