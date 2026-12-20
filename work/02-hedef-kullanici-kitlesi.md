# 2. Hedef Kullanıcı Kitlesi

## Birincil kitle

**Retro bilgisayar meraklıları** — ZX Spectrum (48K/128K/+2/+3 veya klonları) sahibi olan ve makinesine Spectranet
ağ kartı takmış kullanıcılar. Yaş aralığı geniştir: 1980'lerde ZX ile büyümüş 40+ kullanıcılar ile retro oyun ve
demoscene'e ilgi duyan genç hobi sahipleri.

## İkincil kitle

- Retro oyun geliştiricileri: yazdıkları oyunu gerçek donanımda hızlıca denemek isteyenler.
- Retro bilgisayar kulüpleri / fuar standı görevlileri: ziyaretçilere gösterim yaparken dosya yükleyenler.
- Sunucunun durumunu merak eden topluluk üyeleri (yalnızca giriş ekranını kullanır).

## Personalar

### Persona 1 — "Koleksiyoncu" (46 yaş, mühendis)
- Evde masada bir ZX Spectrum 128K duruyor, Spectranet kartı takılı.
- Forumlarda bulduğu oyunları telefonuna indiriyor.
- **Beklentisi:** Bilgisayar açmadan, telefondan dosyayı ZX'e göndermek.
- **Kullanım koşulu:** Bir eli ZX'in klavyesinde, diğer elinde telefon → **tek elle kullanım**.

### Persona 2 — "Geliştirici" (24 yaş, öğrenci)
- Kendi yazdığı oyunun `.tap` derlemesini sık sık gerçek donanımda deniyor.
- **Beklentisi:** Hızlı yükle–dene döngüsü, dosyaların ne zaman silineceğini bilmek.
- **Kullanım koşulu:** Masa başında, telefon yatay tutulmuş şekilde stanta yaslanmış → **yatay ekran**.

### Persona 3 — "Fuar görevlisi" (35 yaş)
- Retro fuarında stand başında, ayakta ve sürekli hareket halinde.
- **Beklentisi:** Büyük, kolay dokunulan butonlar; kalabalıkta hızlı işlem.
- **Kullanım koşulu:** **Hareket halinde, gürültülü ortam, loş salon ışığı**.

## Kullanım koşulları ve tasarıma etkisi

| Koşul | Tasarım kararı |
|-------|----------------|
| **Tek elle kullanım** (diğer el ZX klavyesinde) | Ana eylem (canavar = dosya seç) ekranın üst yarısında, büyük (64 dp) dokunma alanı; tüm butonlar ≥ 42–48 dp yükseklikte |
| **Hareket halinde / ayakta** | Tek dokunuşla dosya seçimi, onay ekranı yok; hata mesajları kısa ve canavarın konuşma balonunda |
| **Düşük ışık / loş salon** | Yüksek kontrastlı koyu çerçeveler (#20232A) ve açık pastel zemin; kalın piksel yazı tipi |
| **Gürültülü ortam** | Sesli uyarı yerine görsel (ekran sarsıntısı) ve **titreşim (haptic)** geri bildirimi |
| **Hareket hassasiyeti olan kullanıcılar** | Ayarlar menüsünde "Ekran sarsıntısını kapat" seçeneği |
| **Yatay ekran (stand)** | Yatay modda iki sütunlu yerleşim: kartlar yan yana, liste sağda |
| **Türkçe/İngilizce konuşan topluluk** | Üst menüden anında dil değişimi (TR/EN), seçim kalıcı |
