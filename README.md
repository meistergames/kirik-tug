# Kırık Tuğ

Yenilen ordusundan kopmuş bir askerin yeniden ayağa kalkıp yoldaş topladığı, ordu kurduğu ve tahta yürüdüğü aksiyon + strateji oyunu. Hayalî Aldağ Beyliği'nde geçer; adı, dünyası, kişileri ve görselleri özgündür.

## Durum

Tarayıcıda çalışan, sade 3D deneme sürümü. Asıl grafikler için sonraki adım Unity.

- **1. bölüm, Meydandan Sonra:** uyanış, kırık tuğ, iki nöbetçi, atla ya da ormandan kaçış, mağarada Tilbe
- **2. bölüm, Aldağ Düşmedi:** Kavakaltı köyü, gece baskını, köy savunması, tuğun dikilmesi
- **Üç ayrı savaş:** Kaçak, Yoldaşlar, Komutan

## Çalıştırma

`index.html` dosyasını tarayıcıda aç. Kurulum gerekmez; three.js 0.160 internetten yüklenir.

## Kontroller

| | Telefon | Bilgisayar |
|---|---|---|
| Yürü | Solda sürükle | WASD |
| Bak | Sağda sürükle | Fare |
| Sessiz yürü | Az sürükle | Shift |
| Vur / ağır vuruş | Kırmızı düğme / basılı tut, bırak | Sol tık / basılı tut, bırak |
| Kalkan, kaçın, silah | Yuvarlak düğmeler | Sağ tık, boşluk, Q |
| Emirler, komutan | Üstteki düğmeler | 1 2 3, C |
| Al / konuş | Ortadaki düğme | E |

## Oyunun temel kuralları

- Ordu küçükken kahraman dövüşür, büyüyünce komutan olur; istediğinde yine kendisi savaşır.
- Kılıçta altı hareket vardır, üçüncü vuruş güçlüdür. Ağır vuruş kalkanı kırar.
- Mızrak atlıyı durdurur, atlı okçuyu ezer, okçu piyadeyi yıpratır. Yüksek yer ve arkadan vuruş avantajdır.
- Birliklerin morali ve yorgunluğu vardır. Koşmak yorar, durmak dinlendirir.
- Düşman ölülerinin üzerinden geçince ok toplanır: okçudan 4, diğerlerinden 2, en fazla 20.
- 5 saniye darbe almayan kahramanın canı yavaşça, en fazla yarıya kadar dolar.
- İpuçları yalnızca bir kez gösterilir.

## Kodun yapısı

Her şey `index.html` içinde, başlık yorumlarıyla ayrılmış bölümlerdedir: sahne, figür parçaları, birimler, yapay zekâ, kahraman, adım, arayüz, girişler, ses, çizim, 1. bölüm, 2. bölüm.

Tarayıcıda kalan kayıtlar: `kt_hikaye` (kaldığın yer), `kt_b1` ve `kt_b2` (bölüm seçimleri), `kt_ipucu` (görülen ipuçları).

## Açık işler

- Görsel stil kararı ve Unity'ye geçiş
- Köy savunması ve atlı kovalamaca kolay olabilir
- Gerçek telefonda akıcılık denemesi
- 3. bölüm: Alagün'ün izinde
