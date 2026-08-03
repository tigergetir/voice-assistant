import '../domain/base_capability.dart';
import '../models/capability_category.dart';
import '../models/capability_model.dart';
import '../models/capability_result_model.dart';

class OpenAppCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_open_app',
        name: 'Uygulama Çalıştırma',
        description: 'Cihazdaki uygulamaları (Chrome, Spotify, YouTube vb.) başlatır.',
        category: CapabilityCategory.system,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final appName = params['appName'] ?? 'Uygulama';
    return CapabilityResultModel.success(
      message: '$appName uygulaması başarıyla başlatıldı.',
      metadata: params,
    );
  }
}

class CallCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_call',
        name: 'Telefon Araması Yapma',
        description: 'Kişiyi veya belirtilen numarayı doğrudan arar.',
        category: CapabilityCategory.phone,
        requiresPermission: true,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final contact = params['contact'] ?? 'Kişi';
    return CapabilityResultModel.success(
      message: '$contact araması başlatılıyor...',
      metadata: params,
    );
  }
}

class SMSCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_sms',
        name: 'SMS Mesaj Gönderme',
        description: 'Belirtilen kişiye SMS mesajı oluşturur ve gönderir.',
        category: CapabilityCategory.communication,
        requiresPermission: true,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final recipient = params['recipient'] ?? 'Alıcı';
    return CapabilityResultModel.success(
      message: '$recipient kişisine mesaj hazırlandı.',
      metadata: params,
    );
  }
}

class CameraCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_camera',
        name: 'Kamera Başlatma',
        description: 'Kamera arayüzünü açar veya fotoğraf çekimi gerçekleştirir.',
        category: CapabilityCategory.device,
        requiresPermission: true,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    return CapabilityResultModel.success(
      message: 'Kamera uygulaması başlatıldı.',
    );
  }
}

class NotificationCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_notification',
        name: 'Bildirim Gösterme',
        description: 'Kullanıcıya yerel sistem bildirimi yayınlar.',
        category: CapabilityCategory.utility,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final title = params['title'] ?? 'JARVIS';
    return CapabilityResultModel.success(
      message: '[$title] bildirimi başarıyla gönderildi.',
      metadata: params,
    );
  }
}

class AlarmCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_alarm',
        name: 'Alarm & Zamanlayıcı Kurma',
        description: 'Belirtilen saate alarm veya zamanlayıcı ayarlar.',
        category: CapabilityCategory.utility,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final time = params['time'] ?? '08:00';
    return CapabilityResultModel.success(
      message: '$time zamanına alarm ayarlandı.',
      metadata: params,
    );
  }
}

class CalendarCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_calendar',
        name: 'Takvim & Etkinlik Yönetimi',
        description: 'Takvime yeni etkinlik ekler veya randevuları okur.',
        category: CapabilityCategory.utility,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    return CapabilityResultModel.success(
      message: 'Takvim etkinliği sorgulandı.',
    );
  }
}

class MediaCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_media',
        name: 'Medya & Müzik Çalma',
        description: 'Medya oynatıcı kontrolü (Oynat, Durdur, Sonraki Parça).',
        category: CapabilityCategory.media,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    return CapabilityResultModel.success(
      message: 'Medya komutu yürütüldü.',
    );
  }
}

class BrowserCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_browser',
        name: 'Web Tarayıcı & Arama',
        description: 'Belirtilen URL adresini veya aramayı varsayılan tarayıcıda açar.',
        category: CapabilityCategory.network,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final url = params['url'] ?? 'https://google.com';
    return CapabilityResultModel.success(
      message: '$url web tarayıcısında açıldı.',
      metadata: params,
    );
  }
}

class FileCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_file',
        name: 'Dosya & Klasör Erişimi',
        description: 'Cihazdaki dosya ve belgeleri yönetir.',
        category: CapabilityCategory.files,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    return CapabilityResultModel.success(
      message: 'Dosya erişim komutu tamamlandı.',
    );
  }
}

class FlashlightCapability extends BaseCapability {
  @override
  CapabilityModel get model => const CapabilityModel(
        id: 'cap_flashlight',
        name: 'Fener Kontrolü',
        description: 'Cihazın kamera flaşını / fenerini açar ve kapatır.',
        category: CapabilityCategory.device,
      );

  @override
  Future<CapabilityResultModel> execute(Map<String, dynamic> params) async {
    final stateStr = params['state'] == 'off' ? 'kapatıldı' : 'açıldı';
    return CapabilityResultModel.success(
      message: 'Fener $stateStr.',
      metadata: params,
    );
  }
}
