import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../permission/presentation/controllers/permission_controller.dart';
import '../../data/repository/calendar_repository_impl.dart';
import '../../domain/entities/calendar_result.dart';
import '../../domain/platform/calendar_platform_service.dart';
import '../../domain/repository/calendar_repository.dart';
import '../../domain/services/calendar_engine.dart';
import '../../domain/services/calendar_engine_service.dart';
import 'calendar_state.dart';

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  return CalendarRepositoryImpl();
});

final calendarPlatformServiceProvider = Provider<CalendarPlatformService>((ref) {
  return CalendarPlatformServiceImpl();
});

final calendarEngineServiceProvider = Provider<CalendarEngineService>((ref) {
  final repository = ref.watch(calendarRepositoryProvider);
  final platformService = ref.watch(calendarPlatformServiceProvider);
  final permissionEngine = ref.watch(permissionEngineProvider);

  final service = CalendarEngineService(
    repository: repository,
    platformService: platformService,
    permissionEngine: permissionEngine,
  );
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final calendarEngineProvider = Provider<CalendarEngine>((ref) {
  final service = ref.watch(calendarEngineServiceProvider);
  return CalendarEngine(service);
});

class CalendarController extends StateNotifier<CalendarState> {
  final CalendarEngineService _service;

  CalendarController(this._service) : super(const CalendarState()) {
    refresh();
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final events = await _service.getAllEvents();
    final latest = await _service.getLatestEvent();
    final total = await _service.getTotalEventsCount();
    final today = await _service.getTodayEventsCount();
    final upcoming = (await _service.getUpcomingEvents()).length;

    state = state.copyWith(
      events: events,
      latestEvent: latest,
      totalCount: total,
      todayCount: today,
      upcomingCount: upcoming,
      isLoading: false,
    );
  }

  Future<CalendarResult> processCalendarCommand(String commandText) async {
    state = state.copyWith(isLoading: true, lastQuery: commandText);
    final result = await _service.processCalendarCommand(commandText);
    await refresh();

    state = state.copyWith(
      isLoading: false,
      lastResult: result,
    );

    return result;
  }
}

final calendarControllerProvider =
    StateNotifierProvider<CalendarController, CalendarState>((ref) {
  final service = ref.watch(calendarEngineServiceProvider);
  return CalendarController(service);
});
