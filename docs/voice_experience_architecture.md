# JARVIS - Voice Experience Platform Architecture (Sprint 31)

## 1. Overview

Sprint 31 introduces the **Accessibility & Voice Experience Platform** to JARVIS. This platform enables continuous and manual voice listening, advanced Text-To-Speech (TTS) queueing and priority management, audio overlap prevention, Android Accessibility status monitoring and guidance, voice command interception, and developer mode diagnostics.

---

## 2. Mermaid Diagrams

### 2.1 Architecture Diagram

```mermaid
graph TD
    Kernel[ApplicationKernel] --> EngineRegistry[EngineRegistry]
    EngineRegistry --> VoiceExpEngine[VoiceExperienceEngine]
    
    subgraph Voice Experience Platform
        VoiceExpEngine --> STT[SpeechRecognitionManager]
        VoiceExpEngine --> TTS[TextToSpeechManager]
        VoiceExpEngine --> Acc[AccessibilityService]
        VoiceExpEngine --> Overlap[AudioOverlapManager]
        VoiceExpEngine --> Repo[VoiceSessionRepository]
        
        STT --> VoiceService[VoiceService - STT API]
        TTS --> FlutterTTS[Flutter TTS Engine]
        Overlap --> STT
        Overlap --> TTS
    end
    
    VoiceExpEngine --> EventBus[EventBus]
    DevCard[VoiceExperienceDiagnosticsCard] --> Controller[VoiceExperienceController]
    Controller --> VoiceExpEngine
```

### 2.2 Class Diagram

```mermaid
classDiagram
    class BaseEngine {
        +String id
        +String name
        +initialize()
        +dispose()
    }
    
    class VoiceExperienceEngine {
        -VoiceSession activeSession
        -String lastRecognizedCommand
        +startVoiceSession()
        +stopVoiceSession()
        +queueSpeech()
        +processVoiceCommand()
    }
    
    class TextToSpeechManager {
        -List~TTSItem~ queue
        -TTSState state
        -double speechRate
        -double pitch
        -double volume
        +speak()
        +speakPriority()
        +pause()
        +resume()
        +stop()
        +cancelCurrent()
    }
    
    class SpeechRecognitionManager {
        -STTListeningMode mode
        -STTState state
        -bool noiseDetected
        +startListening()
        +stopListening()
        +cancelListening()
        +updateNoiseLevel()
    }
    
    class AccessibilityService {
        -bool isAccessibilityEnabled
        -bool hasAccessibilityPermission
        +setAccessibilityEnabled()
        +reportStatus()
        +getAccessibilityGuidance()
    }
    
    class AudioOverlapManager {
        -bool preventOverlapEnabled
        +setPreventOverlap()
    }
    
    class VoiceSession {
        +String sessionId
        +DateTime startTime
        +DateTime endTime
        +String recognizedText
        +double confidence
        +VoiceSessionStatus status
    }
    
    BaseEngine <|-- VoiceExperienceEngine
    VoiceExperienceEngine --> TextToSpeechManager
    VoiceExperienceEngine --> SpeechRecognitionManager
    VoiceExperienceEngine --> AccessibilityService
    VoiceExperienceEngine --> AudioOverlapManager
    VoiceExperienceEngine --> VoiceSession
```

### 2.3 Feature Flow

```mermaid
graph LR
    User([User Voice / UI Toggle]) --> Engine[VoiceExperienceEngine]
    Engine --> Intercept{Quick Command?}
    Intercept -- "Beni dinlemeyi durdur" --> StopSTT[Stop STT Listening]
    Intercept -- "Tekrar dinlemeye başla" --> ContinuousSTT[Enable Continuous STT]
    Intercept -- "Sesini yavaşlat" --> SlowerTTS[Decrease Speech Rate]
    Intercept -- "Daha yüksek konuş" --> LouderTTS[Increase Pitch & Volume]
    Intercept -- "Konuşmayı iptal et" --> CancelTTS[Stop Active TTS]
    Intercept -- Standard Input --> DispatchEvent[Publish EventBus & Dispatch Intent]
```

### 2.4 Data Flow

```mermaid
sequenceDiagram
    participant User
    participant STT as SpeechRecognitionManager
    participant Engine as VoiceExperienceEngine
    participant Repo as VoiceSessionRepository
    participant Bus as EventBus
    participant TTS as TextToSpeechManager

    User->>STT: Speak ("Jarvis, sesini biraz yavaşlat")
    STT->>Engine: onResult(text, confidence, isFinal)
    Engine->>Repo: saveSession(updatedVoiceSession)
    Engine->>Engine: processVoiceCommand(text)
    Engine->>TTS: setSpeechRate(0.8)
    Engine->>TTS: speak("Konuşma hızı yavaşlatıldı.")
    Engine->>Bus: publish(JarvisEvent: speechRecognized)
```

### 2.5 State Flow

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Listening: startVoiceSession()
    Listening --> Processing: STT Final Result
    Processing --> Speaking: Response / Feedback
    Speaking --> Idle: TTS Finished
    Listening --> Error: STT Failure
    Error --> Listening: Auto Restart (Continuous)
    Speaking --> Interrupted: speakPriority() / Cancel Command
    Interrupted --> Speaking: Priority Speech
```

### 2.6 Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    participant UI as Developer Dashboard Widget
    participant Controller as VoiceExperienceController
    participant Engine as VoiceExperienceEngine
    participant STT as SpeechManager
    participant TTS as TTSManager

    UI->>Controller: toggleListening()
    Controller->>Engine: startVoiceSession(continuous)
    Engine->>STT: startListening(continuous)
    STT-->>Engine: onStarted()
    Engine-->>Controller: notifyListeners()
    Controller-->>UI: Rebuild (Active Listening)
    
    STT->>Engine: onResult("Konuşmayı iptal et")
    Engine->>TTS: stop()
    TTS-->>Engine: onCompletion()
    Engine-->>Controller: notifyListeners()
    Controller-->>UI: Rebuild (TTS Stopped)
```

---

## 3. Supported Voice Commands

| Voice Command | Action |
| --- | --- |
| *"Jarvis, beni dinlemeyi durdur."* | Stops active speech recognition listening mode. |
| *"Jarvis, tekrar dinlemeye başla."* | Starts continuous speech recognition mode. |
| *"Sesini biraz yavaşlat."* | Decreases TTS speech rate by 0.2 step. |
| *"Daha yüksek sesle konuş."* | Increases TTS pitch (+0.1) and volume (+0.2). |
| *"Konuşmayı iptal et."* | Cancels active TTS playback and flushes queue. |

---

## 4. Platform API Reference

- **`VoiceExperienceEngine`**: `id: engine_voice_experience`, manages session state and command routing.
- **`TextToSpeechManager`**: Priority queue, rate (`0.5`-`2.0`), pitch (`0.5`-`2.0`), volume (`0.0`-`1.0`).
- **`SpeechRecognitionManager`**: Continuous/Manual mode, silence timeout, noise thresholds, error auto-restart.
- **`AccessibilityService`**: System status monitoring, guidance text provider, permission listener.
- **`AudioOverlapManager`**: STT/TTS mutual exclusion audio lock.
