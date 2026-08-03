import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/features/developer/data/models/developer_log_entry.dart';
import 'package:jarvis/features/developer/domain/services/export/log_exporter_service.dart';

void main() {
  group('LogExporterService Unit Tests', () {
    late LogExporterService exporter;
    late List<DeveloperLogEntry> sampleLogs;

    setUp(() {
      exporter = LogExporterService();
      sampleLogs = [
        DeveloperLogEntry(
          id: '101',
          timestamp: DateTime(2026, 7, 22, 12, 0, 0),
          module: 'VOICE_ENGINE',
          level: LogLevel.info,
          message: 'Speech recognized: "Müzik aç"',
          payload: {'confidence': 0.95},
        ),
        DeveloperLogEntry(
          id: '102',
          timestamp: DateTime(2026, 7, 22, 12, 0, 1),
          module: 'NLP_ENGINE',
          level: LogLevel.error,
          message: 'Unknown command',
          isSuccess: false,
        ),
      ];
    });

    test('1. Export to JSON produces valid JSON containing all log entries', () {
      final jsonOutput = exporter.exportLogs(sampleLogs, ExportFormat.json);
      expect(jsonOutput, contains('"logs": ['));
      expect(jsonOutput, contains('"VOICE_ENGINE"'));
      expect(jsonOutput, contains('"NLP_ENGINE"'));
      expect(jsonOutput, contains('"INFO"'));
      expect(jsonOutput, contains('"ERROR"'));
    });

    test('2. Export to TXT produces formatted text block', () {
      final txtOutput = exporter.exportLogs(sampleLogs, ExportFormat.txt);
      expect(txtOutput, contains('=== JARVIS DEVELOPER EVENT LOGS ==='));
      expect(txtOutput, contains('[VOICE_ENGINE]'));
      expect(txtOutput, contains('Speech recognized: "Müzik aç"'));
      expect(txtOutput, contains('Total Entries: 2'));
    });

    test('3. Export to CSV produces comma-separated columns', () {
      final csvOutput = exporter.exportLogs(sampleLogs, ExportFormat.csv);
      expect(csvOutput, startsWith('ID,Timestamp,Module,Level,Message,IsSuccess,Payload'));
      expect(csvOutput, contains('101,2026-07-22T12:00:00.000,VOICE_ENGINE,INFO'));
      expect(csvOutput, contains('102,2026-07-22T12:00:01.000,NLP_ENGINE,ERROR'));
    });
  });
}
