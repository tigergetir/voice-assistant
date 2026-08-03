# JARVIS v1.0 - Mimari ve Sistem Tasarımı Dokümanı

Bu doküman, JARVIS mimarisinin tüm bileşenlerini, motor ilişkilerini, olay akışlarını ve veri katmanlarını Mermaid diyagramları ile detaylandırmaktadır.

---

## 1. Yüksek Seviye Sistem Mimarisi (System Architecture)

```mermaid
graph TD
    User([Kullanıcı Ses / Dokunma]) --> UI[Presentation Layer / Views]
    UI --> Riverpod[Riverpod Controllers & State]
    Riverpod --> Kernel[ApplicationKernel Core Engine Hub]
    
    Kernel --> Voice[Voice Experience Platform Engine]
    Kernel --> Security[Security & Privacy Platform Engine]
    Kernel --> Perf[Performance & Battery Optimization Engine]
    Kernel --> NLP[Rule-Based NLP Engine]
    Kernel --> Action[Action Dispatcher & Engines]
    
    Voice --> STT_TTS[Audio Overlap Manager STT & TTS]
    Security --> Encryption[Keystore Encryption & Audit Logger]
    Perf --> Monitor[Task Scheduler & Battery Manager]
    Action --> Platform[Android OS & App Integrations]
    
    Kernel <--> EventBus[EventBus Pub/Sub Center]
```

---

## 2. Paket Hiyerarşisi Diyagramı (Package Diagram)

```mermaid
graph LR
    subgraph Core
        bus[core/bus]
        engine[core/engine]
        kernel[core/kernel]
        utils[core/utils]
    end
    
    subgraph Features
        nlp[features/nlp]
        security[features/security]
        performance[features/performance]
        voice[features/voice_experience]
        action[features/action]
        developer[features/developer]
    end
    
    Features --> Core
    nlp --> bus
    security --> bus
    performance --> bus
    voice --> bus
    action --> bus
```

---

## 3. Olay Akış ve Sıralama Diyagramı (Sequence Diagram)

```mermaid
sequenceDiagram
    autonumber
    actor User as Kullanıcı
    participant Voice as VoiceExperienceEngine
    participant Coordinator as AudioOverlapManager
    participant NLP as NLPEngineService
    participant Security as SecurityEngine
    participant Action as ActionDispatcher
    participant OS as Android OS

    User->>Voice: "Jarvis, Spotify'ı aç"
    Voice->>Coordinator: STT Dinleme Başlat (TTS Durdurulur)
    Coordinator-->>Voice: Ham Metin Algılandı
    Voice->>NLP: processInput("Jarvis, Spotify'ı aç")
    NLP-->>Voice: NlpResult (Intent: OPEN_APP, App: Spotify)
    Voice->>Security: checkPermissionAndConfirm(AppLaunch)
    Security-->>Voice: Approval Granted
    Voice->>Action: dispatch(AppLaunchCommand)
    Action->>OS: launchApp("com.spotify.music")
    OS-->>Action: Success
    Action-->>User: Spotify Uygulaması Açıldı + Sesli Bildirim
```

---

## 4. Durum Diyagramı (Engine Lifecycle State Machine)

```mermaid
stateDiagram-v2
    [*] --> UNINITIALIZED
    UNINITIALIZED --> INITIALIZING: boot() / initialize()
    INITIALIZING --> READY: onInitialize() Complete
    READY --> RUNNING: start()
    RUNNING --> PAUSED: pause() / Battery Low
    PAUSED --> RUNNING: resume()
    RUNNING --> STOPPED: stop()
    STOPPED --> DISPOSED: dispose()
    DISPOSED --> [*]
```
