import 'dart:math';

class ResponseTemplateRepository {
  final Random _random = Random();
  String? _lastTemplate;

  static const Map<String, List<String>> _templates = {
    'GET_TIME': [
      'Saat şu anda {time}.',
      'Şu an saat {time}.',
      'Kontrol ettim, saat {time}.',
    ],
    'GET_DATE': [
      'Bugün {date}.',
      'Tarih {date}.',
      'Takvime baktım, bugün {date}.',
    ],
    'OPEN_APP': [
      '{application} uygulamasını sizin için açıyorum.',
      '{application} başlatılıyor.',
      'Tamam, {application} açılıyor.',
    ],
    'CONTROL_MEDIA': [
      '{application} üzerinden {query} sizin için çalınıyor.',
      '{application} uygulamasında {query} aratılıyor ve başlatılıyor.',
      'Tamam, {query} müzik oynatıcıda başlatılıyor.',
    ],
    'CALL_CONTACT': [
      '{contact} kişisi aranıyor.',
      '{contact} aranıyor, lütfen bekleyin.',
      '{contact} ile bağlantı kuruluyor.',
    ],
    'SEND_SMS': [
      '{contact} için mesaj taslağı hazırlanıyor.',
      '{contact} kişisine SMS gönderme ekranı açılıyor.',
      'Mesaj hazırlama ekranına yönlendiriliyorsunuz.',
    ],
    'OPEN_CAMERA': [
      'Kamera uygulaması açılıyor.',
      'Fotoğraf çekimi için kamera hazırlanıyor.',
      'Kamera başlatıldı.',
    ],
    'FLASHLIGHT_ON': [
      'El feneri açıldı.',
      'Işığı açtım.',
      'Fener aktif edildi.',
    ],
    'FLASHLIGHT_OFF': [
      'El feneri kapatıldı.',
      'Işığı kapattım.',
      'Fener devre dışı bırakıldı.',
    ],
    'GET_WEATHER': [
      'Hava durumu kontrol ediliyor.',
      'Bugün hava parçalı bulutlu görünüyor.',
      'Hava raporu hazırlanıyor.',
    ],
    'UNKNOWN': [
      'Sizi tam anlayamadım.',
      'Komutu tekrar eder misiniz?',
      'Bu komut henüz desteklenmiyor.',
      'Farklı bir şekilde söylemeyi deneyebilirsiniz.',
    ],
  };

  String getRandomTemplate(String intentCode) {
    final list = _templates[intentCode] ?? _templates['UNKNOWN']!;

    if (list.length == 1) return list.first;

    String selected;
    do {
      selected = list[_random.nextInt(list.length)];
    } while (selected == _lastTemplate && list.length > 1);

    _lastTemplate = selected;
    return selected;
  }
}
