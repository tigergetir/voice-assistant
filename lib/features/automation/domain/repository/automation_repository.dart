import '../entities/automation_entity.dart';

abstract class AutomationRepository {
  Future<List<AutomationEntity>> getAllAutomations();
  Future<AutomationEntity?> getAutomationById(String id);
  Future<AutomationEntity?> getAutomationByName(String name);
  Future<void> saveAutomation(AutomationEntity automation);
  Future<void> deleteAutomation(String id);
  Future<void> updateExecutionMetrics(String id);
}
