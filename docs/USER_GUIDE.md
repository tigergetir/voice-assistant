# JARVIS v1.0 - Kullanım Kılavuzu (User Guide)

JARVIS, cihazınızda %100 yerel ve gizlilik odaklı çalışan gelişmiş Türkçe sesli asistan platformudur. Bu kılavuz, uygulamanın temel özelliklerini, desteklenen sesli komutları ve gizlilik yönetimini açıklamaktadır.

---

## 1. Uygulama Kurulumu ve İlk Açılış

1. **Uygulamayı Başlatma**: JARVIS simgesine dokunarak uygulamayı açın. İlk açılışta `ApplicationKernel` varsayılan modülleri saniyeden kısa sürede yükleyecektir.
2. **Sistem İzinleri Onayı**:
   - **Mikrofon**: Sesli komut dinleme ve uyanma kelimesi ("Jarvis") algılaması için.
   - **Kişiler & Telefon**: Arama yapabilme ve kişi arama işlemleri için.
   - **SMS & Bildirimler**: SMS gönderme ve gelen bildirimleri sesli okuma için.
   - **Konum**: Yol tarifi ve navigasyon desteği için.
3. **Gizlilik Güvencesi**: JARVIS hiçbir ses kaydını veya kişisel veriyi harici sunuculara göndermez. Tüm veriler cihazınızda şifrelenmiş olarak saklanır.

---

## 2. Desteklenen Sesli Komutlar ve Rutinler

### A. Uygulama Entegrasyonları & Medya
- *"Jarvis, Spotify'ı aç"* -> Spotify uygulamasını açar.
- *"Jarvis, müzik çal"* / *"Müziği duraklat"* -> Medya oynatıcısını kontrol eder.
- *"Jarvis, kamerayı aç"* -> Kamera uygulamasını başlatır.
- *"Jarvis, hesap makinesini aç"* -> Hesap makinesini başlatır.

### B. İletişim (Arama & SMS)
- *"Jarvis, Ahmet'i ara"* -> Kişiler listesinde Ahmet'i bulur ve aramayı başlatır.
- *"Jarvis, Mehmet'e toplantı saat 3'te diye mesaj at"* -> Hazırlanan SMS draftını onay ile gönderir.

### C. Navigasyon & Yol Tarifi
- *"Jarvis, Google Maps'te eve git"* -> Google Maps üzerinde ev koordinatlarına yol tarifi başlatır.
- *"Jarvis, işe navigasyonu aç"* -> İş adresine yönlendirme yapar.

### D. Alarmlar ve Takvim
- *"Jarvis, saat 07:00'ye alarm kur"* -> Sabah 07:00 için tek seferlik alarm oluşturur.
- *"Jarvis, hafta içi her gün 08:00 alarmı oluştur"* -> Hafta içi her gün tekrarlayan alarm tanımlar.
- *"Jarvis, alarmlarımı listele"* -> Mevcut aktif alarmları gösterir.

### E. Otomasyon ve Günlük Rutinler
- *"Jarvis, işe gidiyorum"* -> Sabah işe gidiş rutinini tetikler (Trafik durumu, hava durumu, takvim özeti ve müzik).

---

## 3. Güvenlik ve Gizlilik Paneli

- **İzin Yönetimi**: Ayarlar > Güvenlik sekmesinden mikrofon, kişiler ve konum izin durumlarını anlık olarak takip edebilir, dilediğiniz izni tek tıkla pasife alabilirsiniz.
- **Tüm Verileri Sıfırla (Wipe All Data)**: Gizlilik panelinde bulunan "Verileri Temizle" seçeneği ile geçmiş komut kayıtlarını, yerel tercihleri ve AES şifrelenmiş önbelleği kalıcı olarak siler.
- **Audit Log (Denetim Günlüğü)**: Hassas işlem onaylarını ve erişim geçmişini güvenli log ekranından inceleyebilirsiniz.
