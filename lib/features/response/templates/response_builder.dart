import 'package:intl/intl.dart';

abstract final class ResponseBuilder {
  static String buildResponse({
    required String template,
    required Map<String, dynamic> parameters,
  }) {
    String result = template;
    final now = DateTime.now();

    final query = parameters['query']?.toString() ?? parameters['target']?.toString();
    final appName = parameters['app']?.toString() ?? 'Spotify';

    // If query exists and template is generic OPEN_APP, customize response
    if (query != null && query.isNotEmpty && result.contains('{application}')) {
      return '$appName üzerinden "$query" sizin için açılıyor ve çalınıyor.';
    }

    // 1. {time} placeholder
    if (result.contains('{time}')) {
      final timeStr = DateFormat('HH:mm').format(now);
      result = result.replaceAll('{time}', timeStr);
    }

    // 2. {date} placeholder
    if (result.contains('{date}')) {
      String dateStr;
      try {
        dateStr = DateFormat('dd MMMM yyyy EEEE', 'tr_TR').format(now);
      } catch (_) {
        dateStr = DateFormat('dd.MM.yyyy').format(now);
      }
      result = result.replaceAll('{date}', dateStr);
    }

    // 3. {application} placeholder
    if (result.contains('{application}')) {
      result = result.replaceAll('{application}', appName);
    }

    // 4. {query} placeholder
    if (result.contains('{query}')) {
      result = result.replaceAll('{query}', query ?? 'müzik');
    }

    // 5. {contact} placeholder
    if (result.contains('{contact}')) {
      final contactName = parameters['contact']?.toString() ?? 'Kişi';
      result = result.replaceAll('{contact}', contactName);
    }

    // 6. {weather} placeholder
    if (result.contains('{weather}')) {
      result = result.replaceAll('{weather}', 'Parçalı Bulutlu, 24 derece');
    }

    return result;
  }
}
