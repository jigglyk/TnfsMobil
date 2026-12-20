# 4. Gereksinim Analizi

## 4.1 Uygulamanın ihtiyaç duyduğu veriler

| Veri | Kaynak | Saklama | Not |
|------|--------|---------|-----|
| Demo hesap listesi (id, ad, e-posta, baş harfler) | Uygulama içi sabit veri | — | Gerçek Google hesabı kullanılmaz |
| Aktif oturum (`accountId`) | Kullanıcının hesap seçimi | Yerel depolama (SharedPreferences) | Uygulama yeniden açılınca korunur |
| Yüklenen dosya kayıtları (`owner`, `id`, `name`, `expires`) | Kullanıcının seçtiği dosya | Yerel depolama (JSON) | 60 gün sonra listeden düşer; hesap bazında ayrılır |
| Örnek Vault dosyaları (`id`, `name`, `days`) | `assets/data/files.json` | Uygulama paketi | Sunucu API'si yerine geçen örnek veri |
| Son 10 cihaz bağlantısı (zaman damgası) | Sunucu raporu (MVP'de üretilen örnek) | Bellek | Tarih + saat olarak gösterilir |
| Sunulan dosya sayısı | Sunucu raporu: `90 + örnek + kullanıcı dosyaları` | Hesaplanır | |
| Dil tercihi (`tr`/`en`) | Kullanıcı | Yerel depolama | |
| Ekran sarsıntısı tercihi | Kullanıcı | Yerel depolama | Erişilebilirlik |
| Yakalanan yaratık sayısı | Oyun | Bellek | Oturumluk skor |

> Veri katmanı (`lib/data_service.dart`) web sürümündeki `dataService` ile aynı metotları sunar
> (`listAccounts`, `session`, `login`, `logout`, `report`, `listFiles`, `upload`). Gerçek sunucuya geçişte yalnızca bu
> sınıf bir HTTP istemcisiyle değiştirilir; arayüz kodu değişmez.

## 4.2 İşlevsel Gereksinimler (Functional)

| ID | Gereksinim |
|----|-----------|
| FR-01 | Uygulama açılışta Server Giriş Ekranı'nı göstermelidir. |
| FR-02 | Giriş ekranı Spectranet bağlantı komutlarını ve açıklamalarını göstermelidir. |
| FR-03 | Giriş ekranı son 10 cihaz bağlantısını (tarih, saat) kaydırılabilir listede ve sunulan dosya sayısını göstermelidir. |
| FR-04 | Kullanıcı demo hesap seçici üzerinden giriş yapabilmeli, iptal edebilmelidir. |
| FR-05 | Oturum açıkken giriş butonu doğrudan Vault'a götürmelidir ("Vault'a dön"). |
| FR-06 | Vault ekranı oturumdaki hesabın adını göstermelidir. |
| FR-07 | Canavara dokunulduğunda sistem dosya seçicisi açılmalıdır. |
| FR-08 | Yalnızca `.tap`, `.tpa`, `.sna` uzantılı dosyalar kabul edilmeli; diğerleri reddedilip uyarı gösterilmelidir. |
| FR-09 | Kabul edilen dosya, hesaba bağlı olarak 60 gün geçerlilikle kaydedilmeli ve listenin başına eklenmelidir. |
| FR-10 | Dosya listesi her dosya için ad ve silinmesine kalan gün sayısını göstermelidir. |
| FR-11 | Vault ekranındayken canavar her 20 saniyede bir 2 saniye "A Ç I M" diye bağırmalı, ekran sallanmalı ve cihaz titremelidir. |
| FR-12 | Dosya seçici 3 kez boş kapatılırsa canavar şikâyet mesajı vermelidir. |
| FR-13 | Ayarlar menüsü: Server Giriş Ekranı, ZX Vault Dosyaları, Ekran sarsıntısını kapat, Çıkış Yap (oturum açıkken). |
| FR-14 | Dil menüsü TR/EN seçimi sunmalı, tercih kalıcı olmalıdır. |
| FR-15 | Oyun alanındaki 7 piksel yaratık (4 yürüyen, 3 uçan) birbirini kovalamalı; dokunulan yaratık yakalanmalı, sürüklenebilmeli, sayaç artmalıdır. |
| FR-16 | Android geri tuşu Vault'tan giriş ekranına dönmeli, giriş ekranında uygulamadan çıkmalıdır. |
| FR-17 | Uygulama dikey ve yatay yönde çalışmalı, yatayda iki sütunlu yerleşime geçmelidir. |

## 4.3 İşlevsel Olmayan Gereksinimler (Non-functional)

| ID | Kategori | Gereksinim |
|----|----------|-----------|
| NFR-01 | Platform | Android 14 (API 34) ve üzeri (`minSdk = 34`), telefon form faktörü. |
| NFR-02 | Performans | Yaratık animasyonu 60 FPS hedefli sabit adımlı döngüyle çalışmalı; soğuk açılış < 2 sn (release). |
| NFR-03 | Kullanılabilirlik | Tüm dokunma hedefleri ≥ 42 dp (canavar 64 dp, giriş butonu 46 dp); tek elle kullanılabilir yerleşim. |
| NFR-04 | Erişilebilirlik | Yüksek kontrast (koyu çerçeve #20232A / pastel zemin); sarsıntı kapatılabilir; canavar ve butonlar ekran okuyucu etiketlidir (Semantics). |
| NFR-05 | Uyarlanabilirlik | Dikey/yatay, farklı ekran boyutları ve kesik (notch) alanlarında (SafeArea) düzgün görünmeli; uzun listeler kendi içinde kaydırılmalı. |
| NFR-06 | Yerelleştirme | Tüm arayüz metinleri TR ve EN; tarih biçimi dile göre ("20 Ara 2026" / "20 Dec 2026"). |
| NFR-07 | Gizlilik | Gerçek Google hesabı veya kişisel veri alınmaz; dosya içeriği okunmaz, yalnızca adı kaydedilir; ağ izni gerekmez (MVP). |
| NFR-08 | Güvenilirlik | Yerel depolama bozuk/erişilemezse uygulama bellekte çalışmaya devam etmeli; hatalar kullanıcıya kısa mesajla bildirilmeli. |
| NFR-09 | Sürdürülebilirlik | Veri katmanı arayüzden ayrık (`DataService`); statik analiz (`flutter analyze`) hatasız; widget testi mevcut. |
| NFR-10 | Görsel tutarlılık | Web sürümüyle aynı CL8UDS paleti, ZX yazı tipi ve piksel görseller (`FilterQuality.none`). |

## 4.4 Kullanılan Mobil Cihaz Donanım / Yazılım Özellikleri

| Özellik | Kullanım | Durum |
|---------|----------|-------|
| **Yerel depolama** (SharedPreferences) | Oturum, yüklenen dosya kayıtları, dil ve sarsıntı tercihleri | MVP ✔ |
| **Dosya sistemi / Storage Access Framework** (`file_picker`) | Canavara dokununca sistem dosya seçicisi; ek depolama izni gerektirmez | MVP ✔ |
| **Dokunmatik ekran ve çoklu jest** | Yaratıkları yakalama/sürükleme (pan), menüler, diyaloglar | MVP ✔ |
| **Titreşim motoru (Haptic feedback)** | Canavar bağırdığında güçlü titreşim | MVP ✔ |
| **Yön sensörü / ekran döndürme** | Dikey ↔ yatay yerleşim değişimi | MVP ✔ |
| **Sistem geri tuşu / geri hareketi** | Vault → Giriş ekranı (PopScope) | MVP ✔ |
| **İnternet (HTTP)** | Gerçek ZX.TR sunucu API'sine bağlanma | Sonraki sürüm |
| **Bildirimler** (POST_NOTIFICATIONS, Android 13+) | Dosya silinmeden 3 gün önce hatırlatma | Sonraki sürüm |
| **Paylaşım hedefi (Intent filter)** | Başka uygulamadan "Paylaş → ZX.TR" | Sonraki sürüm |

Kamera ve konum bu uygulamanın amacı için gerekli değildir ve **kullanılmaz** (gereksiz izin istenmez).
