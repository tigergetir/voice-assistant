# JARVIS - Katkı Sağlama Rehberi (Contributing Guidelines)

JARVIS açık kaynak kodlu, gizlilik merkezli Türkçe sesli asistan projesine katkıda bulunmak istediğiniz için teşekkür ederiz. Projeye katkı sağlamadan önce lütfen aşağıdaki rehberi okuyun.

---

## 1. Kodlama Standartları & Kurallar

- **Clean Architecture & Engine Pattern**: Tüm yeni modüller `BaseEngine` sınıfını türetmeli ve `ApplicationKernel` üzerinde kaydolmalıdır.
- **Gizlilik İlkesi (Privacy First)**: Harici bulut veya üçüncü parti AI servis bağlantısı eklenemez. Tüm veri işleme cihaz içinde kalmalıdır.
- **Lint ve Formatlama**: Kod göndermeden önce `flutter analyze` 0 hata/uyarı vermelidir.
- **Test Kapsamı**: Eklenen her servis veya motor için `test/` altında ilgili birim testleri (Unit test) yazılmalıdır.

---

## 2. Git Branching & Pull Request Modeli

1. **Fork & Branch**:
   - `main` dalından yeni bir feature veya bugfix dalı açın: `feature/sesli-komut-destegi` veya `fix/bellek-sizi-duzeltmesi`.
2. **Commit Mesajları**:
   - Açıklayıcı Türkçe veya İngilizce commit mesajları yazın (örn: `feat(voice): TTS ses hızı kontrolü eklendi`).
3. **Pull Request (PR)**:
   - PR açıklamasına eklenen değişiklikleri, test sonuçlarını ve varsa Mermaid diyagramlarını ekleyin.
