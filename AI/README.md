# AI/ — Tasarım ve Geliştirme Sürecinde Kullanılan Yapay Zekâ Promptları

| | |
|---|---|
| **Araç** | Claude Code (Claude Desktop uygulaması, “Code” sekmesi) |
| **Model** | Claude Opus 5.5 (Anthropic) |
| **Kullanım şekli** | Ajan modu: model dosyaları okuyup yazdı, terminal komutları çalıştırdı (Flutter, Android emülatörü, headless Chrome) |
| **Kişisel bilgi** | Promptlardaki kişisel bilgiler (ad, e-posta, okul numarası dışı kimlik bilgileri) bu klasöre yazılmamıştır |

Promptlar kronolojik sırayla, **kullanıcının yazdığı haliyle** aşağıdadır. Her promptun altında yapay zekânın
o prompta karşılık ürettiği çıktılar özetlenmiştir.

---

## Prompt 1 — Web sitesini Android uygulamasına çevirme

> burdaki siteyi dart kullanarak android uygulamasına çevir. sonra simülatörde çalıştıracak bir script yaz. bunları masaüstünde MobilFinal diye bir klasör açarak orda yap.

**Bağlam:** “burdaki site”, dönem içinde hazırlanan ZX.TR web sitesidir (HTML/CSS/JS: `index.html`, `css/site.css`,
`js/app.js`, `js/data.js`, `js/game.js`, `assets/`).

**Yapay zekânın yaptıkları:**

1. Web sitesinin tüm dosyalarını okuyup ekranları, verileri, çevirileri ve oyun mantığını çıkardı.
2. `flutter create --platforms=android` ile Flutter projesi oluşturdu; `shared_preferences` ve `file_picker` paketlerini ekledi.
3. Site varlıklarını (görseller, `files.json`) kopyaladı; WOFF biçimindeki ZX yazı tipini Flutter'ın okuyabildiği TTF'e dönüştürdü.
4. JavaScript kodunu Dart'a çevirdi:
   - `js/data.js` → `lib/data_service.dart` (aynı metot adları; localStorage → SharedPreferences)
   - `translations` / `messages` → `lib/i18n.dart`
   - `js/game.js` → `lib/widgets/critters.dart` (SVG yaratıklar → `CustomPainter` piksel çizimi, 60 FPS döngü)
   - Canavar → `lib/widgets/monster.dart` (sprite sayfası, ısırma animasyonu)
   - Arayüz → `lib/home_page.dart` (üst çubuk, açılır menüler, giriş ekranı, Vault, hesap seçici)
5. `run_android.sh` betiğini yazdı: emülatör yoksa başlatır, açılışını bekler, AVD yoksa oluşturur, uygulamayı derleyip çalıştırır.
6. Emülatörde çalıştırıp ekran görüntüleriyle doğruladı; görülen iki görsel hatayı (buton yüksekliği, ⚙ emojisi) düzeltti; yaratık yakalama için widget testi yazdı.

---

## Prompt 2 — Final teslimi: analiz, tasarım ve GitHub yapısı

> FİNAL TESLİMİ! Notlama aşağıdaki kriterlere göre yapılacaktır:
> GitHub Teslimat Yapısı (TnfsMobil) Tüm proje çıktıları, kendi GitHub hesabınızda oluşturacağınız `TnfsMobil` adlı herkese açık (public) bir depo (repository) üzerinden teslim edilecektir. Depo içerisinde aşağıdaki klasör ve doküman yapısı eksiksiz yer almalıdır:
> A. Proje Analiz ve Planlama Dokümanları (Daha Önce Hazırlanan Çıktılar) Dönem içinde tamamladığınız aşağıdaki analiz adımlarını düzenli bir şekilde (`README.md` dosyasında ve `/work` klasörü altında) repoya ekleyin:
> 1. Uygulama Fikri ve Amacı: Uygulama ne işe yarayacak? Hangi problemi çözüyor?
> 2. Hedef Kullanıcı Kitlesi: Uygulamayı kim, hangi koşullarda (hareket halinde, tek elle, düşük ışıkta vb.) kullanacak?
> 3. Kullanıcı Senaryoları (User Stories): Kullanıcı uygulama içerisinde hangi temel işlemleri gerçekleştirebilecek?
> 4. Gereksinim Analizi: Uygulamanın çalışması için hangi verilere ihtiyaç var? İşlevsel (Functional) ve işlevsel olmayan (Non-functional) gereksinimler nelerdir? Mobil cihazın hangi donanım/yazılım özellikleri (kamera, bildirimler, konum, yerel depolama vb.) kullanılacak?
> 5. Proje Kapsamı ve MVP (Minimum Viable Product): Uygulamanın ilk çalışan sürümünde mutlaka bulunması gereken çekirdek özellikler nelerdir? (Ürünün temel fikrini sınamaya yetecek en sade kapsamı tanımlayın).
>
> B. Arayüz Tasarımı ve Akış Çıktıları (/design klasörü)
> 1. Proje Android 14 (API 34) ve üzeri telefonlara göre hazırlanacaktır.
> 2. Wireframe (Tel Kafes) Çizimleri: Kaba taslak ekran yerleşimleri.
> 3. Kullanıcı Akışı (User Flow): Kullanıcının uygulamaya girişinden hedeflediği işlemi tamamlamasına kadar izlediği adımların diyagramı.
> 4. Ekran Tasarımları (Mockup - En Az 2 Farklı Tasarım Yaklaşımı veya Ana Akış Ekranları): Tüm temel ekranların dikey (Portrait) görünümleri. Tüm temel ekranların yatay (Landscape) görünümleri. Ekran içeriklerinin ve kullanılan temel mobil arayüz bileşenlerinin (Bottom Navigation, Drawer, CardView, RecyclerView, Floating Action Button vb.) listesi.
> 5. Ekranlar Arası Geçişler (Navigation): Hangi butona veya bileşene tıklandığında hangi ekrana geçileceğini gösteren geçiş haritası.
>
> Teslimat Kontrol Listesi (README.md'de “SAGE2002” final sınav teslimi ve okul numarası; work/, design/, AI/ klasörleri; GitHub repo linki) … yukarıdaki direktiflere uyarak devam et.

*(Kontrol listesi maddeleri kısaltılmıştır; tam metin ödev yönergesindedir.)*

**Yapay zekânın yaptıkları:**

1. **Uygulama uyarlamaları:** `minSdk = 34` (Android 14+); dikey kilit kaldırıldı ve yatay yerleşim eklendi
   (iki sütunlu kartlar, alçaltılmış oyun alanı, çentik boşlukları, kaydırılabilir hesap diyalogu).
2. **Gizlilik:** demo hesaplardaki gerçek kişi adı ve e-postası “Demo Kullanıcı / demo@example.com” ile değiştirildi.
3. **`work/`:** proje özeti, uygulama fikri, hedef kitle (personalar + kullanım koşulları), 14 user story ve kabul
   kriterleri, veri / işlevsel / işlevsel olmayan gereksinimler, cihaz özellikleri, MVP ve yol haritası yazıldı.
4. **`design/`:** HTML/CSS ile wireframe'ler (dikey + yatay), Python ile SVG kullanıcı akışı ve navigasyon diyagramları
   üretildi; headless Chrome ile 2x PNG'ye çevrildi. Çalışan uygulamadan emülatörde **11 dikey + 8 yatay** ekran
   görüntüsü alındı (gerçek dosya yükleme, geçersiz dosya ve canavar şikâyeti dahil). Alternatif **Yaklaşım B
   (Material 3)** mockup'ı ve karşılaştırma tablosu hazırlandı. Bileşen listesi ve geçiş tablosu `design/README.md`'ye yazıldı.
5. **`AI/`:** bu dosya.
6. Kök `README.md` ve GitHub'a gönderim.

---

## Yapay zekâ kullanımına dair notlar

- Kod ve dokümanlar yapay zekâ ile üretildi ve çalıştırılarak doğrulandı (`flutter analyze`, `flutter test`,
  emülatörde uçtan uca deneme).
- Diyagramlar ve wireframe'ler bir görsel üretim modeliyle değil, **kodla** (HTML/CSS/SVG) çizildi; kaynakları
  `design/src/` altındadır ve yeniden üretilebilir.
- Mockup görselleri yapay zekânın hayal ettiği ekranlar değil, uygulamanın **gerçek ekran görüntüleridir**
  (Yaklaşım B hariç; o, kodla çizilmiş bir alternatif tasarımdır).
