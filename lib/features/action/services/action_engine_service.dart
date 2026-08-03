import '../../command/entities/command_analysis_result.dart';
import '../../../core/base/base_service.dart';
import '../../../core/utils/logger/app_logger.dart';
import '../../alarm/domain/services/alarm_engine_service.dart';
import '../../automation/domain/services/automation_engine_service.dart';
import '../../calendar/domain/services/calendar_engine_service.dart';
import '../../device_control/domain/services/device_control_engine_service.dart';
import '../../file_system/domain/services/file_engine_service.dart';
import '../../media/domain/services/media_engine_service.dart';
import '../../notification/domain/services/notification_engine_service.dart';
import '../../phone/domain/services/phone_engine_service.dart';
import '../../sms/domain/services/sms_engine_service.dart';
import '../dispatcher/action_dispatcher.dart';
import '../domain/handlers/call_contact_handler.dart';
import '../domain/handlers/control_device_handler.dart';
import '../domain/handlers/control_media_handler.dart';
import '../domain/handlers/manage_calendar_handler.dart';
import '../domain/handlers/manage_files_handler.dart';
import '../domain/handlers/open_app_handler.dart';
import '../domain/handlers/open_browser_handler.dart';
import '../domain/handlers/open_calculator_handler.dart';
import '../domain/handlers/open_camera_handler.dart';
import '../domain/handlers/open_dialer_handler.dart';
import '../domain/handlers/open_settings_handler.dart';
import '../domain/handlers/read_notification_handler.dart';
import '../domain/handlers/run_automation_handler.dart';
import '../domain/handlers/send_sms_handler.dart';
import '../domain/handlers/set_alarm_handler.dart';
import '../domain/handlers/unknown_handler.dart';
import '../entities/action_result_entity.dart';
import 'app_launcher_service.dart';

class ActionEngineService extends BaseService {
  final AppLauncherService _appLauncherService;
  final PhoneEngineService? _phoneEngineService;
  final SMSEngineService? _smsEngineService;
  final NotificationEngineService? _notificationEngineService;
  final AlarmEngineService? _alarmEngineService;
  final CalendarEngineService? _calendarEngineService;
  final MediaEngineService? _mediaEngineService;
  final FileEngineService? _fileEngineService;
  final DeviceControlEngineService? _deviceControlEngineService;
  final ActionDispatcher _dispatcher = ActionDispatcher();

  ActionEngineService(
    this._appLauncherService, [
    this._phoneEngineService,
    this._smsEngineService,
    this._notificationEngineService,
    this._alarmEngineService,
    this._calendarEngineService,
    this._mediaEngineService,
    this._fileEngineService,
    this._deviceControlEngineService,
  ]);

  ActionDispatcher get dispatcher => _dispatcher;

  void registerAutomationEngineService(AutomationEngineService service) {
    _dispatcher.registerHandler(RunAutomationHandler(service));
  }

  @override
  Future<void> onInit() async {
    await _appLauncherService.init();
    _registerDefaultHandlers();
    AppLogger.info('ActionEngineService initialized successfully.');
  }

  void _registerDefaultHandlers() {
    if (_phoneEngineService != null) {
      _dispatcher.registerHandler(CallContactHandler(_phoneEngineService!));
    }
    if (_smsEngineService != null) {
      _dispatcher.registerHandler(SendSmsHandler(_smsEngineService!));
    }
    if (_notificationEngineService != null) {
      _dispatcher.registerHandler(ReadNotificationHandler(_notificationEngineService!));
    }
    if (_alarmEngineService != null) {
      _dispatcher.registerHandler(SetAlarmHandler(_alarmEngineService!));
    }
    if (_calendarEngineService != null) {
      _dispatcher.registerHandler(ManageCalendarHandler(_calendarEngineService!));
    }
    // Always register ControlMediaHandler: even without MediaEngineService,
    // it handles Spotify search queries via AppLauncherService.
    _dispatcher.registerHandler(ControlMediaHandler(_mediaEngineService, _appLauncherService));

    if (_fileEngineService != null) {
      _dispatcher.registerHandler(ManageFilesHandler(_fileEngineService!));
    }
    if (_deviceControlEngineService != null) {
      _dispatcher.registerHandler(ControlDeviceHandler(_deviceControlEngineService!));
    }
    _dispatcher.registerHandler(OpenSettingsHandler(_appLauncherService));
    _dispatcher.registerHandler(OpenBrowserHandler(_appLauncherService));
    _dispatcher.registerHandler(OpenCalculatorHandler(_appLauncherService));
    _dispatcher.registerHandler(OpenAppHandler(_appLauncherService));
    _dispatcher.registerHandler(OpenCameraHandler(_appLauncherService));
    _dispatcher.registerHandler(OpenDialerHandler(_appLauncherService));
    _dispatcher.registerHandler(UnknownHandler());
  }

  Future<ActionResultEntity> executeAction(CommandAnalysisResult commandResult) async {
    return await _dispatcher.dispatch(commandResult);
  }

  @override
  Future<void> onDispose() async {
    _dispatcher.dispose();
  }
}
