# Kırık Tuğ · Godot sürümü (savaş denemesi)

Godot 4.8, Compatibility çizicisi. Bu ilk adım: Kavakaltı önünde 40, 60 veya 100 askerlik savaş. Asıl oyun hâlâ üst klasördeki `index.html`.

- `ana.gd`: giriş (dokunmatik, klavye, fare), kamera, kahraman, arayüz, kare/sn ölçümü. Telefon dik tutulursa kamera ve arayüz yan döner.
- `ordu.gd`: askerler. MultiMesh ile topluca çizilir, hareketler `model/hareket.res` dokusundan `kalabalik.gdshaderinc` ile okunur, uzaktakiler sade modele geçer.
- `komuta.gd`: komutan modu; kamera, birlik seçme, emirler, birlik kartları.
- `dunya.gd`: zemin, evler, ağaçlar, ışık, gök, akşam/gece.
- `arac/`: `yap.gd` (tarayıcı denemesinden dışa aktarılan `ham.json` → Godot modelleri), `bak.gd` (ekran görüntüsü), `sim.gd` (savaş dengesi), `index.html` (yayın sayfası).
- Çıktı: `godot --headless --export-release Web` (iş parçacıksız web şablonu).

Gövde, hareket, ev ve ağaçlar: Quaternius (CC0). Kıyafet, zırh ve işaretler bu oyuna özgü. Yazı tipleri: Alegreya, Inter (SIL OFL). Sesler kodla üretildi.

## Kurallar

- Kılıç: dokun hafif vuruş (rastgele değişir), basılı tut ağır vuruş. Yay: basılı tut, sürükleyip nişan al, bırak; kafadan vuruş 1,7 kat.
- Kalkan önden gelen vuruşu ve oku keser. Can 5 saniye darbe almazsan yarıya kadar dolar.
- Ölü düşmandan ok: okçudan 4, diğerlerinden 2, en çok 20.
- At: kılıç, yay (gövde nişana döner) ve dörtnala ezme. Mızraklı atlıya 1,7 kat vurur.
- Yay, kalkan ve binicilik duruşları `gorunus-denemesi/araclar/dok.js` içinde hesaplanıp dokuya yazılır; at da orada yumuşatılıp eyerlenir.

## Birlikler

Her ordu kılıçlı, mızraklı, okçu ve atlı birliklerinden oluşur (`Bolum` sınıfı). Emirler: hücum, tut, yürü (çift dokunuşla koş), peşimden.

- Koşan birlik yorulur: yavaşlar, seyrek ve zayıf vurur, 88'den sonra koşamaz.
- Moral kayıpla ve arkadan vuruşla düşer; 20'nin altında birlik bozulup kaçar.
- Mızrak atlıyı durdurur, atlı okçuyu ezer.
- Düşman ordusu yaklaşık yüzde 20 kalabalık.

## Yol haritası

1. Kılıç, yay, kalkan, at, kalabalık savaş (bitti)
2. Komutan modu (bitti, geri bildirim bekleniyor)
3. Dört bölümün ve serbest dünyanın taşınması
4. Kızılova yolu, Bey'in kurtarılması, kendi ordu ve beylik
5. Taht savaşı ve padişahlık
6. Cila: yüzler, ses, müzik, kayıt, telefon uygulaması
