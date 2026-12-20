# 3. Kullanıcı Senaryoları (User Stories)

Biçim: *"Bir <rol> olarak, <amaç> istiyorum, böylece <fayda>."* Her hikâyenin altında kabul kriterleri (KK) vardır.
Öncelik: **M** = MVP'de zorunlu, **S** = sonraki sürüm.

| ID | Kullanıcı hikâyesi | Öncelik |
|----|--------------------|---------|
| US-01 | Bir ZX kullanıcısı olarak, **sunucuya bağlanma komutlarını** uygulamayı açar açmaz görmek istiyorum, böylece ZX'te ne yazacağımı aramak zorunda kalmam. | M |
| US-02 | Bir ziyaretçi olarak, **son 10 cihaz bağlantısını ve sunulan dosya sayısını** görmek istiyorum, böylece sunucunun çalıştığından emin olurum. | M |
| US-03 | Bir kullanıcı olarak, **demo Google hesabıyla giriş** yapmak istiyorum, böylece kişisel Vault'uma erişirim. | M |
| US-04 | Bir kullanıcı olarak, **canavara dokunup telefonumdan dosya seçmek** istiyorum, böylece dosyam Vault'a yüklenir. | M |
| US-05 | Bir kullanıcı olarak, **yanlış türde dosya** seçtiğimde uyarılmak istiyorum, böylece ZX'in açamayacağı dosyayı yüklemem. | M |
| US-06 | Bir kullanıcı olarak, **Vault'taki dosyalarımı ve silinmelerine kalan gün sayısını** görmek istiyorum, böylece zamanında kullanırım. | M |
| US-07 | Bir kullanıcı olarak, **çıkış yapmak** istiyorum, böylece başka biri telefonumdan Vault'uma erişemez. | M |
| US-08 | İki dilli bir kullanıcı olarak, **arayüz dilini TR/EN arasında değiştirmek** istiyorum. | M |
| US-09 | Hareket hassasiyeti olan bir kullanıcı olarak, **ekran sarsıntısını kapatmak** istiyorum. | M |
| US-10 | Bir kullanıcı olarak, **ekranın altındaki piksel yaratıkları yakalamak** istiyorum, böylece beklerken eğlenirim. | M |
| US-11 | Telefonu stanta yaslayan bir kullanıcı olarak, uygulamayı **yatay ekranda** rahatça kullanmak istiyorum. | M |
| US-12 | Bir kullanıcı olarak, dosyamın **silinmesine 3 gün kala bildirim** almak istiyorum. | S |
| US-13 | Bir kullanıcı olarak, Vault'taki bir dosyayı **elle silmek** istiyorum. | S |
| US-14 | Bir kullanıcı olarak, **başka uygulamadan "Paylaş"** ile dosyayı doğrudan ZX.TR'ye göndermek istiyorum. | S |

## Kabul Kriterleri (MVP)

**US-01** — Giriş ekranında "Spectranet ile bağlan" kartında `%mount 0,"zx.tr"` ve `%load""` komutları açıklamalarıyla görünür.

**US-02** — "Son 10 cihaz bağlantısı" kartında tarih + saat (24 saat) satırları kaydırılabilir listede; altta "Sunulan dosya sayısı" gösterilir.

**US-03** — "Google ile giriş yap"a dokununca hesap seçici diyalog açılır; hesap seçilince ZX Vault ekranına geçilir. "İptal" diyalogu kapatır. Oturum uygulama kapatılıp açılınca korunur; oturum açıkken buton "Vault'a dön" olur.

**US-04** — Canavar kutusuna dokununca sistem dosya seçicisi açılır; geçerli dosya seçilince canavar ısırma animasyonu oynatır, balonda "Ham hum! Dosya mideye (Vault'a) indi!" yazar ve dosya listenin en üstüne 60 gün süreyle eklenir. Dosya seçmeden 3 kez vazgeçilirse canavar şikâyet eder.

**US-05** — Uzantısı `.tap`, `.tpa`, `.sna` dışında olan dosyada balonda "Bunu yiyemem!" yazar, liste değişmez.

**US-06** — "Eklenen dosyalar" listesinde her satırda disket simgesi, dosya adı ve "N gün" bulunur; liste kendi içinde kaydırılır.

**US-07** — Ayarlar → "Çıkış Yap" (yalnızca oturum açıkken görünür) oturumu kapatır ve giriş ekranına döner.

**US-08** — "Dil" menüsünden seçim yapılınca tüm metinler anında değişir; seçim kalıcıdır.

**US-09** — Ayarlar → "Ekran sarsıntısını kapat" işaretliyken canavar bağırdığında ekran sallanmaz; tercih kalıcıdır.

**US-10** — Yaratığa dokununca "YAKALANDI!" etiketi çıkar, "YAKALANAN" sayacı 1 artar, parmakla sürüklenebilir; bırakınca kaçmaya devam eder.

**US-11** — Telefon yan çevrildiğinde giriş ekranındaki kartlar yan yana, Vault'ta canavar solda, dosya listesi sağda yerleşir.
