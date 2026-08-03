# JARVIS v1.0 - Kurulum ve Derleme Kılavuzu (Installation Guide)

Bu doküman, JARVIS projesini sıfırdan geliştirmek, derlemek ve cihazlara üretim (Production) paketi olarak yüklemek için gereken tüm adımları içerir.

---

## 1. Geliştirme Ortamı Gereksinimleri

- **Flutter SDK**: `>= 3.9.2`
- **Dart SDK**: `>= 3.9.0`
- **Android Studio / VS Code**: Flutter & Dart eklentileri kurulu.
- **JDK**: OpenJDK 17 veya üstü.
- **Android SDK**: API Level 34 (Android 14 Target SDK).

---

## 2. Proje Kurulumu

```bash
# Repozitörü klonlayın
git clone https://github.com/user/sesli-asistan.git
cd sesli-asistan

# Bağımlılıkları indirin
flutter pub get

# Kod üretecini (build_runner) çalıştırın (gerekiyorsa)
dart run build_runner build --delete-conflicting-outputs
```

---

## 3. Test Paketini Doğrulama

Derleme öncesinde tüm testlerin geçtiğini doğrulayın:

```bash
flutter analyze
flutter test
```

---

## 4. Production Release Build (APK & AAB)

### Release APK Derleme:
```bash
flutter build apk --release --split-per-abi
```
Çıktı dizini: `build/app/outputs/flutter-apk/app-release.apk`

### Release App Bundle (AAB - Play Store) Derleme:
```bash
flutter build appbundle --release
```
Çıktı dizini: `build/app/outputs/bundle/release/app-release.aab`

---

## 5. R8 / Proguard Yapılandırması

Release paketlerinde boyut küçültme ve kod karartma `android/app/proguard-rules.pro` dosyası tarafından otomatik yönetilir. Imzalama key'leri `android/key.properties` dosyasında tanımlanmalıdır.
