# TnfsMobil — ZX.TR Mobil

> **SAGE2002 Final Sınavı Teslimi**
> **Okul Numarası:** `OKUL_NUMARASI`

ZX.TR Mobil, ZX Spectrum retro bilgisayarlarını **Spectranet** ağ kartıyla ZX.TR sunucusuna bağlayan kullanıcılar
için bir **Android 14+ (API 34)** uygulamasıdır. Telefondaki `.tap` / `.tpa` / `.sna` oyun dosyaları, “dosya yiyen
8-bit canavara” dokunularak **ZX Vault**'a yüklenir; ZX Spectrum'da `/zxvault` dizininden doğrudan çalıştırılır.
Flutter (Dart) ile yazılmıştır ve dönem içinde hazırlanan ZX.TR web sitesinin mobil sürümüdür.

<p>
<img src="design/mockups/dikey/01-giris-ekrani.png" width="190">
<img src="design/mockups/dikey/03-zx-vault.png" width="190">
<img src="design/mockups/dikey/07-dosya-yuklendi.png" width="190">
<img src="design/mockups/yatay/03-zx-vault-yatay.png" width="420">
</p>

## Depo yapısı

| Klasör | İçerik |
|--------|--------|
| [`work/`](work) | **A.** Proje analiz ve planlama dokümanları (fikir, hedef kitle, user story, gereksinimler, MVP) |
| [`design/`](design) | **B.** Wireframe, user flow, dikey + yatay ekran tasarımları, 2. tasarım yaklaşımı, bileşen listesi, navigasyon haritası |
| [`AI/`](AI) | Tasarım ve geliştirme sürecinde kullanılan yapay zekâ promptları |
| [`lib/`](lib) | Flutter / Dart kaynak kodu |
| [`assets/`](assets) | Piksel görseller, ZX yazı tipi, örnek Vault verisi |
| [`test/`](test) | Widget testi |
| [`android/`](android) | Android proje dosyaları (`minSdk = 34`) |
| [`run_android.sh`](run_android.sh) | Emülatörü açıp uygulamayı çalıştıran betik |

---

## A. Proje Analiz ve Planlama (özet — ayrıntılar [`work/`](work) altında)

### 1. Uygulama Fikri ve Amacı → [work/01](work/01-uygulama-fikri-ve-amaci.md)
Retro bilgisayara dosya aktarmak bugün zahmetlidir (bilgisayara indir → SD karta/kasete yaz → ZX'e götür).
ZX.TR Mobil telefonu bir köprüye çevirir: dosyayı canavara yedir, ZX'te `%mount 0,"zx.tr"` ile bağlanıp `/zxvault`
dizininden yükle. Ayrıca bağlantı komutlarını ve sunucunun canlı durumunu (son 10 bağlantı, sunulan dosya sayısı)
gösterir. Teknik bir işi oyunlaştırılmış, eğlenceli bir deneyime çevirir.

### 2. Hedef Kullanıcı Kitlesi → [work/02](work/02-hedef-kullanici-kitlesi.md)
Spectranet kartlı ZX Spectrum sahibi retro meraklıları (birincil), retro oyun geliştiricileri ve kulüp/fuar
görevlileri (ikincil). Kullanım koşulları: **tek elle** (diğer el ZX klavyesinde), **hareket halinde / ayakta**
(fuar standı), **loş ışık** ve **gürültülü ortam**, telefon stanta yaslı **yatay** kullanım. Buna göre ≥ 42 dp dokunma
hedefleri, yüksek kontrast, titreşimli geri bildirim, kapatılabilir ekran sarsıntısı ve yatay iki sütunlu yerleşim seçildi.

### 3. Kullanıcı Senaryoları → [work/03](work/03-kullanici-senaryolari.md)
14 user story (11'i MVP): bağlantı komutlarını görmek, sunucu durumunu izlemek, demo hesapla giriş/çıkış, canavara
dokunup dosya yüklemek, yanlış formatta uyarılmak, Vault listesini ve kalan günleri görmek, dil değiştirmek,
sarsıntıyı kapatmak, yaratık yakalamak, yatay ekranda kullanmak. Sonraki sürüm: silinme bildirimi, dosya silme,
“Paylaş” menüsünden yükleme.

### 4. Gereksinim Analizi → [work/04](work/04-gereksinim-analizi.md)
- **Veri:** demo hesaplar, oturum, yüklenen dosya kayıtları (ad, sahip, son kullanma), örnek Vault dosyaları, son
  bağlantılar, dosya sayısı, dil ve sarsıntı tercihleri.
- **İşlevsel:** 17 gereksinim (FR-01…FR-17) — giriş ekranı, hesap seçimi, dosya seçme/doğrulama/kaydetme, 20 sn'de bir
  acıkan canavar, menüler, yaratık oyunu, geri tuşu, dikey/yatay.
- **İşlevsel olmayan:** Android 14+ (API 34), 60 FPS animasyon, erişilebilirlik, yerelleştirme (TR/EN), gizlilik
  (gerçek hesap/izin yok), güvenilirlik, sürdürülebilirlik, görsel tutarlılık.
- **Cihaz özellikleri:** yerel depolama (SharedPreferences), sistem dosya seçicisi (SAF), dokunmatik jestler, titreşim
  motoru, ekran döndürme, geri tuşu. Planlanan: internet, bildirimler, paylaşım hedefi. Kamera ve konum kullanılmaz.

### 5. Proje Kapsamı ve MVP → [work/05](work/05-kapsam-ve-mvp.md)
Sınanan fikir: *“Telefon, ZX Spectrum'a dosya aktarmak için tek dokunuşluk bir köprü olabilir mi?”* MVP: giriş
ekranı (komutlar + durum), demo giriş/çıkış, canavar ile dosya yükleme + format doğrulama, Vault listesi (60 gün),
dil ve sarsıntı ayarları, dikey/yatay yerleşim, oyunlaştırma. Kapsam dışı: gerçek sunucu API'si ve Google OAuth,
bildirimler, dosya silme.

## B. Arayüz Tasarımı ve Akış (ayrıntılar [`design/`](design) altında)

| Çıktı | Dosya |
|-------|-------|
| Hedef platform | Android 14 (API 34) ve üzeri — [design/README.md](design/README.md) §1 |
| Wireframe | [dikey](design/wireframes/wireframe-dikey.png) · [yatay](design/wireframes/wireframe-yatay.png) |
| User Flow | [design/user-flow/user-flow.png](design/user-flow/user-flow.png) |
| Mockup — dikey | [design/mockups/dikey/](design/mockups/dikey) (11 ekran, 1080×2400) |
| Mockup — yatay | [design/mockups/yatay/](design/mockups/yatay) (8 ekran, 2400×1080) |
| 2. tasarım yaklaşımı | [design/mockups/yaklasim-b/](design/mockups/yaklasim-b) (Material 3: Bottom Nav, FAB, Drawer, Navigation Rail) |
| Bileşen listesi | [design/README.md](design/README.md) §6 |
| Navigasyon haritası | [design/navigation/navigation-map.png](design/navigation/navigation-map.png) |

## Çalıştırma

Gereksinimler: Flutter SDK, Android SDK (emulator + platform-tools), API 34+ bir Android sanal cihazı (AVD).

```bash
./run_android.sh              # emülatörü açar (gerekirse) ve uygulamayı debug modda çalıştırır
./run_android.sh --release    # release modda çalıştırır
./run_android.sh --apk        # yalnızca APK üretir → build/app/outputs/flutter-apk/app-release.apk
AVD_NAME=<avd_adi> ./run_android.sh
```

Doğrulama:

```bash
flutter analyze
flutter test
```

## Kod yapısı

| Dosya | Görev |
|-------|-------|
| `lib/main.dart` | Uygulama girişi, tema |
| `lib/home_page.dart` | Üst çubuk, açılır menüler, giriş ekranı, Vault, hesap seçici, dikey/yatay yerleşim |
| `lib/data_service.dart` | Demo veri katmanı (web sürümündeki `dataService` ile aynı arayüz; SharedPreferences ile kalıcı) |
| `lib/i18n.dart` | TR/EN metinler, tarih biçimi |
| `lib/widgets/critters.dart` | Oyun alanındaki 7 piksel yaratık (kovalamaca, yakalama, sürükleme) |
| `lib/widgets/monster.dart` | Dosya yiyen canavar (sprite + ısırma animasyonu) |
| `lib/widgets/pixel.dart` | Piksel kart (`PixelBox`) ve buton (`PixelButton`) |
| `lib/theme.dart` | CL8UDS renk paleti ve yazı tipi |
