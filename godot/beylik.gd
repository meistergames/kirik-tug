extends RefCounted
# Altıncı bölüm: "Kar Eriyene Kadar". Serbest dünyada beylik kurma (D.g 7-9) ve bahar savaşı (50 meclis, 51 öncü, 52 Boran Han).

const BEY := Vector2(-4.2, -2.6)
const DIV := Vector2(-0.4, 2.6)
const AYB := Vector2(18, 82)
const UCRET := [60, 60, 80]
const VERGI := ["az", "orta", "ağır"]
const GELIR := [8, 16, 26]  # her sabah köy başına
const KAZANC := ["At yetiştiren köy: er meydanında artık atlı tutabilirsin.", "Taş ustaları: askerlerin zırhı sağlamlaştı.", "Avcı köyü: okçu artık yarı fiyatına."]

var hk: Node
var ana: Node
var d3: RefCounted
# beylik
var kurulus = null  # {i, t, dalga}
var kurucu: Array = []
var ayb = null
var duello := false
var dilekci = null
# savaş
var deneme := false
var dalga := 0
var ara := 0.0
var bit := false
var han = null
var yaya := false
var teslim := false
var pusu := 0.0
var bey = null


# ---------- beylik ----------
func hal() -> Dictionary:
	var g: int = d3.D.g
	return {koy = d3.D.koy.duplicate(), kis = g in [7, 8], bahar = g >= 9}


func kur_dunya() -> void:  # serbest.gd her kuruluşta çağırır
	var D: Dictionary = d3.D
	kurulus = null
	kurucu = []
	duello = false
	dilekci = null
	ayb = null
	if D.g < 7:
		return
	d3.kisi("bey", BEY, 1.4, "Idle_Talking_Loop")
	for i in 3:
		if D.koy[i] == 0:
			continue
		var p: Vector2 = d3.KAMP[i].p
		hk.esya_koy("e_kuyu", p.x + 3.4, p.y + 3.6, 0, Basis(Vector3.UP, 0.4))
		d3.kisi("koyluK", p + Vector2(2.0, 3.0), 1.0, "Idle_Talking_Loop")
		d3.kisi("koylu", p + Vector2(3.2, 1.8), -0.6, "Idle_Loop")
		match i:
			0:
				for q in [Vector2(-4.5, -2.5), Vector2(-5.0, 1.0)]:
					var u = d3.kisi("koylu", p + q, 1.2 + q.y * 0.2, "At_Loop")
					u.atl = true
			1:
				hk.esya_koy("e_ors", p.x - 2.6, p.y - 2.2, 0, Basis(Vector3.UP, 0.5))
				d3.kisi("koylu", p + Vector2(-3.4, -1.6), 2.4, "Idle_Loop")
			2:
				hk.esya_koy("e_silahlik", p.x - 3.2, p.y + 1.0, 0, Basis(Vector3.UP, 1.3))
				for q in 3:
					d3.kisi("okcu", p + Vector2(-4.5 + q * 1.5, -2.6), PI, "Idle_Loop")
	if D.g >= 8:
		ayb_cik()
		dilekci_cik()


func ayb_cik() -> void:  # Aybike ve muhafızları taşların önünde bekler
	if d3.D.ayb != 0 or duello or var_mi(ayb):
		return
	ayb = d3.kisi("aybike", AYB, PI, "Idle_Shield_Loop")
	for q in [["okcu", 1.8, 1.2], ["mizrakli", -1.8, 1.2], ["okcu", 3.2, 2.6], ["mizrakli", -3.2, 2.6]]:
		d3.kisi(q[0], AYB + Vector2(q[1], q[2]), PI, "Idle_Loop")


func var_mi(u) -> bool:  # kişi gerçekten sahnede mi; yoksa yanında seçenek çıkmaz
	return u != null and u.olu == 0 and u in ana.ordu.l


func koy_say() -> int:
	return d3.D.koy[0] + d3.D.koy[1] + d3.D.koy[2]


func dilekci_cik() -> void:
	var D: Dictionary = d3.D
	if D.g == 8 and dilekci == null and D.div < mini(4, 1 + koy_say()):
		dilekci = d3.kisi(["koylu", "koyluM", "dusman", "koyluK"][D.div], DIV + Vector2(0, 1.2), PI, "Idle_Talking_Loop")


func liste() -> Array:  # [ad, bitti, görev yazısı, yer]
	var D: Dictionary = d3.D
	var l := []
	if D.div < 1 + koy_say() and D.div < 4:
		l.append(["Halkı dinle (%d/4)" % D.div, false, "Dilekçeyi dinle", DIV])
	for i in 3:
		var ad: String = d3.KAMP[i].kisa
		var az: bool = D.altin < UCRET[i]
		l.append(["%s köyünü kur" % ad, D.koy[i] == 1, "Altın bul %d/%d · çete yen" % [D.altin, UCRET[i]] if az else "%s: köy kur (%d altın)" % [ad, UCRET[i]], yakin_cete() if az else d3.KAMP[i].p])
	if D.div >= 1 + koy_say() or D.div >= 4:
		l.append(["Halkı dinle (%d/4)" % D.div, D.div >= 4, "Dilekçeyi dinle", DIV])
	l.append(["Aybike Hatun’la ittifak", D.ayb == 1, "Karaçam’ın hatunuyla görüş", AYB])
	var a: int = d3.say("atli")
	l.append(["8 atlın olsun (%d/8)" % a, a >= 8, "Er meydanında atlı tut (%d/8)" % a, d3.ERM])
	var n: int = d3.er_say()
	l.append(["35 askerin olsun (%d/35)" % n, n >= 35, "Asker topla (%d/35)" % n, d3.ERM])
	return l


func yakin_cete():
	var h := Vector2(ana.h.x, ana.h.z)
	var c = null
	for l in d3.cete:
		for u in d3.canli(l):
			if c == null or h.distance_to(Vector2(u.x, u.z)) < h.distance_to(c):
				c = Vector2(u.x, u.z)
	return c


func gorev() -> Array:
	match int(d3.D.g):
		7: return ["Bey’le konuş", BEY]
		8:
			if kurulus:
				return ["Kurucuları koru", d3.KAMP[kurulus.i].p]
			if duello:
				return ["Aybike Hatun’u yen", ayb]
			for q in liste():
				if not q[1]:
					return [q[2], q[3]]
			return ["Bey’e hazır olduğunu söyle", BEY]
		9: return ["Tuğun altında orduyu topla", d3.TUG]
	if d3.D.g == 10:
		if d3.er_say() < 25:
			return ["Payitaht yolu için asker topla (%d/25)" % d3.er_say(), d3.ERM]
		return ["Payitahta yürü: kuzey yolu", d3.KUZ]
	return ["Ülken huzurda. Dilediğin gibi dolaş", null]


func etki(p: Vector2) -> Array:
	var D: Dictionary = d3.D
	if D.g < 7 or kurulus or duello:
		return []
	if p.distance_to(BEY) < 2.6:
		return [BEY, "Bey’le konuş", bey_kon]
	if D.g == 9 and p.distance_to(d3.TUG) < 3:
		return [d3.TUG, "Savaşa çık", func():
			d3.kaydet()
			hk.kara("Ordun meydana yürüdü.\nHer şeyin başladığı yere.", func(): hk.basla(50), 2.2)]
	if D.g == 10 and p.distance_to(d3.KUZ) < 5 and d3.er_say() >= 25:
		return [d3.KUZ, "Payitahta yürü", func():
			d3.kaydet()
			hk.kara("Ordun payitahta yürüdü.", func(): hk.basla(60), 2.0)]
	if D.g != 8:
		return []
	if p.distance_to(DIV) < 2.4:
		return [DIV, "Dinle", dilekce] if var_mi(dilekci) else [DIV, "Vergiyi ayarla", vergi]
	if D.ayb == 0 and p.distance_to(AYB) < 3.4 and var_mi(ayb):
		return [AYB, "Konuş", ayb_kon]
	for i in 3:
		if D.koy[i] == 0 and p.distance_to(d3.KAMP[i].p) < 4:
			return [d3.KAMP[i].p, "Köy kur · %d altın" % UCRET[i], func(): koy_kur(i)]
	return []


func bey_kon() -> void:
	var D: Dictionary = d3.D
	var B := "Bey"
	if D.g == 7:
		hk.konus([[B, "Kar yolları kapattı. Han da bekliyor, biz de. Ama biz boş beklemeyeceğiz."],
			[B, "Beylik üç şeydir: ekmek veren köy, sözü dinleyen halk, sırtını dayayacak bir komşu."],
			[B, "Çeteleri dağıttığın yerler boş duruyor. Söğüt Deresi, Taşocağı, Kara Geçit. Oralara ocak kur."],
			[B, "Kuzeydeki taşlarda Karaçam’ın hatunu Aybike seni bekliyor. Kolay kimseye baş eğmez."]], null, func():
				D.g = 8
				d3.kaydet()
				dilekci_cik()
				ayb_cik()
				hk.soyle("Haritada kışın işlerini görebilirsin.", 4))
		return
	if D.g == 8:
		var ek := ""
		for q in liste():
			if not q[1]:
				ek = q[0]
				break
		if ek != "":
			hk.konus([[B, "Kar daha kalkmadı. Sıradaki iş: %s." % ek]])
			return
		hk.konus([[B, "Dereler çağlıyor, duydun mu? Kar gidiyor."], ["Tilbe", "Gözcüler döndü. Han geçitten iniyor."], [B, "Kışı iyi kullandın. Ben olsam bu kadarını yapamazdım."]], null, func():
			hk.kara("Kar eridi.\nAldağ yeşerdi.", func():
				D.g = 9
				d3.kaydet()
				hk.basla(20), 2.2))
		return
	hk.konus([[B, "Hangi meydanda karşılayacağını biliyorsun. O gece düştüğümüz yerde." if D.g == 9 else "Bozkır sustu. Şimdi bütün beyler sana bakıyor."]])


func vergi() -> void:
	var D: Dictionary = d3.D
	var l := []
	for i in 3:
		l.append(["%s: köy başına %d altın%s" % [["Az", "Orta", "Ağır"][i], GELIR[i], ", halk sevinir" if i == 0 else (", halk söylenir" if i == 2 else "")], func():
			D.ver = i
			d3.kaydet()
			ana.haber("Vergi: %s" % VERGI[i])])
	hk.konus([["Divan", "Halkın memnuniyeti: %d. Vergi şimdi: %s. Her sabah toplanır; gün beş dakika sürer." % [D.sad, VERGI[D.ver]]]], l)


func halk(n: int) -> void:
	d3.D.sad = clampi(int(d3.D.sad) + n, 0, 100)


func dilekce() -> void:
	var D: Dictionary = d3.D
	var son := func(altin: int, sad: int, nam: int, m: Array, er := ""):
		D.altin = maxi(0, int(D.altin) + altin)
		halk(sad)
		D.div += 1
		if er != "":
			for i in 2:
				if d3.er_say() < d3.rutbe()[2]:
					d3.er_ekle(er, DIV.x - 1 + i * 2, DIV.y - 1)
		d3.kazan(0, nam)
		ana.ordu.sil(dilekci)
		dilekci = null
		hk.konus([m, ["Divan", "%sHalkın memnuniyeti %d." % ["%+d altın. " % altin if altin else "", D.sad]]])
		dilekci_cik()
	var para := func(n: int, f: Callable) -> Callable:
		return func():
			if D.altin < n:
				hk.konus([["Divan", "Kesede %d altın yok." % n]])
			else:
				f.call()
	match int(D.div):
		0: hk.konus([["Değirmenci", "Beyim, değirmenin taşı çatladı. Buğday var, un yok. Çocuklar kavurga yiyor."]], [
			["Yeni taş al (30 altın)", para.call(30, func(): son.call(-30, 14, 4, ["Değirmenci", "Allah razı olsun. İlk ekmek senin."]))],
			["Askerler yeni taş yontsun", func(): son.call(0, 6, 0, ["Değirmenci", "Biraz eğri oldu ama dönüyor."])],
			["Bahara kadar idare edin", func(): son.call(0, -12, 0, ["Değirmenci", "…Peki Beyim."])]])
		1: hk.konus([["İki kardeş", "Babamız öldü, bir tarla kaldı. O diyor benim, ben diyorum benim."]], [
			["Tarlayı ortadan böl", func(): son.call(0, 6, 6, ["Büyük kardeş", "Yarım tarla, tam kardeş. Doğru söze ne denir."])],
			["Tarla büyüğün; küçük, iki arkadaşıyla orduma gelsin", func(): son.call(0, 0, 0, ["Küçük kardeş", "Kılıç tutmayı çapadan iyi bilirim zaten."], "mizrak")],
			["Tarla beyliğin olsun", func(): son.call(40, -14, -5, ["Küçük kardeş", "Eski beyler de böyle yapardı."])]])
		2: hk.konus([["Kaçak akıncı", "Han’ın ordusundan kaçtım. Karda üç gün yürüdüm. Öldürecekseniz sıcak bir yerde öldürün."]], [
			["Atı da kılıcı da var, orduma katılsın", func(): son.call(0, -5, 4, ["Akıncı", "Han’ın ordugâhını avucum gibi bilirim. Bir arkadaşım daha var."], "atli")],
			["Köyde kalsın, toprak işlesin", func(): son.call(0, 8, 2, ["Akıncı", "Toprak mı? Bana mı?"])],
			["Ulukaya’da zindana atın", func(): son.call(0, 0, 8, ["Akıncı", "En azından çatısı var."])]])
		3: hk.konus([["Kadınlar", "Yukarı köylerde ekmek bitti Beyim. Kar daha on gün kalkmaz."]], [
			["Ambarı aç (50 altın)", para.call(50, func(): son.call(-50, 20, 10, ["Kadınlar", "Bu kışı torunlarımıza anlatacağız."]))],
			["Askerin tayınını yarıya indirip paylaş", func(): son.call(0, 10, 0, ["Yamaç", "Karnımız guruldar ama kimse ses etmez."])],
			["Herkes kendi başının çaresine baksın", func(): son.call(0, -18, 0, ["Kadınlar", "Tuğ da ısıtmıyormuş demek."])]])


func koy_kur(i: int) -> void:
	var D: Dictionary = d3.D
	if D.altin < UCRET[i]:
		hk.konus([["Koca Demir", "Kereste, taş, tohum… %d altın ister. Kesede %d var." % [UCRET[i], D.altin]]])
		return
	D.altin -= UCRET[i]
	d3.kaydet()
	kurulus = {i = i, t = 5.0, dalga = 0}
	var p: Vector2 = d3.KAMP[i].p
	for q in 5:
		var a := q * 1.25
		var u = d3.kisi(["koylu", "koyluK", "koyluM"][q % 3], p + Vector2(sin(a), cos(a)) * 3.0, a + PI, "Idle_Talking_Loop" if q % 2 else "Idle_Loop")
		kurucu.append(u)
	hk.konus([["Kurucular", ["Beş ocak geldik Beyim. Dere var, ot var. At da yetişir burada.", "Bu taşlardan kale olur, ev haydi haydi olur.", "Ormanı biliriz. Yayımızı da getirdik."][i]], ["Elçin", "Dumanı gören gelir. Kışın aç kurt çok, hele iki ayaklısı."]])


func kurulus_adim(dt: float) -> void:
	if d3.yakin:
		return
	kurulus.t -= dt
	if kurulus.t > 0:
		return
	var i: int = kurulus.i
	var p: Vector2 = d3.KAMP[i].p
	if kurulus.dalga < 2:
		var a := randf() * TAU
		for k in 20:
			a = randf() * TAU
			if (p + Vector2(sin(a), cos(a)) * 27).length() < 100:
				break
		var q := p + Vector2(sin(a), cos(a)) * 27
		var n: int = 5 + i + kurulus.dalga * 2
		for k in n:
			var u = d3.eskiya([0, 1, 0, 2, 3 if kurulus.dalga else 0][k % 5], q.x + (k % 4 - 1.5) * 1.9, q.y + k / 4 * 1.9)
			u.nobet = false
			u.far = 1
			u.b.emir = "saldir"
			u.b.kos = true
		kurulus.dalga += 1
		kurulus.t = 3.0
		ana.cal("boru", 0, 0, 0)
		hk.soyle("Yağmacılar! Kurucuları koruyun!" if kurulus.dalga == 1 else "Bir kol daha geliyor!", 3)
		return
	kurulus = null
	var D: Dictionary = d3.D
	hk.kara("Günler geçti.\n%s’nda ocaklar tütüyor." % d3.KAMP[i].kisa if i == 1 else "Günler geçti.\n%s’%s ocaklar tütüyor." % [d3.KAMP[i].kisa, ["nde", "", "te"][i]], func():
		D.koy[i] = 1
		D.nam += 15
		halk(8)
		D.yer = [p.x, p.y + 1.0]
		d3.kaydet()
		hk.basla(20)
		hk.sonra(1.2, func(): hk.soyle(KAZANC[i], 5)), 2.0)


func gelir() -> int:  # bu sabahın vergisi
	return 0 if d3.D.g < 8 or d3.D.sad < 25 else GELIR[d3.D.ver] * koy_say()


func sabah() -> void:  # vergi ve halk
	var D: Dictionary = d3.D
	if D.g < 8 or koy_say() == 0:
		return
	halk([5, 0, -7][D.ver])
	if D.sad < 25:
		hk.soyle("Halk vergi vermedi. Sokakta adın kötü anılıyor.", 4)
		return
	D.altin += gelir()


# ---------- düello ----------
func seyret(v: bool) -> void:  # askerler kenarda izler
	for u in ana.ordu.l:
		if u.tak or u.olu > 0 or u.ad in ["köylü", "gönüllü"] or u == bey:
			continue
		if v:
			u.hv = false
			u.hz = 0
			u.sabit = "At_Loop" if u.atl else "Idle_Loop"
		else:
			u.sabit = ""


func ayb_kon() -> void:
	var A := "Aybike Hatun"
	hk.konus([[A, "Tuğ taşıyan er sensin demek. Boyun anlattıklarından kısa."], ["Sen", "Han baharda iniyor. Aldağ düşerse sıra Karaçam’da."],
		[A, "Biliyorum. Ama atlılarımı, kılıç tutmayı bilmeyen birinin arkasına dizmem."]], [
		["“O hâlde kılıcımı sına.”", duello_bas], ["“Hazır olunca dönerim.”", func(): pass]])


func duello_bas() -> void:
	if ana.atli:
		ana.at_birak()
		d3.birlik_bin(false)
	ana.ordu.sil(ayb)
	var h = ana.h
	h.can = 100
	h.x = AYB.x
	h.z = AYB.y - 6
	h.a = 0
	ana.cy = 0
	ana.silah = "kilic"
	var n := 0
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0 and not u.ad in ["köylü", "gönüllü"]:
			u.x = h.x + (n % 8 - 3.5) * 1.7
			u.z = h.z - 6 - n / 8 * 2.0
			u.a = 0
			n += 1
	seyret(true)
	ayb = d3.eskiya(0, AYB.x, AYB.y, {t = "aybike", can = 62.0, guc = 1.6, a = PI})
	ayb.nobet = false
	ayb.reis = true
	ayb.ad = "Aybike Hatun"
	ayb.b.emir = "saldir"
	duello = true
	hk.boss = ayb
	hk.emirli = false
	ana.cal("boru", 0, 0, 0)


func duello_adim() -> void:
	var ye: bool = ayb.can < 14 or ayb.olu > 0
	if not ye and ana.h.can > 24:
		return
	duello = false
	hk.boss = null
	hk.emirli = true
	ana.ordu.sil(ayb)
	seyret(false)
	ayb = d3.kisi("aybike", AYB, PI, "Idle_Loop")
	ana.h.can = 100
	if ye:
		d3.D.ayb = 1
		d3.kazan(0, 25)
		hk.konus([["Aybike Hatun", "Yeter! Kolum uyuştu. Uzun zamandır böyle dövüşmemiştim."], ["Aybike Hatun", "Karaçam yanında. Borular çalınca oradayım."]])
	else:
		hk.konus([["Aybike Hatun", "Dur. Ölünü istemiyorum, daha iyisini istiyorum."], ["Aybike Hatun", "Kalkanını erken indiriyorsun. Dinlen, yine gel."]])


func adim_dunya(dt: float) -> void:
	if d3.D.g == 8 and not duello and d3.D.ayb == 0 and not var_mi(ayb):
		ayb_cik()
	if kurulus:
		kurulus_adim(dt)
	elif duello:
		duello_adim()


# ---------- savaş ----------
func kur(s: int) -> void:
	dalga = 0
	ara = 6.0
	bit = false
	han = null
	yaya = false
	teslim = false
	pusu = 0
	bey = null
	d3 = hk.d3
	d3.yukle()
	deneme = d3.D.g != 9
	ana.hal = {bahar = true}
	ana.harita("meydan")
	ana.dunya.ortam({50: "aksam", 51: "safak", 52: "gun"}[s])
	ana.hazirla(0, -60 if s == 50 else -46, 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = true
	ana.tug = s > 50
	ana.surun = false
	ana.okum = 20
	ana.ordu.at_var = s > 50
	ana.ordu.ax = 4.0
	ana.ordu.az = -50.0
	ana.ordu.aa = 0
	hk.at_izin = s > 50
	hk.yaz({n = s})
	d3.guc()
	if deneme:
		ana.kG = 1.5
		ana.yG = 1.5
		ana.zG = 0.6
	# o geceden kalanlar
	for q in [[-7.0, -24.0, 0.12], [9.0, -14.0, -0.2], [-12, -8, 0.3]]:
		hk.esya_koy("e_mizrakK", q[0], q[1], -0.1, Basis(Vector3.BACK, q[2]))
		hk.esya_koy("e_kalkanM", q[0] + 0.5, q[1], 0.1, Basis(Vector3.RIGHT, 0.2))
	call("s%d" % s)


func s50() -> void:
	ana.dunya.ates_koy(0, -55, 1.0, 0.0, true)
	var l := [["tilbe", -2.2, -56.2, 1.0], ["yamac", -2.6, -54.2, 1.6], ["elcin", 2.4, -54.0, -1.8], ["demir", 2.7, -56.0, -1.2], ["aybike", 0.9, -52.6, PI], ["bey", -0.9, -52.5, PI]]
	for q in l:
		var u = ana.ordu.kisi(0, q[0], 0, q[1], q[2], q[3])
		u.ad = "köylü"
		u.sabit = "Idle_Talking_Loop" if q[0] in ["elcin", "bey"] else "Idle_Loop"
		u.boy = {demir = 1.16, tilbe = 0.94}.get(q[0], 1.0)
	for i in 16:
		var u = ana.ordu.kisi(0, ["kilicli", "mizrakli", "okcu"][i % 3], 0, -14 + i * 1.9, -66 + (i % 3) * 1.6, 0.0)
		u.ad = "köylü"
		u.sabit = "Idle_Loop"
	hk.perde_ac("Bahar.\nAynı meydan.", 2.2)
	var kaz: bool = deneme or d3.D.koy[1] == 1
	hk.sonra(1.2, func():
		hk.konus([["Tilbe", "Geçen sefer şurada, çamurun içinde yatıyordum."], ["Sen", "Ben biraz ötende. Tuğun yanında."],
			["Elçin", "Han’ın ordusu yarın sabah burada. Geçitten on bin kişi geçemez, ama geçen kısmı yine de bizden kalabalık."],
			["Aybike Hatun", "Karaçam okçuları sol kanatta. Gerisini sen söyle."], ["Bey", "Ben o gece plan yapmadım, cesarete güvendim. Aynı hatayı yapma."]], [
			["Kazık ve hendek: Han’ın atlıları önümüzde kırılsın", func(): plan(0, ["Koca Demir", "Taşocağı ustaları sabaha yetiştirir." if kaz else "Sabaha yetiştiririz."])],
			["Atlılarımızı ormana sakla: savaş kızışınca arkadan vursunlar", func(): plan(1, ["Yamaç", "Batıdaki çamlar sık. Boru duyunca çıkarız."])]]))


func plan(k: int, m: Array) -> void:
	hk.yaz({plan = k})
	hk.konus([m], null, func(): hk.kara("Şafak.", func(): hk.basla(51), 1.8))


func ordu(kalan := {}) -> void:
	d3.yoldas(0, -50, true)
	if d3.er.is_empty() == false:
		d3.er = {}
	var n: Dictionary = kalan if kalan.size() else ({mizrak = 10, kilic = 9, okcu = 9, atli = 8} if deneme else d3.D.er)
	var gizli: bool = hk.al("plan", 0) == 1 and hk.as_ == 51
	for t in n:
		for i in n[t]:
			var u = d3.er_ekle(t, {mizrak = -5.0, kilic = 5.0, okcu = 0.0, atli = 13.0}[t] + (i % 5 - 2) * (2.3 if t == "atli" else 1.4), {okcu = -52.0}.get(t, -45.5) - i / 5 * (3.0 if t == "atli" else 1.5))
			if t == "atli" and gizli:
				u.x -= 47
				u.z += 30
	# Karaçam okçuları ve köylüler
	var k = ana.ordu.grup(0, -13, -48)
	k.ad = "Karaçam"
	k.ofs = Vector2(9.5, -4.0)
	ana.ordu.ekle(k, "aybike", 0, -13, -45, {ad = "Aybike", can = 34.0, guc = 1.7})
	for i in 7:
		ana.ordu.ekle(k, "okcu", 2, -16 + i % 4 * 1.5, -48 - i / 4 * 1.5, {can = 7.5})
	var m = ana.ordu.grup(0, 0, -47)
	m.ad = "Köylüler"
	m.ofs = Vector2(0, 2.4)
	for i in 8:
		ana.ordu.ekle(m, "koyluM", 1, (i - 3.5) * 1.4, -43, {can = 9.0})
	for b in ana.ordu.bl:
		if b.tak == 0 and b.u.size():
			var o: Vector2 = ana.ordu.orta(b)
			b.x = o.x
			b.z = o.y
			b.fa = 0
			ana.ordu.emir(b, "tut")
	if gizli and d3.er.has("atli"):
		d3.er.atli.fa = 1.2
	hk.emirli = true


func dusman(l: Array, z: float) -> void:  # [tip, sayı, x]
	for q in l:
		var b = ana.ordu.bolum(1, q[0], q[1], q[2], z + (6.0 if q[0] == 2 else 0.0))
		b.emir = "saldir"
		b.bek = -1


func kalan() -> Array:
	return ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0 and not u.kacti and u.sabit == "")


func s51() -> void:
	ordu()
	if hk.al("plan", 0) == 0:
		for i in 14:
			hk.esya_koy("e_kazik", -19.5 + i * 3.0, -31 + (i % 2) * 0.8, 0, Basis.IDENTITY)
	hk.gorev_ver("Meydanı tut")
	hk.perde_ac("", 0.3)
	hk.sonra(0.4, func():
		hk.soyle("Bu sefer tuğ düşmeyecek!", 4)
		ana.cal("boru", 0, 0, 2)
		hk.ipucu("meydan", "Komuta ile orduyu yukarıdan diz; tepeden inerler", "C ile orduyu yukarıdan diz; tepeden inerler"))


func s52() -> void:
	ordu(hk.al("kalan", {}))
	hk.gorev_ver("Boran Han’ı yen")
	hk.perde_ac("Öğleye doğru tepede\nkara sancak göründü.", 2.0)
	hk.sonra(0.4, han_cik)


func han_cik() -> void:
	ana.cal("boru", 0, 0, 3)
	var ver: bool = hk.al("togrul", "ver") == "ver"
	dusman([[0, 8, -6.0], [0, 8, 7.0], [1, 8, 0.0], [2, 6, 0.0]] + ([] if ver else [[3, 7, 18.0]]), 8)
	han = ana.ordu.kisi(1, "han", 3, 0, 17, PI)
	han.kl = "At_Loop"
	han.ad = "Boran Han"
	han.reis = true
	han.boy = 1.12
	han.can = 90.0
	han.enc = 90.0
	han.guc = 1.9
	han.b.emir = "saldir"
	hk.boss = han
	hk.soyle("Toğrul sözünü tuttu, atlılarını geri çekti!" if ver else "Han oğlu için geliyor. Bütün atlıları yanında!", 4)


func adim(dt: float) -> void:
	if hk.as_ == 50 or bit:
		return
	var y := kalan()
	if hk.ip == "meydan" and (ana.kmt.acik or dalga > 0 and y.size() < 15):
		hk.ip_bit("meydan")
	hk.hed = y[0] if y.size() and y.size() < 4 else null
	if hk.as_ == 51:
		hk.gorev = "Meydanı tut · " + ("%d düşman" % y.size() if y.size() else "hazırlan")
		if pusu > 0:
			pusu -= dt
			if pusu <= 0 and d3.er.has("atli"):
				ana.ordu.emir(d3.er.atli, "saldir")
				d3.er.atli.kos = true
				ana.cal("boru", 0, 0, 3)
				hk.soyle("Atlılarımız ormandan çıktı!", 3)
		if hk.al("plan", 0) == 0:
			for u in y:  # kazıklar atlıyı durdurur
				if u.atl and u.z < -29 and absf(u.x) < 21 and u.tur.is_empty():
					u.tur = [Vector2.ZERO]
					u.hz = 0
					u.z += 0.8
					ana.cal("darbe0", u.x, u.z, 3)
					ana.ordu.yarala(u, 8.0)
		if y.is_empty():
			if dalga == 1 and ara == 6.0:
				nefes_al()
			ara -= dt
			if ara <= 0:
				dalga += 1
				ara = 6.0
				if dalga == 1:
					dusman([[0, 9, -5.0], [1, 8, 6.0], [2, 7, 0.0]], 6)
					hk.soyle("Öncüleri tepeden iniyor!", 3)
					ana.cal("boru", 0, 0, 0)
				elif dalga == 2:
					var az: bool = hk.al("togrul", "ver") == "rehin"
					dusman([[3, 4 if az else 7, -14.0], [3, 5, 14.0], [1, 7, 0.0], [0, 7, 7.0], [2, 5, 0.0]], 6)
					hk.soyle("Atlılar iki kanattan! Mızraklılar!", 3)
					ana.cal("boru", 0, 0, 0)
					pusu = 11.0 if hk.al("plan", 0) == 1 else 0.0
				else:
					bit = true
					var k := {}
					for t in d3.TUR:
						k[t] = d3.say(t)
					hk.yaz({kalan = k})
					hk.kara("Öncü kırıldı.\nAma meydan henüz bitmedi.", func(): hk.basla(52), 2.0)
		return
	if han == null:
		return
	if not yaya:
		hk.gorev = "Boran Han’ı yen · %d düşman" % y.size()
		if han.can < 22 or han.olu > 0:
			attan_dus()
	elif not teslim:
		hk.gorev = "Boran Han’la teke tek"
		hk.hed = han
		if han.can < 12 or han.olu > 0:
			teslim = true
			bit = true
			hk.boss = null
			hk.gorev = ""
			hk.hed = null
			han.olu = 0
			han.can = 12
			han.hv = false
			han.sabit = "Diz_Loop"
			ana.cal("boru", 0, 0, 3)
			hk.sonra(2.2, han_son)


func nefes_al() -> void:  # dalga arası
	ana.h.can = minf(100, ana.h.can + 50)
	ana.okum = 20
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0:
			u.can = minf(u.enc, u.can + u.enc * 0.4)
			if u.sabit != "":
				u.sabit = ""
				ana.ordu.oyna(u, "At_Loop" if u.atl else "Idle_Loop")
	hk.soyle("Çekildiler. Safları sıklaştırın, asıl kol geliyor!", 4)


func attan_dus() -> void:
	yaya = true
	han.olu = 0
	han.can = 22
	han.hv = false
	han.sabit = "Diz_Loop"
	hk.emirli = false
	if ana.kmt.acik:
		ana.kmt.ac(false)
	hk.kara("", func():
		for u in ana.ordu.l.filter(func(q): return q.tak == 1 and q != han):
			ana.ordu.sil(u)
		if ana.atli:
			ana.at_birak()
		ana.ordu.at_var = false
		hk.at_izin = false
		var h = ana.h
		h.x = 0
		h.z = -24
		h.a = 0
		h.can = 100
		ana.cy = 0
		ana.cp = 0.1
		ana.silah = "kilic"
		han.atl = false
		han.x = 0
		han.z = -17
		han.a = PI
		han.hz = 0
		var l: Array = ana.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0)
		for i in l.size():  # ordu halka olur
			var a := i * TAU / maxf(1, l.size())
			l[i].x = sin(a) * (11 + i % 2 * 1.8)
			l[i].z = -20.5 + cos(a) * (11 + i % 2 * 1.8)
			l[i].a = a + PI
		seyret(true)
		hk.konus([["Boran Han", "Atımı aldın, ordumu aldın. Kılıcım elimde ama."], ["Boran Han", "Gel er. Bunu ikimiz bitirelim."]], null, func():
			han.sabit = ""
			han.can = 62.0
			han.enc = 62.0
			han.b.emir = "saldir"
			hk.boss = han
			ana.cal("boru", 0, 0, 0)), 0.4)


func han_son() -> void:
	var B := "Boran Han"
	hk.konus([[B, "Beni bir er yendi diye anlatacaklar."], ["Sen", "Hayır. Aldağ yendi diye anlatacaklar."], [B, "Bitir o zaman. Bozkır güçlüyü sever."]], [
		["Bağışla: Kızılova bir daha Aldağ’a kılıç çekmesin", func(): karar("yemin", [B, "Yemin ederim. Bozkırda yemin, kardan geç erir."])],
		["Esir al: beyler tahtın önünde görsün", func(): karar("esir", [B, "Zincirim ağır olsun. Hafifine alışık değilim."])]])


func karar(s: String, m: Array) -> void:
	hk.yaz({han = s})
	hk.konus([m], null, func():
		var p := Vector2(2.2, -21)
		hk.gorev_ver("Tuğu ilk bulduğun yere dik", p)
		hk.etk_kur(p, "Tuğu dik", tug_dik, 2.6))


func tug_dik() -> void:
	hk.gorev_ver("")
	ana.tug = false
	hk.esya_koy("e_tug", 2.2, -21, 0, Basis.from_scale(Vector3.ONE * 2.6), "dikili")
	ana.cal("boru", 0, 0, 3)
	ana.cy = 0.3
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0 and not u.atl:
			u.sabit = "Zafer_Loop"
	hk.soyle("Burada düştük. Burada kalktık.", 6)
	hk.sonra(6.5, func():
		hk.konus([["Payitaht elçisi", "Aldağ Beyi! Sultan öldü, taht boş. Yedi bey payitahta yürüyor."], ["Payitaht elçisi", "Vezir soruyor: Han’ı yenen bey kimin yanında?"], ["Sen", "Vezire söyle, yolda olduğumu görecek."]], null, son))


func son() -> void:
	var n: int = d3.er_say()
	var m := "%d askerin meydandan sağ çıktı. " % n
	m += "Kızılova yemin etti, sınır artık sessiz." if hk.al("han") == "yemin" else "Boran Han zincirde, bozkır başsız kaldı."
	if not deneme:
		m += "\nArtık “Büyük Bey” diyorlar: 50 asker taşırsın."
	m += "\nVe payitahtta taht boş."
	hk.kara("", func():
		if not deneme:
			for t in d3.TUR:
				d3.D.er[t] = d3.say(t)
			d3.D.g = 10
			d3.D.nam = maxi(450, int(d3.D.nam) + 100)
			d3.D.altin += 300
			hk.cfg.set_value(d3.bol(), "D", d3.D)
		hk.yaz({n = 20, bitti = maxi(6, int(hk.al("bitti", 0)))})
		hk.kapat()
		ana.menu("Han yenildi", m), 0.4)
