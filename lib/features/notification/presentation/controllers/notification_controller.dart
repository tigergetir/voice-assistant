import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository/notification_repository_impl.dart';
import '../../domain/platform/notification_platform_service.dart';
import '../../domain/repository/notification_repository.dart';
import '../../domain/services/notification_engine.dart';
import '../../domain/services/notification_engine_service.dart';
import 'notification_state.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl();
});

final notificationPlatformServiceProvider = Provider<NotificationPlatformService>((ref) {
  final service = NotificationPlatformServiceImpl();
  ref.onDispose(() => service.dispose());
  return service;
});

final notificationEngineServiceProvider = Provider<NotificationEngineService>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  final platformService = ref.watch(notificationPlatformServiceProvider);

  final service = NotificationEngineService(
    repository: repository,
    platformService: platformService,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  final service = ref.watch(notificationEngineServiceProvider);
  return NotificationEngine(service);
});

class NotificationController extends StateNotifier<NotificationState> {
  final NotificationEngineService _service;

  NotificationController(this._service) : super(const NotificationState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final notifications = await _service.getNotifications();
    final latest = await _service.getLatestNotification();
    final stats = await _service.getStats();
    final active = await _service.isListenerEnabled();

    state = state.copyWith(
      notifications: notifications,
      lastNotification: latest,
      stats: stats,
      isListenerActive: active,
      isLoading: false,
    );
  }

  Future<String> processNotificationCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final response = await _service.processNotificationCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      responseText: response,
    );

    return response;
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  final service = ref.watch(notificationEngineServiceProvider);
  return NotificationController(service);
});
