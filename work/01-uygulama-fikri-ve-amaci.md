# 1. Uygulama Fikri ve Amacı

## Uygulama ne işe yarayacak?

ZX.TR Mobil, **ZX Spectrum** bilgisayarlarını **Spectranet** ağ kartı ile ZX.TR sunucusuna bağlayan kullanıcıların
telefonlarından:

1. Sunucuya bağlanmak için gereken Spectranet komutlarını (`%mount 0,"zx.tr"`, `%load""`) görmesini,
2. Sunucunun canlı durumunu (son 10 cihaz bağlantısı, sunulan dosya sayısı) izlemesini,
3. Telefondaki `.tap`, `.tpa`, `.sna` dosyalarını tek dokunuşla kişisel **ZX Vault** alanına yüklemesini,
4. Vault'taki dosyaları ve silinmelerine kalan süreyi takip etmesini

sağlar. Yüklenen dosyalar ZX Spectrum üzerinden Spectranet ile `/zxvault` dizini açılarak doğrudan yüklenir.

## Hangi problemi çözüyor?

| Problem | Bugünkü durum | ZX.TR Mobil ile |
|---------|---------------|-----------------|
| Retro bilgisayara dosya aktarmak zahmetli | Dosya bilgisayara indirilir, SD karta/kasete yazılır, karta takılıp ZX'e götürülür | Telefondan dosya seç → canavara yedir → ZX'te `/zxvault` dizininden yükle |
| İnternetten bulunan oyunlar genelde telefonda | Telefon ile retro makine arasında doğrudan bir yol yok | Telefon, ZX Network sunucusuna dosya bırakan bir "köprü" olur |
| Sunucunun çalışıp çalışmadığı belirsiz | Kullanıcı ZX'i açıp denemeden bilemez | Son bağlantılar ve dosya sayısı uygulamada görünür |
| Komutlar unutuluyor | Forum/dokümantasyon aranır | Bağlantı komutları giriş ekranında kart olarak durur |
| Sunucuda depolama sınırlı | Dosyalar sonsuza kadar birikir | Her dosya 60 gün sonra otomatik kaldırılır, kalan süre listede gösterilir |

## Amaç

- Retro bilgisayar meraklılarının **modern cihazdan eski cihaza dosya aktarımını birkaç saniyeye indirmek**.
- Teknik bir işi (sunucuya dosya yükleme) **eğlenceli ve oyunlaştırılmış** bir deneyime çevirmek: dosyayı ağzına
  bekleyen 8-bit canavar, belli aralıklarla "A Ç I M" diye bağırıp ekranı sallar; ekranın altında kovalamaca
  oynayan piksel yaratıklar yakalanabilir.
- Web sitesindeki görsel kimliği (CL8UDS renk paleti, ZX yazı tipi, piksel çerçeveler) mobilde de korumak.

## Değer Önerisi (tek cümle)

> "Telefonundaki ZX Spectrum oyununu canavara yedir, birkaç saniye sonra gerçek ZX Spectrum'unda oyna."
