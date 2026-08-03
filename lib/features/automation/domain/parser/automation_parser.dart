import '../entities/automation_query_payload.dart';

abstract final class AutomationParser {
  /// Parses raw command string into AutomationQueryPayload
  static AutomationQueryPayload parse(String rawCommand) {
    if (rawCommand.trim().isEmpty) {
      return const AutomationQueryPayload(actionType: AutomationActionTypeIntent.unknown);
    }

    final text = rawCommand.replaceAll('’', "'").replaceAll(RegExp(r'[.!?]+$'), '').trim();
    final lower = text.toLowerCase();

    // Stop execution command
    if (lower.contains('otomasyonu durdur') || lower.contains('makroyu durdur') || lower.contains('otomasyonu iptal et')) {
      return const AutomationQueryPayload(actionType: AutomationActionTypeIntent.stopRunning);
    }

    // List automations
    if (lower.contains('otomasyonları listele') || lower.contains('otomasyonları göster') || lower.contains('makroları göster')) {
      return const AutomationQueryPayload(actionType: AutomationActionTypeIntent.listAll);
    }

    // Preset Macro Matching
    if (lower.contains('oyun modu') || lower.contains('oyun modunu')) {
      return const AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: 'Oyun Modu',
      );
    }
    if (lower.contains('ev modu') || lower.contains('ev modunu')) {
      return const AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: 'Ev Modu',
      );
    }
    if (lower.contains('toplantı modu') || lower.contains('toplantı modunu')) {
      return const AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: 'Toplantı Modu',
      );
    }
    if (lower.contains('uyku modu') || lower.contains('uyku modunu')) {
      return const AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: 'Uyku Modu',
      );
    }
    if (lower.contains('sürüş modu') || lower.contains('sürüş modunu') || lower.contains('araba modu')) {
      return const AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: 'Sürüş Modu',
      );
    }

    // Generic "Modu çalıştır / başlat"
    final modeMatch = RegExp(r'([a-zA-ZçğıöşüÇĞİÖŞÜ]+)\s+modu(?:nu)?\s+(?:çalıştır|başlat|aç|etkinleştir)').firstMatch(lower);
    if (modeMatch != null) {
      final name = modeMatch.group(1)!;
      return AutomationQueryPayload(
        actionType: AutomationActionTypeIntent.runByName,
        macroName: name,
      );
    }

    return const AutomationQueryPayload(actionType: AutomationActionTypeIntent.unknown);
  }
}
