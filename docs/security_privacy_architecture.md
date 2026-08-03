# JARVIS - Security & Privacy Platform Architecture (Sprint 32)

## 1. Overview

Sprint 32 introduces the **Security & Privacy Platform** to JARVIS, delivering a centralized "Privacy First" architecture where 100% of user data remains on-device. Key features include Keystore-derived AES local encryption, unified 9-permission management, automated privacy wiping, security audit logging, and developer mode diagnostics.

---

## 2. Mermaid Diagrams

### 2.1 Security Architecture Diagram

```mermaid
graph TD
    Kernel[ApplicationKernel] --> SecurityEngine[SecurityEngine]
    
    subgraph Security & Privacy Platform
        SecurityEngine --> PermManager[CentralizedPermissionManager]
        SecurityEngine --> PrivacyMgr[PrivacyManager]
        SecurityEngine --> EncService[EncryptionService]
        SecurityEngine --> AuditLog[AuditLogger]
        
        PermManager --> CorePermissionEngine[Existing PermissionEngine]
        PrivacyMgr --> SecRepo[SecurityRepository]
        AuditLog --> SecRepo
        EncService --> Keystore[Android Keystore / Storage]
    end
    
    SecurityEngine --> EventBus[EventBus]
    DevCard[SecurityDiagnosticsCard] --> Controller[SecurityController]
    PrivacyUI[PrivacyDashboardView] --> Controller
    Controller --> SecurityEngine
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
    
    class SecurityEngine {
        -String lastSensitiveAction
        +validateAndExecuteSensitiveAction()
        +onInitialize()
    }
    
    class CentralizedPermissionManager {
        -Map~UnifiedPermissionType, UnifiedPermissionStatus~ statusMap
        +getStatus()
        +requestPermission()
        +updatePermissionStatus()
        +grantedCount
        +deniedCount
    }
    
    class EncryptionService {
        -Uint8List key
        +encrypt()
        +decrypt()
        +encryptMap()
        +decryptMap()
    }
    
    class PrivacyManager {
        +getSettings()
        +updateSettings()
        +clearCommandHistory()
        +autoDeleteVoiceLogs()
        +clearTemporaryData()
        +wipeAllUserData()
    }
    
    class AuditLogger {
        +logEvent()
        +getLogs()
    }
    
    class SecurityAuditEntry {
        +String id
        +DateTime timestamp
        +String eventType
        +String description
        +AuditSeverity severity
    }
    
    BaseEngine <|-- SecurityEngine
    SecurityEngine --> CentralizedPermissionManager
    SecurityEngine --> EncryptionService
    SecurityEngine --> PrivacyManager
    SecurityEngine --> AuditLogger
    AuditLogger --> SecurityAuditEntry
```

### 2.3 Permission Flow Diagram

```mermaid
graph TD
    Start([User / Action Request]) --> CheckPerm{CentralizedPermissionManager Status}
    CheckPerm -- Granted --> ExecAction[Execute Sensitive Operation]
    CheckPerm -- Restricted --> BlockRestricted[Block & Log SecurityViolation]
    CheckPerm -- PermanentlyDenied --> BlockPerm[Block & Prompt Device Settings]
    CheckPerm -- Denied --> RequestUser[Request Permission from OS]
    
    RequestUser -- User Approved --> UpdateGranted[Update Status: Granted] --> ExecAction
    RequestUser -- User Denied --> UpdateDenied[Update Status: Denied] --> LogDenial[AuditLogger: PermissionDenied]
```

### 2.4 Threat Model Diagram

```mermaid
graph LR
    subgraph Threat Vector Analysis
        T1[Unauthorized Local File Inspection] --> Mitigation1[AES-256 Keystore Encryption]
        T2[Excessive Permission Abuse] --> Mitigation2[Least Privilege & Centralized Permission Manager]
        T3[Residual Command & Voice Data] --> Mitigation3[Automated Privacy Wiping & Single-Click Data Wipe]
        T4[Silent Risky Action Execution] --> Mitigation4[Audit Logger & Security Violation Event Triggers]
    end
```

### 2.5 Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    participant UI as Application UI / Component
    participant Engine as SecurityEngine
    participant PermMgr as CentralizedPermissionManager
    participant Audit as AuditLogger
    participant Bus as EventBus

    UI->>Engine: validateAndExecuteSensitiveAction("Delete Routine", filesPermission)
    Engine->>PermMgr: getStatus(files)
    
    alt Permission Granted
        PermMgr-->>Engine: Granted
        Engine->>UI: executeActionCallback()
        Engine->>Audit: logEvent("SensitiveActionExecuted")
        Audit->>Bus: publish(sensitiveActionExecuted)
        Engine-->>UI: true (Success)
    else Permission Denied
        PermMgr-->>Engine: Denied
        Engine->>Audit: logEvent("SecurityViolation")
        Audit->>Bus: publish(securityViolation)
        Engine-->>UI: false (Blocked)
    end
```

---

## 3. Core Security Policies

1. **Least Privilege**: Features only access capabilities explicitly required.
2. **On-Device Data Sovereignty**: 100% of command logs, workflows, and preferences are stored locally with zero external telemetry.
3. **Data At Rest Protection**: Sensitive payloads are encrypted via Keystore-backed AES key derivation.
4. **Single-Click Data Wipe**: Users can permanently erase all local application state and audit logs at any time.

---

## 4. Platform API Reference

- **`SecurityEngine`**: `id: engine_security`, enforces action authorization policies.
- **`CentralizedPermissionManager`**: Tracks 9 system permissions (`microphone`, `contacts`, `phone`, `sms`, `calendar`, `camera`, `notifications`, `files`, `location`).
- **`EncryptionService`**: Symmetric payload encryption and decryption.
- **`PrivacyManager`**: Wipes temporary data, command history, and full user data.
- **`AuditLogger`**: Records security audit trails with severity levels (`info`, `warning`, `critical`).
