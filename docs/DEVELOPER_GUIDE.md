# JARVIS v1.0 - Geliştirici Kılavuzu (Developer Guide)

Bu doküman, JARVIS kod tabanında geliştirme yapacak, yeni motorlar ekleyecek veya mevcut modülleri bakıma alacak mühendisler için teknik rehberdir.

---

## 1. Mimari Prensipler & Clean Architecture

JARVIS, katı **Clean Architecture** ilkelerine ve **Engine Pattern** yapısına sadıktır:

```
lib/
├── core/
│   ├── bus/               # EventBus pub/sub olay veri yolu
│   ├── engine/            # BaseEngine soyutlama katmanı
│   ├── kernel/            # ApplicationKernel & StartupManager
│   └── utils/             # AppLogger, Sabitler, Yardımcılar
└── features/
    ├── action/            # ActionDispatcher & Handler'lar
    ├── nlp/               # Rule-based NLP Engine & Normalizer
    ├── security/          # SecurityEngine, EncryptionService, PermissionManager
    ├── performance/       # PerformanceEngine, BatteryManager, TaskScheduler
    └── voice_experience/  # VoiceExperienceEngine, STT/TTS Overlap Coordinator
```

---

## 2. Yeni Bir Motor (Engine) Ekleme Adımları

Yeni bir modül veya motor geliştirilirken izlenmesi gereken katı prosedür:

1. **`BaseEngine` İmplementasyonu**:
   ```dart
   class CustomEngine extends BaseEngine {
     CustomEngine() : super(id: 'engine_custom', name: 'Custom Engine');

     @override
     Future<void> onInitialize() async {
       // Başlatma mantığı
     }

     @override
     Future<void> onDispose() async {
       // Temizlik mantığı
     }
   }
   ```
2. **`ApplicationKernel` Kaydı**:
   `kernel_provider.dart` dosyası içerisindeki `applicationKernelProvider` fabrika metoduna yeni motorunuzu ekleyin:
   ```dart
   kernel.registerEngine(CustomEngine());
   ```
3. **EventBus Entegrasyonu**:
   Eğer motorunuz sistem genelinde olay yayınlayacaksa `EventBus` üzerinden `JarvisEvent` nesnesi fırlatın:
   ```dart
   eventBus.publish(JarvisEvent(
     type: JarvisEventType.customEvent,
     source: 'CUSTOM_ENGINE',
     message: 'Aksiyon gerçekleşti',
   ));
   ```

---

## 3. Durum Yönetimi (Riverpod)

- Tüm motorlar ve servisler Riverpod `ProviderScope` altında singleton veya autoDispose olarak yönetilir.
- Async açılış ve kernel hazır olma durumları için `applicationKernelProvider` dinlenir.

---

## 4. Test Stratejisi ve Çalıştırma

Projeboyutundaki tüm testler `test/` dizininde konumlandırılmıştır.

```bash
# Tüm test paketini çalıştır
flutter test

# Tekil motor testini çalıştır
flutter test test/rc1_end_to_end_scenarios_test.dart

# Statik kod analizi yap
flutter analyze
```
