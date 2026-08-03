import '../../entities/command_entity.dart';
import '../../entities/command_intent.dart';

abstract class BaseCommand {
  final CommandEntity entity;

  BaseCommand(this.entity);

  String get id => entity.id;
  String get name => entity.name;
  CommandIntent get intent => entity.intent;

  /// Calculates a confidence match score (0.0 to 1.0) for normalized input text.
  double calculateMatchScore(String normalizedInput);

  /// Extracts dynamic parameters (e.g. app name, contact name, action mode).
  Map<String, dynamic> extractParameters(String normalizedInput);
}
