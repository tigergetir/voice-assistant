# JARVIS - Personal Voice Assistant (Kişisel Sesli Asistan)

JARVIS, Flutter ve Clean Architecture prensipleri temel alınarak geliştirilmiş, modüler motor mimarisine (Engine Architecture) ve olay güdümlü (Event-Driven) haberleşme altyapısına sahip akıllı sesli asistandır.

## JARVIS v1.0.0 - Production Release (Yayın Sürümü)

JARVIS v1.0.0, mobil cihazınızda %100 yerel ve gizlilik odaklı çalışan tam üretim kararlılığında Türkçe sesli asistan platformudur.

### Production Dokümantasyon Paketi
- 📖 **[Kullanım Kılavuzu (User Guide)](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/USER_GUIDE.md)**: Komutlar, izinler ve gizlilik ayarları.
- 🛠️ **[Geliştirici Kılavuzu (Developer Guide)](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/DEVELOPER_GUIDE.md)**: Engine ekleme, Clean Architecture ve Riverpod kullanımı.
- 🏗️ **[Kurulum & Derleme Kılavuzu (Installation Guide)](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/INSTALLATION_GUIDE.md)**: Release APK/AAB build ve R8/Proguard ayarları.
- 📐 **[Mimari Dokümantasyon (Architecture)](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/ARCHITECTURE.md)**: Mermaid Sistem, Sınıf, Paket ve Sıralama diyagramları.
- 🤝 **[Katkı Rehberi (Contributing)](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/CONTRIBUTING.md)**: PR ve kodlama standartları.
- 📝 **[Sürüm Notları (Release Notes)](file:///c:/Users/kapla/Desktop/sesli%20asistan/RELEASE_NOTES.md)**: v1.0.0 tam sürüm özellikleri.
- 📜 **[Lisans (License)](file:///c:/Users/kapla/Desktop/sesli%20asistan/LICENSE)**: MIT Lisansı.

---

## Sprint 34 - Beta Release Candidate (RC1)

Sprint 34 kapsamında JARVIS, tüm modüllerin cihaz ortamlarında birlikte çalışmasını doğrulayan entegrasyon testleri, 5 temel kullanıcı senaryosunun (Spotify açma, işe gidiş rutini, kişi arama, Google Maps navigasyonu ve mikrofon reddi yönlendirmesi) uçtan uca doğrulanması, statik kod analizi temizliği ve **v1.0 Release Candidate (RC1)** sürüm adayının oluşturulması ile tamamlanmıştır.

### Sürüm Adayı (RC1) Önemli Çıktılar & Metrikler
- **RC1 End-to-End Test Süiti**: [rc1_end_to_end_scenarios_test.dart](file:///c:/Users/kapla/Desktop/sesli%20asistan/test/rc1_end_to_end_scenarios_test.dart) ile 5 ana kullanıcı senaryosunun %100 doğrulanması.
- **Yayın Hazırlık Raporu**: [rc1_release_readiness_report.md](file:///c:/Users/kapla/Desktop/sesli%20asistan/docs/rc1_release_readiness_report.md) ile Android 10-14, Düşük/Orta/Amiral gemisi cihaz matrisi ve risk analizi.
- **Değişiklik Günlüğü**: [CHANGELOG.md](file:///c:/Users/kapla/Desktop/sesli%20asistan/CHANGELOG.md) ile 34 sprintlik tüm gelişim geçmişinin sürümlenmesi.
- **Sistem Sağlığı**: 27 kayıtlı motor, 85 EventBus olay tipi, %100 Privacy First cihaz içi işleme ve 260+ yeşil test.

---

## Sprint 33 - Performance & Battery Optimization Platform

Sprint 33 kapsamında JARVIS, arka planda düşük kaynak tüketimi, canlı CPU/RAM/Pil izleme, Android güç yönetimi uyumluluğu, düşük pilde görev erteleme, sinırlı LRU bellek yönetimi, yerel wake word modülü için soyutlama altyapısı ve geliştirici canlı performans paneli ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **PerformanceOptimizationEngine**: `BaseEngine` türevi (id: `engine_performance_optimization`) performans metriklerini toplayan, bellek ve pil optimizasyonlarını yöneten motor.
- **PerformanceMonitorService**: CPU %, RAM (MB), görev süreleri, ağ ve Platform Channel gecikmelerini ölçen izleme servisi.
- **BatteryManager**: Pil seviyesi, şarj durumu ve Android Güç Tasarrufu Modunu izleyip düşük pilde gereksiz işleri erteleyen yönetici.
- **MemoryManager**: Sınırlı LRU önbellek boyutlandırması, bellek temizliği ve yüksek RAM kullanımı uyarısı üretme.
- **TaskScheduler**: Ağır işleri zamanlayan, arka plan görevlerini sıraya koyan, çakışmaları ve bellek sızıntılarını önleyen görev zamanlayıcı (1000 ardışık komut testinden başarıyla geçti).
- **IWakeWordAdapter**: İleride eklenecek yerel wake word modülü için hazırlanan soyut arayüz altyapısı.
- **PerformanceDashboardView**: Kullanıcı ve geliştiriciler için canlı sistem metrikleri ve pil önerileri paneli.
- **PerformanceOptimizationCard**: Geliştirici Modu (Developer Mode) altında CPU, RAM, Pil ve Aktif Görev durumunu canlı gösteren kart.

---

## Sprint 32 - Security & Privacy Platform

Sprint 32 kapsamında JARVIS, %100 cihaz içi "Privacy First" veri işleme yaklaşımı, Keystore tabanlı AES veri şifrelemesi, 9 sistem izninin merkezi yönetimi, güvenlik olayları denetimi (Audit Logging), otomatik/tek tıkla veri silme ve geliştirici modu paneli ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **SecurityEngine**: `BaseEngine` türevi (id: `engine_security`) güvenlik politikalarını ve hassas işlem onaylarını yöneten motor.
- **CentralizedPermissionManager**: 9 sistem izninin (Mikrofon, Rehber, Telefon, SMS, Takvim, Kamera, Bildirimler, Dosyalar, Konum) `Granted`, `Denied`, `PermanentlyDenied`, `Restricted` durum takibi.
- **EncryptionService**: Keystore türevli simetrik veri şifreleme ve güvenli yerel depolama servisi.
- **PrivacyManager**: Komut geçmişi, önbellek ve ses kayıtlarını temizleyen, tek tıkla "Tüm Verileri Sil" yeteneği sunan servis.
- **AuditLogger**: Güvenlik olaylarını (`PermissionGranted`, `PermissionDenied`, `SensitiveActionExecuted`, `SettingsChanged`, `PrivacyDataDeleted`, `SecurityViolation`) kaydetme ve yayınlama.
- **PrivacyDashboardView**: Kullanıcıya veri yönetimi ve izin durumunu sunan ekran.
- **SecurityDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Güvenlik Durumu, Gizlilik Durumu, İzin Özeti ve Audit Log sayısını gösteren kart.

---

## Sprint 31 - Accessibility & Voice Experience Platform

Sprint 31 kapsamında JARVIS, gelişmiş sesli etkileşim deneyimi, öncelikli ve sıralı TTS yönetimi, sürekli/manuel ses tanıma, ses çakışması önleme, erişilebilirlik durumu izleme/yönlendirme ve hızlı sesli komut yakalama altyapısını sağlayan **Accessibility & Voice Experience Platform** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **VoiceExperienceEngine**: `BaseEngine` türevi (id: `engine_voice_experience`) ses deneyimi ve erişilebilirlik motoru.
- **TextToSpeechManager**: FIFO ve öncelikli (priority) konuşma kuyruğu, hız/ton/ses seviyesi ayarı ve konuşma iptali.
- **SpeechRecognitionManager**: Sürekli ve manuel dinleme modları, gürültü algılama, sessizlik zaman aşımı ve otomatik yeniden başlatma.
- **AccessibilityService**: Erişilebilirlik aktiflik/izin durumu takibi ve kullanıcıya sesli/yazılı rehberlik.
- **AudioOverlapManager**: Dinleme ve okuma esnasında ses çakışmalarını engelleyen ses odağı koordinatörü.
- **VoiceSession & Repository**: Ses etkileşim oturumu veri modeli ve geçmiş hafızası.
- **VoiceExperienceDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında dinleme durumu, son algılanan komut, mikrofon, TTS ve erişilebilirlik durumunu canlı gösteren kart.

---

## Sprint 30 - Developer & Diagnostics Platform

Sprint 30 kapsamında JARVIS, uygulamanın tüm modüllerini ve motorlarını izleyen, performans metriklerini ve event günlüklerini canlı kaydeden, filtreleyen ve JSON/TXT/CSV formatlarında dışa aktaran **Developer & Diagnostics Platform** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **DeveloperEngine**: `BaseEngine` türevi (id: `engine_developer`) geliştirici ve teşhis motoru (`ApplicationKernel` kaydı).
- **IEventLogger & EventLogger**: `EventBus` olaylarını dinleyen, arayüz tabanlı (non-singleton) döngüsel bellek tamponlu (circular buffer max 1000) olay kaydedici.
- **HealthCheckService**: `ApplicationKernel` üzerindeki tüm kayıtlı motorların durumunu (`OK`, `Warning`, `Critical`) sorgulayan ve değerlendiren teşhis servisi.
- **PerformanceMonitorService**: Komut işleme, intent çözümleme, workflow çalıştırma, bellek footprint ve platform channel gecikmelerini ölçen performans servisı.
- **LogExporterService**: Günlük verilerini `JSON`, `TXT` ve `CSV` formatlarında biçimlendiren ve dışa aktaran servis.
- **DeveloperDashboardView & LogViewerView**: Geliştirici modu paneli ve gelişmiş arama/filtrelemeli event log izleyicisi.
- **DeveloperShortcutCard**: `HomeView` geliştirici modu bölümü hızlı erişim kartı.

---

## Sprint 29 - NLP Engine (Rule-Based)

Sprint 29 kapsamında JARVIS, %100 cihaz üzerinde internet bağlantısı veya yapay zekâ model ihtiyacı duymadan Türkçe doğal dil varyasyonlarını ayrıştıran **Rule-Based NLP Engine** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **NLPEngine**: `BaseEngine` türevi (id: `engine_nlp`) kural tabanlı doğal dil işleme motoru.
- **TurkishTextNormalizer**: Türkçe harf küçültme (`İ`->`i`, `I`->`ı`), noktalama işareti temizleme ve edat/dolgu kelimeleri (lütfen, biraz, istiyorum, bana) filtreleme.
- **SynonymDictionary**: JSON yapılı eş anlamlı kelime sözlüğü ("aç", "başlat", "çalıştır" -> `launch`; "ara", "telefon et", "çevir" -> `call`).
- **EntityExtractor**: Metin içinden Kişi, Uygulama, Saat, Tarih, Adres, Telefon, Dosya, Şehir, Müzik parametrelerini ayıklar.
- **RuleIntentClassifier & Confidence Score**: 11 niyet kategorisinde ($0.0 - 1.0$) arası güven puanı ile komut niyetini sınıflandırır.
- **NlpDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Son Intent, Confidence (Güven Oranı), Normalize Edilmiş Komut ve İşlem Süresini canlı görüntüler.

---

## Sprint 28 - Workflow & Routine Engine

Sprint 28 kapsamında JARVIS, tek bir sesli komut veya tetikleyici ile birden fazla uygulama ve sistem işlemini sıralı çalıştıran **Workflow & Routine Engine** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **WorkflowEngine**: `BaseEngine` türevi (id: `engine_workflow`) çok adımlı rutin ve senaryo çalıştırma motoru.
- **Hazır Rutinler**:
  - **İşe Gidiyorum**: Harita açılışı -> İş navigasyonu -> Bluetooth ayarları -> Spotify açılışı.
  - **Eve Gidiyorum**: Ev navigasyonu -> Wi-Fi ayarları -> Medya oynatma.
  - **Toplantı Modu**: Sessiz mod -> Takvim açılışı -> Notlar (Keep) açılışı.
  - **Gece Modu**: Sabah alarmı kurulumu -> Sesli özet bildirimi.
- **WorkflowStepExecutor**: Adımları sıralı çalıştırır. $N$. adım bitmeden $N+1$. adıma geçmez. Adım bazlı hata tolerans politikası (`continueOnError`), zaman aşımı ve deneme sayısını yönetir.
- **WorkflowExecutionHistory**: Her çalıştırmanın başlangıç/bitiş zamanını, çalışan adım sayısını, kalan/başarısız adımları ve toplam çalışma süresini milisaniye cinsinden kaydeder.
- **WorkflowDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Toplam Workflow, Son Çalıştırılan Rutin, Çalışma Süresi, Başarı Oranı (%) ve Son Hatayı görüntüler.

---

## Sprint 27 - Media Integration Pack v1

Sprint 27 kapsamında JARVIS, medya uygulamalarını (Spotify, YouTube Music, YouTube, VLC, Poweramp, Samsung Music, Sistem Oynatıcısı) tek bir evrensel motor üzerinden yöneten **Media Integration Pack v1** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **MediaIntegrationEngine**: `BaseEngine` türevi (id: `engine_media_integration`) evrensel medya entegrasyonu motoru.
- **MediaSessionPlatformService**: Android `MediaSession` ve Medya Tuş Intent'lerini (`KEYCODE_MEDIA_PLAY`, `KEYCODE_MEDIA_PAUSE`, `KEYCODE_MEDIA_NEXT`, `KEYCODE_MEDIA_PREVIOUS`) soyutlar.
- **MediaAppRegistry**: 7 desteklenen medya uygulamasını kaydeder, varsayılan ve aktif oyuncuları yönetir.
- **7 Özel Handler**:
  - `LaunchMediaAppHandler`
  - `PlayHandler`
  - `PauseHandler`
  - `NextTrackHandler`
  - `PreviousTrackHandler`
  - `OpenPlaylistHandler`
  - `OpenAlbumHandler`
- **MediaIntegrationDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Varsayılan Medya Uygulaması, Aktif Uygulama, Son Açılan Uygulama ve Oynatma Durumunu canlı görüntüler.

---

## Sprint 26 - Telegram Integration Pack v1

Sprint 26 kapsamında JARVIS, resmi Android Intent'leri, Deep Link (`tg://resolve?domain=...`, `https://t.me/...`) ve Android Paylaşım Sayfası (Share Sheet) üzerinden çalışan özel **Telegram Integration Pack v1** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **TelegramEngineService**: Telegram komutlarını işleyen, 6 alt handler'ı koordine eden ve `EventBus` üzerinden olay yayımlayan servis.
- **TelegramCommandParser**: Telegram ile ilgili komutları ("Telegram'ı aç", "Telegram'da Ahmet ile sohbeti aç", "Bu metni Telegram'da paylaş", "Bu resmi Telegram'da paylaş", "Bu PDF'yi Telegram'da paylaş", "Telegram kanalını aç") deterministik ayrıştıran kural tabanlı parser.
- **6 Özel Handler**:
  - `LaunchTelegramHandler` (Ana uygulamayı başlatır)
  - `OpenChatHandler` (Kullanıcı veya kişi adıyla sohbet açar)
  - `OpenChannelHandler` (Telegram kanalını veya grubunu açar)
  - `ShareTextHandler` (Metin paylaşır)
  - `ShareImageHandler` (Resim paylaşır)
  - `ShareFileHandler` (PDF ve dosya paylaşır)
- **TelegramDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Telegram Durumu, Sürüm, Son Açılış, Son Paylaşım ve Desteklenen Özellikler metriklerini canlı görüntüler.

---

## Sprint 25 - WhatsApp Integration Pack v1

Sprint 25 kapsamında JARVIS, resmi Android Intent'leri, Deep Link (`whatsapp://`) ve Android Paylaşım Sayfası (Share Sheet) üzerinden çalışan özel **WhatsApp Integration Pack v1** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **WhatsAppEngineService**: WhatsApp komutlarını işleyen, 6 alt handler'ı koordine eden ve `EventBus` üzerinden olay yayımlayan servis.
- **WhatsAppCommandParser**: WhatsApp ile ilgili komutları ("WhatsApp'ı aç", "Ahmet ile WhatsApp sohbetini aç", "Bu metni WhatsApp'ta paylaş", "Bu resmi WhatsApp'tan paylaş", "Bu PDF'yi WhatsApp'ta paylaş", "905xxxxxxxxx numarasıyla WhatsApp sohbeti aç") deterministik ayrıştıran kural tabanlı parser.
- **6 Özel Handler**:
  - `LaunchWhatsAppHandler` (Ana uygulamayı başlatır)
  - `OpenChatHandler` (Kişi adıyla sohbet açar)
  - `OpenNumberHandler` (Telefon numarasıyla sohbet açar)
  - `ShareTextHandler` (Metin paylaşır)
  - `ShareImageHandler` (Resim paylaşır)
  - `ShareFileHandler` (PDF ve dosya paylaşır)
- **WhatsAppDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında WhatsApp Durumu, Sürüm, Son Açılış ve Son Paylaşım metriklerini canlı görüntüler.

---

## Sprint 24 - Intent Intelligence Engine

Sprint 24 kapsamında JARVIS, doğal dildeki komutları deterministik 5 kademeli öncelik hiyerarşisine (Deep Link -> Explicit Intent -> Implicit Intent -> Share Intent -> Web Browser Fallback) göre ayrıştıran ve yönlendiren **Intent Intelligence Engine** ile donatılmıştır.

### Mimarî Önemli Bileşenler & Özellikler
- **IntentEngine**: `BaseEngine` türevi (id: `engine_intent`) niyet zekâsı motoru.
- **IntentParser**: Türkçe sesli/yazılı komutları AI model çağrısı olmadan %100 deterministik kural ve düzenli ifadelerle (Regex) ayrıştırır.
- **IntentResolver**: Kurulu uygulamaları ve sistem yeteneklerini keşfederek en uygun Intent hedefini çözer.
- **IntentRouter**: Deep Link, Explicit Intent, Implicit Intent, Share Intent ve Web Browser Fallback kademelerini deterministik sırayla çalıştırır.
- **DeepLinkRegistry**: Spotify (`spotify:`), YouTube (`vnd.youtube:`), WhatsApp (`whatsapp:`), Telegram (`tg:`), Google Maps (`google.navigation:`), Chrome, Gmail, Instagram ve Drive URL şemalarını yönetir.
- **IntentDiagnosticsCard**: Geliştirici Modu (Developer Mode) altında Toplam Intent, Başarılı Intent, Fallback Sayısı ve Son Intent metriklerini görüntüler.

---

## Sprint 23 - Application Integration Platform

Sprint 23 kapsamında JARVIS, üçüncü taraf ve yerleşik 22 mobil/sistem uygulamasıyla deterministik, modüler ve güvenli entegrasyon sağlayan **Application Integration Platform** ile donatılmıştır.

### Desteklenen 22 Uygulama & Entegrasyon Handler'ı
1. **WhatsApp**: `openChat`, `shareText`, `shareImage`, `launchApp`, `openDeepLink` (`whatsapp://`)
2. **Telegram**: `openChat`, `openProfile`, `shareText`, `launchApp`, `openDeepLink` (`tg://`)
3. **Discord**: `openChat`, `launchApp`, `openDeepLink` (`discord://`)
4. **Spotify**: `playMedia`, `search`, `launchApp`, `openDeepLink` (`spotify:`)
5. **YouTube**: `playMedia`, `search`, `launchApp`, `openDeepLink` (`vnd.youtube://`)
6. **Google Chrome**: `search`, `launchApp`, `openDeepLink` (`googlechrome://`)
7. **Google Maps**: `openLocation`, `search`, `launchApp`, `openDeepLink` (`google.navigation:q=`)
8. **Gmail**: `composeEmail`, `launchApp`, `openDeepLink` (`mailto:`)
9. **Google Drive**: `search`, `openFolder`, `launchApp`
10. **Google Photos**: `search`, `shareImage`, `launchApp`
11. **Instagram**: `openProfile`, `shareImage`, `launchApp`, `openDeepLink` (`instagram://`)
12. **X (Twitter)**: `openProfile`, `shareText`, `launchApp`, `openDeepLink` (`twitter://`)
13. **Facebook**: `openProfile`, `shareText`, `launchApp`, `openDeepLink` (`fb://`)
14. **Dosyalar (Files)**: `openFolder`, `search`, `launchApp`
15. **Telefon (Phone)**: `dialNumber`, `launchApp` (`tel:`)
16. **Mesajlar (Messages)**: `composeSMS`, `launchApp` (`sms:`)
17. **Kamera (Camera)**: `launchApp`
18. **Galeri (Gallery)**: `openFolder`, `launchApp`
19. **Hesap Makinesi (Calculator)**: `launchApp`
20. **Saat (Clock)**: `openSettings`, `launchApp`
21. **Takvim (Calendar)**: `openSettings`, `launchApp`
22. **Notlar (Notes)**: `search`, `shareText`, `launchApp`

### Mimarî Önemli Bileşenler
- `ApplicationIntegrationEngine`: `BaseEngine` türevi merkezi motor.
- `AppRegistry`: Entegrasyon handler'larının merkezi yönetim defteri.
- `AppCommandParser`: Doğal dildeki Türkçe komutları deterministik ayrıştıran kural tabanlı parser.
- `ShareEngineService`: Metin, resim, PDF ve dosya paylaşım motoru.
- `PlatformIntentLauncher`: Deep Link, Intent URI ve Web/Store Fallback katmanı.
- `AppIntegrationDiagnosticsCard`: Geliştirici Modu (Developer Mode) canlı teşhis kartı.

---

## Mimari & Klasör Yapısı

```
lib/
├── core/
│   ├── engine/          # BaseEngine ve yaşam döngüsü
│   ├── events/          # JarvisEvent & JarvisEventType
│   ├── kernel/          # ApplicationKernel & KernelProvider
│   └── registry/        # EngineRegistry
├── features/
│   └── app_integration/
│       ├── data/        # Platform datasources & storage
│       ├── domain/
│       │   ├── entities/     # AppInfoEntity, AppIntegrationAction, AppIntegrationResult
│       │   ├── handlers/     # BaseAppIntegrationHandler & 22 App Handler Implementations
│       │   ├── parser/       # AppCommandParser & AppCommandMatch
│       │   ├── platform/     # PlatformIntentLauncher
│       │   ├── registry/     # AppRegistry
│       │   ├── repository/   # AppIntegrationRepository
│       │   └── services/     # ApplicationIntegrationEngine, Service, ShareEngineService
│       └── presentation/
│           ├── controllers/  # AppIntegrationController & Providers
│           └── widgets/      # AppIntegrationDiagnosticsCard
```
