# work/ — Proje Analiz ve Planlama Dokümanları

**Proje:** ZX.TR Mobil — ZX Network Spectranet Server istemcisi
**Platform:** Android 14 (API 34) ve üzeri · Flutter / Dart

## Proje Özeti

ZX.TR Mobil, ZX Spectrum retro bilgisayarlarını **Spectranet** ağ kartıyla internete bağlayan kullanıcılar için
hazırlanmış bir Android uygulamasıdır. Kullanıcı telefonundaki `.tap` / `.tpa` / `.sna` oyun ve program dosyalarını
uygulamadaki "dosya yiyen canavara" yedirerek **ZX Vault**'a yükler; ZX Spectrum tarafında `%mount 0,"zx.tr"`
komutuyla sunucuya bağlanıp `/zxvault` dizininden bu dosyaları doğrudan yükler. Kaset, SD kart ya da bilgisayar
aracılığıyla dosya taşıma zahmeti ortadan kalkar.

Uygulama daha önce web sitesi olarak hazırlanan ZX.TR arayüzünün mobil sürümüdür; piksel sanatı (8-bit) görsel
dili, iki dil desteği (TR/EN) ve oyunlaştırılmış etkileşimler (yakalanabilen piksel yaratıklar, acıkınca bağıran
canavar) korunmuştur.

## Dokümanlar

| # | Doküman | İçerik |
|---|---------|--------|
| 1 | [01-uygulama-fikri-ve-amaci.md](01-uygulama-fikri-ve-amaci.md) | Uygulama ne işe yarar, hangi problemi çözer |
| 2 | [02-hedef-kullanici-kitlesi.md](02-hedef-kullanici-kitlesi.md) | Kim, hangi koşullarda kullanır (persona + kullanım bağlamı) |
| 3 | [03-kullanici-senaryolari.md](03-kullanici-senaryolari.md) | User story'ler ve kabul kriterleri |
| 4 | [04-gereksinim-analizi.md](04-gereksinim-analizi.md) | Veri ihtiyacı, işlevsel / işlevsel olmayan gereksinimler, cihaz özellikleri |
| 5 | [05-kapsam-ve-mvp.md](05-kapsam-ve-mvp.md) | Proje kapsamı, MVP çekirdek özellikleri, sonraki sürümler |

*Bütün ai çıktıları elle kontrol edilmiştir.*
