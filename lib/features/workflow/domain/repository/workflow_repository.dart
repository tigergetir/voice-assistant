import 'package:jarvis/core/utils/logger/app_logger.dart';
import '../entities/workflow_action_type.dart';
import '../entities/workflow_trigger_type.dart';
import '../models/workflow_model.dart';
import '../models/workflow_step.dart';

class WorkflowRepository {
  final Map<String, WorkflowModel> _workflows = {};

  WorkflowRepository() {
    _initPresetWorkflows();
  }

  void _initPresetWorkflows() {
    final now = DateTime.now();

    // 1. İşe Gidiyorum (Work Routine)
    addWorkflow(WorkflowModel(
      id: 'wf_work',
      name: 'İşe Gidiyorum',
      description: 'Haritaları açar, iş navigasyonunu başlatır ve Spotify müziği hazırlar.',
      trigger: WorkflowTriggerType.voiceCommand,
      createdAt: now,
      updatedAt: now,
      steps: const [
        WorkflowStep(
          order: 1,
          actionType: WorkflowActionType.launchApp,
          target: 'com.google.android.apps.maps',
          parameters: {'appName': 'Google Maps'},
        ),
        WorkflowStep(
          order: 2,
          actionType: WorkflowActionType.navigation,
          target: 'İş',
          parameters: {'destination': 'İş adresi'},
        ),
        WorkflowStep(
          order: 3,
          actionType: WorkflowActionType.openSettings,
          target: 'bluetooth',
          continueOnError: true,
        ),
        WorkflowStep(
          order: 4,
          actionType: WorkflowActionType.launchApp,
          target: 'com.spotify.music',
          parameters: {'appName': 'Spotify'},
        ),
      ],
    ));

    // 2. Eve Gidiyorum (Home Routine)
    addWorkflow(WorkflowModel(
      id: 'wf_home',
      name: 'Eve Gidiyorum',
      description: 'Eve navigasyon başlatır, Wi-Fi ayarlarını kontrol eder ve medyayı açar.',
      trigger: WorkflowTriggerType.voiceCommand,
      createdAt: now,
      updatedAt: now,
      steps: const [
        WorkflowStep(
          order: 1,
          actionType: WorkflowActionType.navigation,
          target: 'Ev',
          parameters: {'destination': 'Ev adresi'},
        ),
        WorkflowStep(
          order: 2,
          actionType: WorkflowActionType.openSettings,
          target: 'wifi',
          continueOnError: true,
        ),
        WorkflowStep(
          order: 3,
          actionType: WorkflowActionType.playMedia,
          target: 'com.spotify.music',
        ),
      ],
    ));

    // 3. Toplantı Modu (Meeting Routine)
    addWorkflow(WorkflowModel(
      id: 'wf_meeting',
      name: 'Toplantı Modu',
      description: 'Sessiz moda geçer, Takvimi ve Not uygulamasını açar.',
      trigger: WorkflowTriggerType.voiceCommand,
      createdAt: now,
      updatedAt: now,
      steps: const [
        WorkflowStep(
          order: 1,
          actionType: WorkflowActionType.openSettings,
          target: 'sound',
          continueOnError: true,
        ),
        WorkflowStep(
          order: 2,
          actionType: WorkflowActionType.launchApp,
          target: 'com.google.android.calendar',
          parameters: {'appName': 'Takvim'},
        ),
        WorkflowStep(
          order: 3,
          actionType: WorkflowActionType.launchApp,
          target: 'com.google.android.keep',
          parameters: {'appName': 'Notlar (Keep)'},
        ),
      ],
    ));

    // 4. Gece Modu (Night Routine)
    addWorkflow(WorkflowModel(
      id: 'wf_night',
      name: 'Gece Modu',
      description: 'Alarmları kontrol eder, sessiz moda geçer ve sabah alarmını özetler.',
      trigger: WorkflowTriggerType.voiceCommand,
      createdAt: now,
      updatedAt: now,
      steps: const [
        WorkflowStep(
          order: 1,
          actionType: WorkflowActionType.createAlarm,
          target: '07:00',
          parameters: {'time': '07:00', 'label': 'Sabah Alarmı'},
        ),
        WorkflowStep(
          order: 2,
          actionType: WorkflowActionType.speak,
          target: 'İyi geceler. Sabah 07:00 alarmınız hazır.',
          parameters: {'message': 'İyi geceler. Sabah 07:00 alarmınız hazır.'},
        ),
      ],
    ));
  }

  void addWorkflow(WorkflowModel workflow) {
    _workflows[workflow.id] = workflow;
    AppLogger.info('Registered workflow: ${workflow.name} (id: ${workflow.id})');
  }

  void updateWorkflow(WorkflowModel workflow) {
    if (_workflows.containsKey(workflow.id)) {
      _workflows[workflow.id] = workflow.copyWith(updatedAt: DateTime.now());
      AppLogger.info('Updated workflow: ${workflow.name}');
    }
  }

  void deleteWorkflow(String id) {
    _workflows.remove(id);
    AppLogger.info('Deleted workflow id: $id');
  }

  WorkflowModel? getById(String id) => _workflows[id];

  WorkflowModel? getByName(String name) {
    final lower = name.toLowerCase().trim();
    for (final wf in _workflows.values) {
      if (wf.name.toLowerCase() == lower || wf.name.toLowerCase().contains(lower)) {
        return wf;
      }
    }
    return null;
  }

  List<WorkflowModel> get allWorkflows => _workflows.values.toList();
}
