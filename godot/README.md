# Kırık Tuğ · Godot sürümü (savaş denemesi)

Godot 4.8, Compatibility çizicisi. Bu ilk adım: Kavakaltı önünde 40, 60 veya 100 askerlik savaş. Asıl oyun hâlâ üst klasördeki `index.html`.

- `ana.gd`: giriş (dokunmatik, klavye, fare), kamera, kahraman, arayüz, kare/sn ölçümü. Telefon dik tutulursa kamera ve arayüz yan döner.
- `ordu.gd`: askerler. MultiMesh ile topluca çizilir, hareketler `model/hareket.res` dokusundan `kalabalik.gdshaderinc` ile okunur, uzaktakiler sade modele geçer.
- `dunya.gd`: zemin, evler, ağaçlar, ışık, gök, akşam/gece.
- `arac/`: `yap.gd` (tarayıcı denemesinden dışa aktarılan `ham.json` → Godot modelleri), `bak.gd` (ekran görüntüsü), `sim.gd` (savaş dengesi), `index.html` (yayın sayfası).
- Çıktı: `godot --headless --export-release Web` (iş parçacıksız web şablonu).

Gövde, hareket, ev ve ağaçlar: Quaternius (CC0). Kıyafet, zırh ve işaretler bu oyuna özgü. Yazı tipleri: Alegreya, Inter (SIL OFL). Sesler kodla üretildi.

Eksik: yay, at, komutan modu, kalkan, hikâye, kayıt.
