# Görünüş denemesi

Kavakaltı köyünün yeni görünüşü. Modeller ayrı dosyalarda olduğu için sayfa bir web sunucusundan açılmalıdır.

- `sahne.js`: sahne, ışık, kıyafet tasarımı, kontroller
- `insan.glb`, `at.glb`, `dunya.glb`: küçültülmüş modeller
- `araclar/`: modelleri küçülten ve birleştiren betikler

**Kaynak:** Gövde, hareketler, at, ev ve doğa parçaları Quaternius'un CC0 (serbest kullanım) paketlerindendir; OpenGameArt sayfasından indirildi. Kaftan, zırh, miğfer, pelerin, kılıç, mızrak, kalkan, Aldağ işareti ve tuğ bu oyun için tasarlandı.

## Savaş testi

"Savaş testi" düğmesi 20, 40, 60, 80 ve 100 askerle, sonra 60 asker "hafif görüntü" (gölgesiz, düşük çözünürlük) ile yaklaşık 45 saniye ölçüm yapar ve kare/sn tablosu gösterir. Askerler InstancedMesh ile topluca çizilir, hareketler bir dokudan okunur, uzaktakiler sade modele geçer. Asker sadeleştirme: meshoptimizer (MIT).
