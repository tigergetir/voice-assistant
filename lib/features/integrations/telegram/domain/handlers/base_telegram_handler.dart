import '../entities/telegram_result.dart';

abstract class BaseTelegramHandler {
  String get name;
  Future<TelegramResult> execute(Map<String, dynamic> params);
}
