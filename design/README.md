# design/ — Arayüz Tasarımı ve Akış Çıktıları

## 1. Hedef platform

| | |
|---|---|
| **Minimum Android sürümü** | **Android 14 (API 34)** — `android/app/build.gradle.kts` → `minSdk = 34` |
| **Hedef SDK** | `targetSdk = max(34, Flutter varsayılanı)` |
| **Form faktörü** | Telefon · dikey (portrait) **ve** yatay (landscape) |
| **Referans cihaz** | Pixel 7 emülatörü, 1080×2400 px, 420 dpi (≈ 412×915 dp), Android 15 (API 35) |
| **Teknoloji** | Flutter 3 / Dart, Material bileşenleri üzerine özel piksel tema |

## 2. Klasör içeriği

| Klasör / dosya | İçerik |
|----------------|--------|
| [`wireframes/wireframe-dikey.png`](wireframes/wireframe-dikey.png) | Tel kafes çizimleri — dikey, 4 ekran, numaralı açıklamalar |
| [`wireframes/wireframe-yatay.png`](wireframes/wireframe-yatay.png) | Tel kafes çizimleri — yatay, 4 ekran |
| [`user-flow/user-flow.png`](user-flow/user-flow.png) | Kullanıcı akışı: uygulamayı açmaktan dosyayı ZX'te çalıştırmaya kadar |
| [`navigation/navigation-map.png`](navigation/navigation-map.png) | Ekranlar arası geçiş haritası + tetikleyici bileşen tablosu |
| [`mockups/dikey/`](mockups/dikey) | Çalışan uygulamanın **dikey** ekran görüntüleri (1080×2400, 11 adet) |
| [`mockups/yatay/`](mockups/yatay) | Çalışan uygulamanın **yatay** ekran görüntüleri (2400×1080, 8 adet) |
| [`mockups/yaklasim-b/`](mockups/yaklasim-b) | Alternatif tasarım yaklaşımı B (Material 3) — dikey + yatay + karşılaştırma tablosu |
| [`src/`](src) | Diyagramların ve wireframe'lerin kaynak dosyaları (HTML/CSS, Python üretici, `render.sh`) |

> Ekran tasarımları, gerçekten çalışan Flutter uygulamasının Android emülatöründen alınmış yüksek çözünürlüklü
> PNG görüntüleridir. Kaynak kod deponun kökündeki `lib/` klasöründedir (Flutter projesi).

## 3. Wireframe (Tel Kafes)

![Wireframe dikey](wireframes/wireframe-dikey.png)
![Wireframe yatay](wireframes/wireframe-yatay.png)

## 4. Kullanıcı Akışı (User Flow)

![User flow](user-flow/user-flow.png)

## 5. Ekran Tasarımları (Mockup)

### 5.1 Yaklaşım A — 8-bit Piksel (uygulanan tasarım)

#### Dikey (Portrait)

| # | Ekran | Görsel |
|---|-------|--------|
| 01 | Server Giriş Ekranı (oturum kapalı) | [01-giris-ekrani.png](mockups/dikey/01-giris-ekrani.png) |
| 02 | Demo Hesap Seçici (Dialog) | [02-hesap-secici.png](mockups/dikey/02-hesap-secici.png) |
| 03 | ZX Vault Dosyaları | [03-zx-vault.png](mockups/dikey/03-zx-vault.png) |
| 04 | Ayarlar açılır menüsü | [04-ayarlar-menusu.png](mockups/dikey/04-ayarlar-menusu.png) |
| 05 | Dil açılır menüsü | [05-dil-menusu.png](mockups/dikey/05-dil-menusu.png) |
| 06 | Android sistem dosya seçicisi (canavara dokununca) | [06-sistem-dosya-secici.png](mockups/dikey/06-sistem-dosya-secici.png) |
| 07 | Dosya yüklendi — “Ham hum!” + ısırma animasyonu | [07-dosya-yuklendi.png](mockups/dikey/07-dosya-yuklendi.png) |
| 08 | Geçersiz dosya — “Bunu yiyemem!” | [08-gecersiz-dosya.png](mockups/dikey/08-gecersiz-dosya.png) |
| 09 | Canavar şikâyeti (3 kez vazgeçince; sarsıntı + titreşim) | [09-canavar-sikayet.png](mockups/dikey/09-canavar-sikayet.png) |
| 10 | Vault — İngilizce arayüz | [10-vault-ingilizce.png](mockups/dikey/10-vault-ingilizce.png) |
| 11 | Çıkış sonrası giriş ekranı | [11-cikis-sonrasi-giris.png](mockups/dikey/11-cikis-sonrasi-giris.png) |

<p>
<img src="mockups/dikey/01-giris-ekrani.png" width="200">
<img src="mockups/dikey/02-hesap-secici.png" width="200">
<img src="mockups/dikey/03-zx-vault.png" width="200">
<img src="mockups/dikey/07-dosya-yuklendi.png" width="200">
</p>

#### Yatay (Landscape)

| # | Ekran | Görsel |
|---|-------|--------|
| 01 | Server Giriş Ekranı — kartlar yan yana | [01-giris-ekrani-yatay.png](mockups/yatay/01-giris-ekrani-yatay.png) |
| 02 | Demo Hesap Seçici (kaydırılabilir dialog) | [02-hesap-secici-yatay.png](mockups/yatay/02-hesap-secici-yatay.png) |
| 03 | ZX Vault — canavar + not solda, liste sağda | [03-zx-vault-yatay.png](mockups/yatay/03-zx-vault-yatay.png) |
| 04 | Ayarlar menüsü | [04-ayarlar-menusu-yatay.png](mockups/yatay/04-ayarlar-menusu-yatay.png) |
| 05 | Dil menüsü | [05-dil-menusu-yatay.png](mockups/yatay/05-dil-menusu-yatay.png) |
| 06 | Sistem dosya seçicisi | [06-sistem-dosya-secici-yatay.png](mockups/yatay/06-sistem-dosya-secici-yatay.png) |
| 07 | Dosya yüklendi | [07-dosya-yuklendi-yatay.png](mockups/yatay/07-dosya-yuklendi-yatay.png) |
| 08 | Vault — İngilizce | [08-vault-ingilizce-yatay.png](mockups/yatay/08-vault-ingilizce-yatay.png) |

<img src="mockups/yatay/01-giris-ekrani-yatay.png" width="420"> <img src="mockups/yatay/03-zx-vault-yatay.png" width="420">

**Yatay yerleşim kuralları:** arka plan geniş görsele (`pc.png`) geçer; oyun alanı ekran yüksekliğinin %20'si
(76–120 dp) olur; giriş ekranında iki kart yan yana (1fr 1fr); Vault'ta canavar kartı + bilgi notu sol sütunda (2/5),
dosya listesi sağ sütunda (3/5); içerik oyun alanının üstündeki bölgede kendi içinde kayar; kamera çentiği tarafında
`MediaQuery.padding` kadar boşluk bırakılır.

### 5.2 Yaklaşım B — Material 3 (alternatif, uygulanmadı)

![Yaklaşım B](mockups/yaklasim-b/yaklasim-b-material.png)

Bottom Navigation (dikey) / Navigation Rail (yatay), Extended FAB, Bottom Sheet ve Navigation Drawer kullanan,
standart Android kalıplarına dayanan alternatif. **Yaklaşım A seçildi** çünkü hedef kitle retro meraklılarıdır ve
piksel kimlik ürünün ayırt edici değeridir; B'deki “komutu kopyala” düğmesi ve kalan süre ilerleme çubuğu sonraki
sürüm iyileştirmesi olarak not edildi (karşılaştırma tablosu görselin altındadır).

## 6. Ekran İçerikleri ve Kullanılan Mobil Arayüz Bileşenleri

### 6.1 Ekran envanteri

| Ekran | İçerik | Bileşenler |
|-------|--------|-----------|
| **A · Server Giriş** | Üst çubuk, birincil eylem butonu, Spectranet komut kartı, son 10 bağlantı kartı + toplam dosya sayısı, oyun alanı | App Bar, Button, CardView ×2, kaydırılabilir liste, Popup Menu ×2, oyun katmanı |
| **B · Demo Hesap Seçici** | Google başlığı + DEMO etiketi, başlık, açıklama, 2 hesap satırı (avatar, ad, e-posta), İptal | Dialog (modal), ListTile benzeri satırlar, CircleAvatar, TextButton |
| **C · ZX Vault** | Hesap adı, canavar kartı (canavar butonu + konuşma balonu + uzantı ipucu), eklenen dosyalar listesi, bilgi notu, oyun alanı | CardView ×2, ImageButton (canavar), Speech bubble, RecyclerView (ListView.builder), Scrollbar |
| **D1 · Ayarlar menüsü** | Server Giriş Ekranı · ZX Vault Dosyaları · Ekran sarsıntısını kapat · Çıkış Yap | Popup Menu, Checkbox, Divider |
| **D2 · Dil menüsü** | Türkçe (TR) · English (EN) | Popup Menu |
| **E · Dosya seçici** | Android sistem ekranı (Storage Access Framework) | Sistem Intent'i (`file_picker`) |
| Geri bildirimler | Hata mesajı, canavar durumu | Snackbar, animasyon (ısırma, sarsıntı), Haptic feedback |

### 6.2 Bileşen listesi (Android karşılıkları)

| Android bileşeni | Flutter karşılığı (kodda) | Nerede | Neden |
|------------------|---------------------------|--------|-------|
| **Toolbar / App Bar** | `_TopBar` (Container + SafeArea + Row) | Tüm ekranlar | Marka, eve dönüş, menü butonları; çentik güvenli alan |
| **Button** (birincil) | `PixelButton(primary: true)` | Giriş ekranı | “Google ile giriş yap” / “Vault’a dön”; basınca 2 dp kayan piksel buton |
| **Popup Menu / Dropdown** | `showMenu` + `_PixelMenuBorder` | Ayarlar, Dil | Az sayıda seçenek; ekranı terk etmeden gezinme |
| **CheckBox** | `Checkbox` (menü içinde) | Ayarlar | Ekran sarsıntısını kapatma (erişilebilirlik) |
| **CardView** | `PixelBox` | Komut, bağlantılar, canavar, dosyalar | İçeriği gruplayan 3 dp çerçeveli piksel kart |
| **RecyclerView** | `ListView.builder` + `Scrollbar` | Eklenen dosyalar | Uzun listeyi tembel (lazy) çizer, kart içinde kayar |
| **ListView** | `ListView` | Son 10 bağlantı | Sabit 10 satırlık kaydırılabilir liste |
| **Dialog (modal)** | `showDialog` + `_AccountPicker` | Hesap seçici | Giriş için hesap seçimi; yatayda kaydırılabilir |
| **ImageButton** | `MonsterBox` (GestureDetector + Semantics) | Vault | Ana eylem; 64 dp dokunma hedefi; ekran okuyucu etiketi “Dosya seç” |
| **CircleAvatar** | `CircleAvatar` | Hesap seçici | Hesabın baş harfleri |
| **Snackbar** | `ScaffoldMessenger.showSnackBar` | Hata durumları | Kısa, engellemeyen hata mesajı |
| **Custom View / Canvas** | `CustomPainter` (`SpritePainter`, disket, kesikli çizgiler) | Oyun alanı, liste | Piksel sanatı çizimi (antialias kapalı) |
| **Touch / Drag gesture** | `GestureDetector` (onPan*) | Yaratıklar | Yakalama ve sürükleme |
| **Back navigation** | `PopScope` | Vault | Sistem geri tuşu Vault → Giriş |
| **System file picker (SAF)** | `FilePicker.pickFile` | Vault | Depolama izni istemeden dosya seçimi |
| **Haptic feedback** | `HapticFeedback.heavyImpact` | Canavar bağırınca | Gürültülü ortamda dokunsal geri bildirim |
| **SharedPreferences** | `shared_preferences` | Veri katmanı | Oturum, dosyalar, dil, sarsıntı tercihi |

> **Bilinçli olarak kullanılmayanlar:** Bottom Navigation, Navigation Drawer ve Floating Action Button yalnızca
> Yaklaşım B'de yer alır. Yaklaşım A'da yalnızca 2 ana ekran olduğu için bu bileşenler yerine üst çubuktaki açılır
> menüler ve canavar butonu (FAB'ın oyunlaştırılmış karşılığı) kullanılmıştır.

### 6.3 Tasarım belirteçleri (design tokens)

| Belirteç | Değer | Kullanım |
|----------|-------|---------|
| `bgSky` | `#A5B7D4` | Ekran zemini |
| `panelBg` | `#9AABC9` | Kart, buton, menü zemini |
| `topbarBg` | `#8FA0BF` | Üst çubuk, durum çubuğu |
| `btnPrimary` | `#FCB08C` | Birincil buton, vurgu |
| `btnHover` | `#EF9D7F` | Basılı durum, canavar bağırması |
| `textDark` | `#20232A` | Metin, 3 dp çerçeve, piksel gölge |
| `rowLine` | `#A597A1` | Liste ayraçları |
| Yazı tipi | ZX Kare (TTF) | Tüm arayüz metni |
| Dokunma hedefi | ≥ 42 dp (canavar 64 dp) | Tüm etkileşimli öğeler |

## 7. Ekranlar Arası Geçişler (Navigation)

![Navigation map](navigation/navigation-map.png)

| # | Kaynak | Tetikleyici | Hedef |
|---|--------|-------------|-------|
| ① | A · Giriş | “Google ile giriş yap” (oturum yok) | B · Hesap Seçici |
| ② | B · Hesap Seçici | Hesap satırı | C · Vault |
| ③ | B · Hesap Seçici | İptal / geri / dışarı dokunma | A · Giriş |
| ④ | A · Giriş | “Vault’a dön” (oturum açık) | C · Vault |
| ⑤ | C · Vault | Logo/başlık · Android geri tuşu | A · Giriş |
| ⑥ | C · Vault | Canavar butonu | E · Sistem dosya seçicisi |
| ⑦ | E · Dosya seçici | Dosya seç / vazgeç | C · Vault (liste yenilenir / sayaç artar) |
| ⑧ | Her ekran | ⚙ Ayarlar | D1 · Ayarlar menüsü |
| ⑨ | D1 · Ayarlar | “Server Giriş Ekranı” · “Çıkış Yap” | A · Giriş |
| ⑩ / ⑪ | D1 · Ayarlar | “ZX Vault Dosyaları” | C · Vault (oturum açık) / B · Hesap Seçici (oturum yok) |
| ⑫ | D1 · Ayarlar | “Ekran sarsıntısını kapat” | Aynı ekran (tercih kaydedilir) |
| ⑬ | Her ekran | “Dil ▾” → TR / EN | Aynı ekran (metinler anında değişir) |
| ⑭ | A · Giriş | Android geri tuşu | Uygulamadan çıkış |

## 8. Kaynak dosyalardan yeniden üretme

```bash
python3 design/src/gen_diagrams.py   # user-flow.html, navigation-map.html
design/src/render.sh                 # tüm HTML kaynaklarını 2x PNG'ye çevirir (Google Chrome gerekir)
```
