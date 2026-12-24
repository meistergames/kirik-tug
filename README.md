# Kırık Tuğ

Yenilen ordusundan kopmuş bir askerin yeniden ayağa kalkıp yoldaş topladığı, ordu kurduğu ve tahta yürüdüğü aksiyon + strateji oyunu. Hayalî Aldağ Beyliği'nde geçer; adı, dünyası, kişileri ve görselleri özgündür.

## Durum

Tarayıcıda çalışan, sade 3D deneme sürümü. Asıl grafikler için sonraki adım Unity.

- **1. bölüm, Meydandan Sonra:** uyanış, kırık tuğ, iki nöbetçi, atla ya da ormandan kaçış, mağarada Tilbe
- **2. bölüm, Aldağ Düşmedi:** Kavakaltı köyü, gece baskını, köy savunması, tuğun dikilmesi
- **3. bölüm, Serbest Aldağ:** serbest dünya; Kavakaltı köyü, 3 çete kampı, 3 gizli hazine, gezen çeteler, nam, altın, asker toplama, gündüz ve gece
- **4. bölüm, Ulukaya Kalesi:** koçbaşı ya da gece sızma, avlu savaşı, Alagün'le yüzleşme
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
| Ata bin, harita (serbest dünya) | Üstteki düğmeler | F, M |

## Oyunun temel kuralları

- Ordu küçükken kahraman dövüşür, büyüyünce komutan olur; istediğinde yine kendisi savaşır.
- Kılıçta altı hareket vardır, üçüncü vuruş güçlüdür. Ağır vuruş kalkanı kırar.
- Mızrak atlıyı durdurur, atlı okçuyu ezer, okçu piyadeyi yıpratır. Yüksek yer ve arkadan vuruş avantajdır.
- Birliklerin morali ve yorgunluğu vardır. Koşmak yorar, durmak dinlendirir.
- Düşman ölülerinin üzerinden geçince ok toplanır: okçudan 4, diğerlerinden 2, en fazla 20.
- 5 saniye darbe almayan kahramanın canı yavaşça, en fazla yarıya kadar dolar.
- Düşman koyu kızıl giyer ve başında kırmızı işaret taşır; dostlar mavi/yeşil giyer, mavi işaret taşır.
- At üstünde kılıç ve yay kullanılır, kalkan ve kaçınma yoktur. Hız kılıç hasarını %80'e kadar artırır, hızlı at yayayı ezer. Mızraklılar atlıya çok zarar verir.
- Serbest dünyada nam 40 olunca çete reisi (10 asker), 120 olunca bey (20 asker), kale alınınca komutan (30 asker) olunur. Asker, yollardaki gönüllülerden bedava ya da er meydanından altınla bulunur. Her asker günde 1 altın yer; yenilince altının %30'u ve askerlerin yarısı gider.
- İpuçları yalnızca bir kez gösterilir.

## Kodun yapısı

Her şey `index.html` içinde, başlık yorumlarıyla ayrılmış bölümlerdedir: sahne, figür parçaları, birimler, yapay zekâ, kahraman, adım, arayüz, girişler, ses, çizim, 1. bölüm, 2. bölüm, serbest dünya, 4. bölüm.

Tarayıcıda kalan kayıtlar: `kt_hikaye` (kaldığın yer), `kt_b1` ve `kt_b2` (bölüm seçimleri), `kt_dunya` (serbest dünya), `kt_ipucu` (görülen ipuçları).

## Açık işler

- Görsel stil kararı ve Unity'ye geçiş
- Köy savunması ve atlı kovalamaca kolay olabilir
- Gerçek telefonda akıcılık denemesi
- 5. bölüm: Kızılova yolu, zindandaki Bey
- Büyük harita (Unity'de)
