# 5. Proje Kapsamı ve MVP (Minimum Viable Product)

## Ürünün sınanacak temel fikri

> "Kullanıcılar ZX Spectrum'a dosya aktarmak için telefonu bir köprü olarak kullanmak ister mi, ve bu işlemi
> oyunlaştırılmış tek dokunuşluk bir akışla birkaç saniyede tamamlayabilir mi?"

MVP bu hipotezi test etmeye yetecek **en sade** kapsamdır: komutları göster → giriş yap → dosyayı yedir → listede gör.

## Kapsam İçi — MVP Çekirdek Özellikleri (bu sürümde çalışıyor)

| # | Özellik | İlgili hikâye |
|---|---------|---------------|
| 1 | **Server Giriş Ekranı:** Spectranet komutları kartı, son 10 bağlantı listesi, sunulan dosya sayısı | US-01, US-02 |
| 2 | **Demo hesapla giriş / çıkış**, kalıcı oturum | US-03, US-07 |
| 3 | **Dosya yiyen canavar:** sistem dosya seçicisi ile `.tap/.tpa/.sna` yükleme, format doğrulama, ısırma animasyonu | US-04, US-05 |
| 4 | **Vault dosya listesi:** dosya adı + silinmesine kalan gün (60 gün) | US-06 |
| 5 | **Ayarlar ve Dil menüleri:** TR/EN, ekran sarsıntısını kapatma | US-08, US-09 |
| 6 | **Yatay/dikey uyarlanabilir yerleşim** | US-11 |
| 7 | **Oyunlaştırma:** acıkan canavar (20 sn'de bir bağırma + sarsıntı + titreşim), yakalanabilir 7 piksel yaratık ve sayaç | US-10 |

> Not: Oyunlaştırma "olmazsa olmaz" bir işlev değildir, ancak ürünün **ayırt edici kimliği** olduğu ve web
> sürümünde zaten bulunduğu için MVP'ye dahil edilmiştir; teknik maliyeti düşüktür (tek widget).

## Kapsam Dışı (bilinçli olarak sonraki sürümlere bırakılanlar)

| Özellik | Neden ertelendi |
|---------|-----------------|
| Gerçek ZX.TR sunucu API'si ve gerçek Google OAuth | Hipotezi sınamak için demo veri yeterli; veri katmanı değiştirilebilir tasarlandı |
| Dosyanın kendisinin (içeriğinin) sunucuya aktarımı | Sunucu API'sine bağlı |
| Silinmeden önce bildirim (US-12) | Sunucu tarafı süre bilgisi + bildirim izni gerektirir |
| Vault'tan dosya silme (US-13) | Çekirdek akış için gerekli değil |
| "Paylaş" menüsünden dosya alma (US-14) | Ek intent yapılandırması; v1.1 adayı |
| Tablet / katlanabilir özel yerleşimler | Hedef cihaz telefon |

## Yol Haritası

| Sürüm | İçerik |
|-------|--------|
| **v1.0 – MVP** (bu teslim) | Yukarıdaki 7 çekirdek özellik, Android 14+ |
| v1.1 | Gerçek sunucu API'si, dosya içeriğinin yüklenmesi, Paylaş menüsü entegrasyonu |
| v1.2 | Silinme hatırlatma bildirimleri, Vault'tan dosya silme |
| v2.0 | Gerçek Google girişi, yakalanan yaratıklar için kalıcı skor tablosu |

## MVP Başarı Ölçütleri

- Yeni bir kullanıcı uygulamayı açtıktan sonra **30 saniyeden kısa sürede** ilk dosyasını Vault'a yükleyebilmeli.
- Dosya yükleme akışı **en fazla 3 dokunuş** sürmeli (canavar → dosya → onay yok, doğrudan yükleme).
- Yanlış formatlı dosya yüklemeye çalışan kullanıcı %100 uyarılmalı.
