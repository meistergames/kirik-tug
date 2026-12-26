# Kırık Tuğ · Godot sürümü

Godot 4.8, Compatibility çizicisi. Güncel oyun bu: yedi bölüm (hikâye tamam), serbest dünya ve savaş alanı. Üst klasördeki `index.html` eski tarayıcı sürümü.

- `ana.gd`: giriş (dokunmatik, klavye, fare), kamera, kahraman, arayüz, kare/sn ölçümü. Telefon dik tutulursa kamera ve arayüz yan döner.
- `ordu.gd`: askerler. MultiMesh ile topluca çizilir, hareketler `model/hareket.res` dokusundan `kalabalik.gdshaderinc` ile okunur, uzaktakiler sade modele geçer.
- `komuta.gd`: komutan modu; kamera, birlik seçme, emirler, birlik kartları.
- `hikaye.gd`: hikâyenin ortak yanı (konuşma, görev, bir kez görünen ipuçları, kayıt `user://kayit.cfg`) ve birinci bölüm (sahne 1, 3, 5, 6, 7, 8).
- `bolum2.gd`: ikinci bölüm (sahne 10 köy, 11 kamp, 12 hazırlık, 13 savunma).
- `serbest.gd`: üçüncü bölüm, açık dünya (sahne 20): çeteler, hazineler, nam ve rütbe, er meydanı, demirci, gönüllüler, gün döngüsü, harita. Kayıt `dunya/D`.
- `kale.gd`: dördüncü bölüm, Ulukaya kuşatması (sahne 30 karar, 31 koçbaşı, 32 gece, 33 avlu, 34 Alagün). Menüden başlatılırsa deneme ordusu verilir ve kayda işlenmez.
- `kizilova.gd`: beşinci bölüm, Kızılova yolu (sahne 40 geçit, 41 ordugâha kılıkla sızma, 42 zindan, 43 Bey'le atlı kaçış, 44 geçit savunması). `ana.kilik`: 1 düşman kılığında, 2 tanındı.
- `beylik.gd`: altıncı bölüm, Kar Eriyene Kadar. Serbest dünyada (`D.g` 7-9) köy kurma, dilekçe, vergi, Aybike ile düello; sonra bahar savaşı (sahne 50 meclis, 51 öncü, 52 Boran Han). Menüden erken denenirse kayıt `deneme/D` bölümüne yazılır.
- `taht.gd`: yedinci bölüm, Taht (sahne 60 beylerin ordugâhı, 61 meydan savaşı, 62 payitaht sokakları, 63 taht odası, 64 cülus ve sonsöz).
- `ses.gd`: duruma göre müzik (`meydan`, `yol`, `gece`, `cenk`, `culus`), ortam sesi ve savaş uğultusu. Parçalar ve efektler `arac/ses/muzik.py` ile `efekt.py` içinde bestelenip sentezlenir.
- Yüzler `gorunus-denemesi/araclar/sahne.js` içindeki `yuzYap` ile yontulur; göz kırpma ve ağız `kumas.gdshader` içinde (`konusan`, `agiz`). `arac/yuz_bak.gd` yüzlere yakından bakar.
- `ana.hal` → `dunya.hal`: kurulan köyler, kış (`kar.gdshader`), bahar.
- `dunya.gd`: dokuz harita (`kavakalti`, `meydan`, `magara`, `kamp`, `aldag`, `ulukaya`, `kizilova`, `payitaht`, `taht`), duvarlar (`kutular`, `kapi_yol`), ufuktaki dağlar (`dag.gdshader`) ve ortamlar (`ORT`), yağmur, şimşek, ateş.
- `arac/`: `yap.gd` (tarayıcı denemesinden dışa aktarılan `ham.json` → Godot modelleri), `bak.gd` (ekran görüntüsü), `sim.gd` (savaş dengesi), `bolum1.gd` (bölümü kendi kendine oynar: `--fixed-fps 30 -s arac/bolum1.gd -- 0` at, `-- 1` orman), `bolum2.gd` (aynısı ikinci bölüm için), `bolum3.gd` (serbest dünya), `bolum4.gd` (`-- 0` koçbaşı, `-- 1` gece), `bolum5.gd` (`-- 0` Tilbe, `-- 1` Yamaç), `bolum6.gd` (`-- 0` beylik ve kazık, `-- 0 x` yalnız savaş, `-- 1` pusu), `bolum7.gd` (`-- 0`, `-- 1`), `hareket_bak.gd` (hareketleri kare kare gösterir), `ayak.gd` (ayağın kaymadığı hızı ölçer), `konusma_bak.gd` (konuşma kameraları), `kayit.gd` (deneme kaydı ayrı mı), `gecis.gd` ve `gecis5.gd` (serbest dünya ↔ 4. ve 5. bölüm), `yurume.gd` (yürürken kamera dönmesin), `index.html` (yayın sayfası).
- Çıktı: `godot --headless --export-release Web` (iş parçacıksız web şablonu).

Gövde, hareket, ev ve ağaçlar: Quaternius (CC0). Kıyafet, zırh ve işaretler bu oyuna özgü. Yazı tipleri: Alegreya, Inter (SIL OFL). Sesler kodla üretildi. Düğme simgeleri: game-icons.net (CC BY 3.0), `arac/simge.py` ile üretilir. Takılma ölçümü: `arac/takilma_olc.py`.

## Kurallar

- Kılıç: dokun hafif vuruş (rastgele değişir), basılı tut ağır vuruş. Yay: basılı tut, sürükleyip nişan al, bırak; kafadan vuruş 1,7 kat.
- Kalkan önden gelen vuruşu ve oku keser. Can 5 saniye darbe almazsan yarıya kadar dolar.
- Ölü düşmandan ok: okçudan 4, diğerlerinden 2, en çok 20.
- At: kılıç, yay (gövde nişana döner) ve dörtnala ezme. Mızraklı atlıya 1,7 kat vurur. Atlılar biçip geçer, açılır, yeniden saldırır (`gec`); kahramanın atlı vuruşu hızla güçlenir.
- Yay, kalkan ve binicilik duruşları `gorunus-denemesi/araclar/dok.js` içinde hesaplanıp dokuya yazılır; at da orada yumuşatılıp eyerlenir.

- Adımlar hıza uyar (`ADIM`, `yurut`): yürüyüş, tempo, koşu. Yeni yürüyüş hareketi eklenince `ayak.gd` ile ölç.
- Ağır vuruş ve dörtnala çarpma düşmanı yere serebilir. Üç ölüm hareketi darbenin yönüne göre seçilir.
- Konuşurken kamera konuşana döner (`KISILER`, `gorunur`). Zorluk menüden: kolay, normal, zor (`ana.zor`).

## Her bölümden sonra kontrol

Hareket (kayma, geçiş, tekrar), görüntü (yakın plan, ışık, okunurluk), denge (otomatik oyuncu + kayıp sayısı), kamera ve kalabalıkta arayüz.

## Kontroller

Telefon: sol yürü, sağ bak, iki parmak yakınlaştır. Bilgisayar: WASD, fare (tıkla: kilitle), tekerlek yakınlaştır, sol tık vur, sağ tık kalkan, Q yay, E al/konuş, F at, boşluk sıyrıl, 1 2 3 emir, C komuta, M harita.

## Birlikler

Her ordu kılıçlı, mızraklı, okçu ve atlı birliklerinden oluşur (`Bolum` sınıfı). Emirler: hücum, tut, yürü (çift dokunuşla koş), peşimden.

- Koşan birlik yorulur: yavaşlar, seyrek ve zayıf vurur, 88'den sonra koşamaz.
- Moral kayıpla ve arkadan vuruşla düşer; 20'nin altında birlik bozulup kaçar.
- Mızrak atlıyı durdurur, atlı okçuyu ezer.
- Düşman ordusu yaklaşık yüzde 20 kalabalık.

## Yol haritası

1. Kılıç, yay, kalkan, at, kalabalık savaş (bitti)
2. Komutan modu (bitti, geri bildirim bekleniyor)
3. Dört bölümün ve serbest dünyanın taşınması (bitti)
4. Kızılova yolu, Bey'in kurtarılması (bitti); kendi beyliğin ve Han'la bahar savaşı (bitti)
5. Taht savaşı ve padişahlık (bitti)
6. Cila (yüzler, müzik ve sesler, atlı dövüş bitti; kalanlar): yüzler, ses, müzik, kayıt, telefon uygulaması
