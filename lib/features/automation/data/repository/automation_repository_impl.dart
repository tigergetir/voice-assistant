import '../../domain/entities/automation_action_type.dart';
import '../../domain/entities/automation_entity.dart';
import '../../domain/entities/automation_step_entity.dart';
import '../../domain/entities/automation_trigger_type.dart';
import '../../domain/repository/automation_repository.dart';
import '../../../../core/utils/logger/app_logger.dart';

class AutomationRepositoryImpl implements AutomationRepository {
  final Map<String, AutomationEntity> _automations = {};

  AutomationRepositoryImpl() {
    _loadPresetAutomations();
  }

  void _loadPresetAutomations() {
    final now = DateTime.now();

    final presets = [
      AutomationEntity(
        id: 'macro_game',
        name: 'Oyun Modu',
        description: 'Ses düzeyini %80 yapar, feneri kapatır ve oyunu başlatır.',
        enabled: true,
        triggerType: AutomationTriggerType.voiceCommand,
        createdAt: now,
        updatedAt: now,
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 80 yap'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.flashlight,
            parameters: {'command': 'Feneri kapat'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 3,
            action: AutomationActionType.appOpen,
            parameters: {'appName': 'PUBG Mobile'},
            continueOnError: true,
          ),
        ],
      ),
      AutomationEntity(
        id: 'macro_meeting',
        name: 'Toplantı Modu',
        description: 'Sesi sessize alır ve bildirimleri okur.',
        enabled: true,
        triggerType: AutomationTriggerType.voiceCommand,
        createdAt: now,
        updatedAt: now,
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 0 yap'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.notificationRead,
            parameters: {'command': 'Son bildirimi oku'},
            continueOnError: true,
          ),
        ],
      ),
      AutomationEntity(
        id: 'macro_home',
        name: 'Ev Modu',
        description: 'Sesi %50 yapar, Spotify oynatır ve indirilenleri listeler.',
        enabled: true,
        triggerType: AutomationTriggerType.voiceCommand,
        createdAt: now,
        updatedAt: now,
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 50 yap'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.appOpen,
            parameters: {'appName': 'Spotify'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 3,
            action: AutomationActionType.fileOpen,
            parameters: {'command': 'İndirilenleri aç'},
            continueOnError: true,
          ),
        ],
      ),
      AutomationEntity(
        id: 'macro_sleep',
        name: 'Uyku Modu',
        description: 'Sesi sessize alır, feneri kapatır ve 07:00 alarmı kurar.',
        enabled: true,
        triggerType: AutomationTriggerType.voiceCommand,
        createdAt: now,
        updatedAt: now,
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 0 yap'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.flashlight,
            parameters: {'command': 'Feneri kapat'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 3,
            action: AutomationActionType.alarmCreate,
            parameters: {'command': 'Sabah 07:00 alarm kur'},
            continueOnError: true,
          ),
        ],
      ),
      AutomationEntity(
        id: 'macro_drive',
        name: 'Sürüş Modu',
        description: 'Sesi %100 yapar, bluetooth ayarlarını açar ve haritayı başlatır.',
        enabled: true,
        triggerType: AutomationTriggerType.voiceCommand,
        createdAt: now,
        updatedAt: now,
        steps: const [
          AutomationStepEntity(
            order: 1,
            action: AutomationActionType.mediaVolume,
            parameters: {'command': 'Sesi yüzde 100 yap'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 2,
            action: AutomationActionType.openBrowser,
            parameters: {'command': 'Bluetooth ayarlarını aç'},
            continueOnError: true,
          ),
          AutomationStepEntity(
            order: 3,
            action: AutomationActionType.appOpen,
            parameters: {'appName': 'Google Maps'},
            continueOnError: true,
          ),
        ],
      ),
    ];

    for (final p in presets) {
      _automations[p.id] = p;
    }
  }

  @override
  Future<List<AutomationEntity>> getAllAutomations() async {
    return List.unmodifiable(_automations.values.toList());
  }

  @override
  Future<AutomationEntity?> getAutomationById(String id) async {
    return _automations[id];
  }

  @override
  Future<AutomationEntity?> getAutomationByName(String name) async {
    final lower = name.toLowerCase();
    return _automations.values.firstWhere(
      (a) => a.name.toLowerCase() == lower || a.name.toLowerCase().contains(lower),
      orElse: () => _automations.values.first,
    );
  }

  @override
  Future<void> saveAutomation(AutomationEntity automation) async {
    _automations[automation.id] = automation;
    AppLogger.info('Saved Automation: "${automation.name}" (${automation.steps.length} steps)');
  }

  @override
  Future<void> deleteAutomation(String id) async {
    _automations.remove(id);
    AppLogger.info('Deleted Automation: ID=$id');
  }

  @override
  Future<void> updateExecutionMetrics(String id) async {
    final existing = _automations[id];
    if (existing != null) {
      _automations[id] = existing.copyWith(
        lastExecuted: DateTime.now(),
        executionCount: existing.executionCount + 1,
        updatedAt: DateTime.now(),
      );
      AppLogger.info('Automation Execution Metrics Updated: ID=$id, Count=${existing.executionCount + 1}');
    }
  }
}
