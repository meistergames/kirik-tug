extends RefCounted
# Üçüncü bölüm: "Serbest Aldağ". Açık dünya: çeteler, hazineler, nam, altın, asker, gün döngüsü.

const KAMP := [
	{ad = "Söğüt Deresi çetesi", kisa = "Söğüt Deresi", p = Vector2(-50, 28), al = 40, nam = 15, reis = "", k = [0, 0, 2, 0, 1]},
	{ad = "Taşocağı çetesi", kisa = "Taşocağı", p = Vector2(52, -22), al = 70, nam = 25, reis = "Demirbilek", k = [0, 1, 2, 0, 2, 1, 0]},
	{ad = "Kara Geçit kampı", kisa = "Kara Geçit", p = Vector2(-66, -78), al = 120, nam = 40, reis = "Kör Baran", k = [1, 0, 2, 0, 2, 1, 0, 0, 2, 1, 0]}]
const HAZ := [
	{p = Vector2(78, 44), ad = "Eski beyin kılıcı", s = "Kuzeybatı ormanında dikili taşlar varmış. Eski bir beyin kılıcı altında yatarmış.", f = "kilic", y = "Dengesi kusursuz. Vuruşlarım daha ağır olacak."},
	{p = Vector2(-88, -14), ad = "Boynuz yay", s = "Doğuda, ağaçların içinde taş bir çember var. Avcılar oraya yay gömmüş.", f = "yay", y = "Bu yayla atılan ok zırh dinlemez."},
	{p = Vector2(18, 90), ad = "Pullu zırh", s = "Kuzeyde, tepenin ardındaki taşların dibinde bir zırh saklıymış.", f = "zirh", y = "Ağır değil. Bir beye yakışır."}]
const NINE := Vector2(3.0, -2.6)
const ERM := Vector2(5.5, -21)
const DEM := Vector2(-5.6, -17.5)
const TUG := Vector2(0, -1.2)
const KUZ := Vector2(-4, 104)
const RUT := [[0, "Kaçak", 3], [40, "Çete reisi", 10], [120, "Bey", 20], [200, "Komutan", 30], [300, "Aldağ Beyi", 40], [450, "Büyük Bey", 50], [1000, "Padişah", 60]]
const TUR := ["kilic", "mizrak", "okcu", "atli"]
const ERAD := {kilic = "Kılıçlı", mizrak = "Mızraklı", okcu = "Okçu", atli = "Atlı"}
const ERT := {kilic = "kilicli", mizrak = "mizrakli", okcu = "okcu", atli = "kilicli"}
const FIYAT := {mizrak = 15, kilic = 20, okcu = 20, atli = 35}
const GUN := 300.0
const EVRE := ["gun", "gun", "aksam", "kuru", "kuru", "safak"]

var hk: Node
var ana: Node
var D := {}
var nine = null
var ek = null
var er := {}  # tür -> birlik
var kamp_u := [[], [], []]
var cete := []  # {no, u}
var gonul := []  # {p, u, t}
var ct := 0.0
var gt := 0.0
var dt_ := 0.0
var st := 0.0
var mt := 0.0
var binek := false
var yakin := 0
var panel: Control
var sandik := []


func yeni() -> Dictionary:
	var s = hk.al("serbest")
	return {nam = 12 if s == 1 else 5, altin = 45 if s == 0 else 25, er = {mizrak = 3 if hk.al("halk", 0) == 1 else 0, kilic = 0, okcu = 0},
		kamp = [0, 0, 0], al = [0, 0, 0], ol = [[], [], []], haz = [0, 0, 0], soy = [0, 0, 0], kilic = 0, yay = 0, zirh = 0, g = 0, t = 25.0, gun = 1, isr = null, dus = 0,
		koy = [0, 0, 0], ver = 1, sad = 55, div = 0, ayb = 0}


func bol() -> String:  # menüden denenen 6. bölümün kaydı asıl kayıttan ayrıdır
	return hk.al("bol", "dunya")


func deneme_kur() -> void:
	hk.yaz({bol = "deneme"})
	var y := yeni()
	y.merge({g = 7, nam = 320, altin = 260, er = {mizrak = 9, kilic = 8, okcu = 7, atli = 0}, kamp = [1, 1, 1], al = [1, 1, 1], haz = [1, 1, 1], soy = [1, 1, 1], kilic = 2, yay = 2, zirh = 2, kale = 1}, true)
	hk.cfg.set_value("deneme", "D", y)


func kayit() -> void:  # serbest dünya dışındaki sahnelerden
	hk.cfg.set_value(bol(), "D", D)
	hk.cfg.save(hk.KAYIT)


func kaydet() -> void:
	if hk.as_ != 20:
		return
	for t in TUR:
		D.er[t] = say(t)
	hk.cfg.set_value(bol(), "D", D)
	hk.cfg.save(hk.KAYIT)


func say(t: String) -> int:
	return er[t].u.filter(func(u): return u.olu == 0).size() if er.has(t) else 0


func er_say() -> int:
	return say("kilic") + say("mizrak") + say("okcu") + say("atli")


func rutbe() -> Array:
	var r: Array = RUT[0]
	for q in RUT:
		if D.nam >= q[0]:
			r = q
	return r


func yukle() -> void:
	er = {}
	D = hk.cfg.get_value(bol(), "D", {}) if hk.cfg.has_section_key(bol(), "D") else {}
	var y := yeni()
	for k in y:
		if not D.has(k):
			D[k] = y[k]
	if not D.er.has("atli"):
		D.er.atli = 0


func yoldas(x: float, z: float, demir := false) -> void:
	ek = ana.ordu.grup(0, x, z)
	ek.ad = "Yoldaşlar"
	ek.ofs = Vector2(0, -3.4)
	ana.ordu.ekle(ek, "tilbe", 2, x, z - 1.5, {ad = "Tilbe", can = 18.0, boy = 0.94, guc = 1.4})
	ana.ordu.ekle(ek, "yamac", 0, x - 1.2, z, {ad = "Yamaç", can = 22.0, guc = 1.2})
	ana.ordu.ekle(ek, "elcin", 0, x + 1.4, z, {ad = "Elçin", can = 20.0, boy = 0.95, guc = 1.3})
	if demir:
		ana.ordu.ekle(ek, "demir", 1, x, z + 1, {ad = "Koca Demir", can = 30.0, boy = 1.16, guc = 1.7})
	ana.ordu.emir(ek, "izle")


func kur() -> void:
	yukle()
	hk.k6.d3 = self
	var yp := Vector2(0.5, -12)
	if D.has("yer"):
		yp = Vector2(D.yer[0], D.yer[1])
		D.erase("yer")
	er = {}
	kamp_u = [[], [], []]
	cete = []
	gonul = []
	sandik = []
	ct = 10.0
	gt = 0.0
	dt_ = 0.0
	st = 0.0
	mt = 0.0
	binek = false
	yakin = 0
	ana.hal = hk.k6.hal()
	ana.harita("aldag")
	ana.hazirla(yp.x, yp.y, 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = true
	ana.tug = false
	ana.surun = false
	ana.okum = 20
	hk.at_izin = true
	ana.ordu.at_var = true
	ana.ordu.ax = yp.x - 3.1
	ana.ordu.az = yp.y + 3.0
	ana.ordu.aa = 0.4
	guc()
	hk.emirli = true
	hk.esya_koy("e_kuyu", -3.0, 1.6, 0, Basis(Vector3.UP, 0.4))
	hk.esya_koy("e_tug", TUG.x, TUG.y, 0, Basis.from_scale(Vector3.ONE * 2.1))
	hk.esya_koy("e_silahlik", ERM.x + 1.6, ERM.y - 2.6, 0, Basis(Vector3.UP, 0.3))
	hk.esya_koy("e_ors", DEM.x - 1.2, DEM.y - 0.2, 0, Basis(Vector3.UP, 0.5))
	# köylüler
	nine = kisi("nine", NINE, -2.6, "Idle_Loop")
	hk.k6.kur_dunya()
	kisi("demir", DEM, 1.4, "Idle_Loop").boy = 1.16
	kisi("kilicli", ERM, -2.2, "Idle_Shield_Loop")
	kisi("koylu", Vector2(-5, 6.5), 1.9, "Idle_Talking_Loop")
	kisi("koyluK", Vector2(-3.7, 6.9), -1.6, "Idle_Loop")
	kisi("koylu", Vector2(6.3, 9.5), -2.0, "Idle_Loop")
	for i in 5:
		kisi("koyluM", ERM + Vector2(-2.6 + i * 1.25, -5.0), 0.1, "Idle_Loop")
	# yoldaşlar ve askerler
	yoldas(yp.x, yp.y - 3)
	for t in TUR:
		for i in D.er[t]:
			er_ekle(t, yp.x + (i % 5 - 2) * 1.4, yp.y - 6.5 - i / 5 * 1.5)
	for i in 3:
		kamp_kur(i)
		if D.al[i] == 0:
			hk.esya_koy("e_sandik", KAMP[i].p.x + 1.8, KAMP[i].p.y + 2.4, 0, Basis(Vector3.UP, 2.6), "sandik%d" % i)
	for i in 3:
		gonullu()
	gok()
	if D.g == 0:
		hk.perde_ac("Bir hafta sonra.\nTuğ Kavakaltı’nda dikili.", 2.0)
		hk.sonra(0.8, func(): hk.soyle("Artık yol da benim, karar da.", 4))
	else:
		hk.perde_ac("", 0.3)
		hk.sonra(0.4, func(): hk.soyle("Köylüler seni meydanda buldu. Kayıpların var." if D.dus else "%s, %d nam." % [rutbe()[1], D.nam], 3.5))
	D.dus = 0
	kaydet()


func kisi(t: String, p: Vector2, a: float, poz: String):
	var u = ana.ordu.kisi(0, t, 0, p.x, p.y, a)
	u.ad = "köylü"
	u.sabit = poz
	u.kl = poz
	return u


func guc() -> void:
	ana.kG = 1 + 0.25 * D.kilic
	ana.yG = 1 + 0.25 * D.yay
	ana.zG = 1 - 0.18 * D.zirh


func er_ekle(t: String, x: float, z: float):
	if not er.has(t) or not (er[t] in ana.ordu.bl):
		var b = ana.ordu.grup(0, x, z)
		b.tip = {kilic = 0, mizrak = 1, okcu = 2, atli = 3}[t]
		b.ofs = {kilic = Vector2(4.6, -3.2), mizrak = Vector2(-4.6, -3.2), okcu = Vector2(0, -7.6), atli = Vector2(0, -12.5)}[t]
		b.binek = binek
		er[t] = b
		ana.ordu.emir(b, "izle")
	var u = ana.ordu.ekle(er[t], ERT[t], er[t].tip, x, z, {can = {okcu = 7.5, atli = 14.0}.get(t, 10.0) * (1.25 if D.koy[1] else 1.0)})
	if t == "atli":
		u.kl = "At_Loop"
	elif binek:
		ana.ordu.bindir(u, true)
	return u


func kazan(al: int, nam: int, m := "") -> void:
	var o: String = rutbe()[1]
	D.altin += al
	D.nam += nam
	var r := rutbe()
	if r[1] != o:
		ana.cal("boru", 0, 0, 0)
		hk.soyle("Artık sana “%s” diyorlar. %d asker toplayabilirsin." % [r[1], r[2]], 5)
	elif m != "":
		ana.haber(m)
	ct = minf(ct, 3.0) if yakin else ct  # her düşende değil, topluca kaydedilir
	if not yakin:
		kaydet()


# ---------- düşmanlar ----------
func eskiya(tip: int, x: float, z: float, o := {}):
	var u = hk.nobet(x, z, o.get("a", randf() * TAU), {t = o.get("t", ["dusman", "dusmanM", "dusmanO", "dusman"][tip]), gor = o.get("gor", 13.0), tur = o.get("tur", [])})
	u.mz = tip == 1
	u.okcu = tip == 2
	u.b.tip = tip
	u.ev = Vector2(x, z)
	if tip == 2:
		u.can = 6.5
	if tip == 3:
		ana.ordu.bindir(u, true)
		u.can = 13
	if o.has("can"):
		u.can = o.can
	u.enc = u.can
	u.boy = o.get("boy", u.boy)
	u.guc = o.get("guc", 1.0)
	u.reis = o.has("rad")
	u.ad = o.get("rad", "")
	return u


func kamp_kur(i: int) -> void:
	if D.kamp[i]:
		return
	var k: Dictionary = KAMP[i]
	var n: int = k.k.size()
	for j in n:
		if j in D.ol[i]:
			continue
		var a: float = float(j) / n * TAU
		var r := 3.2 + j % 3 * 1.6
		var tur := []
		if j % 4 == 1:
			tur = [k.p + Vector2(sin(a), cos(a)) * 11, k.p + Vector2(sin(a + 1.6), cos(a + 1.6)) * 11]
		var u = eskiya(k.k[j], k.p.x + sin(a) * r, k.p.y + cos(a) * r, {a = a + (PI if j % 2 else 0.0), tur = tur})
		u.kj = j
		kamp_u[i].append(u)
	if k.reis != "" and not (99 in D.ol[i]):
		var u = eskiya(0, k.p.x, k.p.y - 1.6, {t = "kanca", rad = k.reis, can = 30.0 + i * 9, boy = 1.18, guc = 1.5 + i * 0.1})
		u.kj = 99
		kamp_u[i].append(u)


func cete_cik() -> void:
	var p := Vector2.ZERO
	var h := Vector2(ana.h.x, ana.h.z)
	for i in 30:
		var a := randf() * TAU
		p = Vector2(sin(a), cos(a)) * (42 + randf() * 50)
		if p.distance_to(h) > 48 and KAMP.all(func(k): return k.p.distance_to(p) > 25):
			break
	var av: bool = D.nam >= 40 and randf() < 0.45
	var s := mini(9, 3 + int(D.nam / 28))
	var at := randf() < 0.35
	var y := randf() * TAU
	var l := []
	for i in s:
		var d := Vector2((i % 3 - 1) * 1.9, i / 3 * 1.9)
		var u = eskiya(3 if at else i % 3, p.x + d.x, p.y + d.y, {gor = 20.0 if av else 16.0, tur = [p + d, (p + Vector2(sin(y), cos(y)) * 35).limit_length(94) + d]})
		u.avci = av
		l.append(u)
	cete.append(l)
	if av and not D.has("av"):
		D.av = 1
		hk.soyle("Namın Kızılova’ya ulaştı. Peşine avcı taktılar.", 4)


func canli(l: Array) -> Array:
	return l.filter(func(u): return u.olu == 0 and u in ana.ordu.l)


# ---------- gönüllüler ----------
func gonullu() -> void:
	var p := Vector2.ZERO
	var h := Vector2(ana.h.x, ana.h.z)
	for i in 40:
		var a := randf() * TAU
		p = Vector2(sin(a), cos(a)) * (28 + randf() * 40)
		if p.distance_to(h) > 18 and ana.dunya.bos_yer(p) and KAMP.all(func(k): return k.p.distance_to(p) > 24) and gonul.all(func(g): return g.p.distance_to(p) > 20):
			break
	var t: String = TUR[randi() % 3]
	var u = kisi(["koylu", "koyluM", "koylu"][TUR.find(t)], p, randf() * TAU, "Idle_Loop")
	u.ad = "gönüllü"
	gonul.append({p = p, u = u, t = t})


func gonullu_kon(g: Dictionary) -> void:
	var r := rutbe()
	g.u.a = atan2(ana.h.x - g.p.x, ana.h.z - g.p.y)
	if er_say() >= r[2]:
		hk.konus([["Gönüllü", "Yanında yer yokmuş. Namın büyüyünce ben buradayım."], ["Kural", "%s olarak en çok %d asker taşıyabilirsin." % [r[1], r[2]]]])
		return
	hk.konus([["Gönüllü", ["Kızılova köyümü yaktı. Beni de yanına al.", "Aldağ’ın tuğu dikilmiş diyorlar. Doğruysa ben de varım.", "Savaştan sağ çıktım, gidecek yerim yok. Senin yolun nereye?"][randi() % 3]]], null, func():
		ana.ordu.sil(g.u)
		gonul.erase(g)
		er_ekle(g.t, g.p.x, g.p.y)
		kaydet()
		ana.haber("%s katıldı · %d/%d asker" % [ERAD[g.t], er_say(), r[2]])
		komuta_ip())


func komuta_ip() -> void:
	if er_say() >= 8:
		hk.ipucu("dkom", "Komuta düğmesi: orduyu yukarıdan yönet", "C: orduyu yukarıdan yönet")


# ---------- köydekiler ----------
func ganimet(i: int) -> void:
	D.al[i] = 1
	hk.esya_al("sandik%d" % i)
	kazan(KAMP[i].al, KAMP[i].nam, "+%d altın, +%d nam" % [KAMP[i].al, KAMP[i].nam])
	if i == 2:
		hk.konus([["Mektup", "“Tuğ taşıyan asker yaşıyorsa getirin. Ulukaya’da bekliyorum. Alagün.”"], ["Tilbe", "Ulukaya Kalesi’nde. Seni arıyor, demek ki korkuyor."], ["Sen", "Korksun. Ama kaleye beş on kişiyle gidilmez."]], null, func():
			D.g = 4
			kaydet())


func kaz(i: int) -> void:
	var h: Dictionary = HAZ[i]
	D.haz[i] = 1
	D[h.f] += 1
	guc()
	ana.cal("darbe0", 0, 0, 4)
	kazan(30, 10)
	hk.konus([["Hazine", h.ad + " ve 30 altın."], ["Sen", h.y]])


func nine_kon() -> void:
	nine.a = atan2(ana.h.x - NINE.x, ana.h.z - NINE.y)
	var A := "Ayça Nine"
	var ile := func(g: int):
		D.g = g
		kaydet()
	if D.g == 0:
		hk.konus([[A, "Tuğ dikili duruyor, ama tuğ tek başına ülke etmez."], [A, "Doğuda, Söğüt Deresi’nde bir çete yolları kesiyor. Önce onları dağıt, insanlar sana inansın."],
			[A, "Yollarda sana katılmak isteyen gönüllüler olur, er meydanında da altınla asker tutarsın. Ama unutma, her sabah karınlarını doyurmak sana düşer."]], null, func():
			ile.call(1)
			hk.ipucu("dat", "Atının yanında Bin: askerlerin de atlanır", "Atının yanında F: askerlerin de atlanır"))
	elif D.g == 1 and D.al[0]:
		hk.konus([[A, "Yollar açıldı. Adın köyden köye dolaşıyor."], [A, "Adın büyüsün. Seni bir çete reisi kadar tanısınlar, o zaman sana bir şey anlatacağım."]], null, func(): ile.call(2))
	elif D.g == 2 and D.nam >= 40:
		hk.konus([[A, "Güneydoğuda, Kara Geçit’te Kör Baran’ın kampı var."], [A, "Alagün’ün adamları oraya mektup taşıyormuş. Kalabalıklar, asker toplamadan gitme."]], null, func(): ile.call(3))
	elif D.g == 4:
		hk.konus([[A, "Ulukaya Kalesi… Orası bir zamanlar bizimdi."], ["Sen", "Yine bizim olacak."], [A, "O hâlde hazırlan: Taşocağı çetesini dağıt, hazineleri bul, adını duyur, yirmi asker topla."], [A, "Neyin eksik olduğunu haritanda görürsün."]], null, func():
			D.g = 5
			kazan(50, 30, "+50 altın, +30 nam"))
	else:
		var i := -1
		for q in 3:
			if i < 0 and not D.soy[q] and not D.haz[q]:
				i = q
		var m := "Hoş geldin evlat."
		if D.g == 1:
			m = "Söğüt Deresi doğuda. Dikkatli ol."
		elif D.g == 2:
			m = "Adın henüz yeterince duyulmadı. Yollarda çeteler var, taşların altında hazineler."
		elif D.g == 3:
			m = "Kara Geçit güneydoğuda."
		elif D.g == 5:
			for q in hazirlik():
				if not q[1]:
					m = "Ulukaya için sıradaki iş: %s." % q[0]
					break
		var l := [["Ayrıl", func(): pass]]
		if i >= 0:
			l.push_front(["Hazine söylentisi sor (10 altın)", func():
				if D.altin < 10:
					hk.konus([[A, "Önce kesen dolsun."]])
					return
				D.altin -= 10
				D.soy[i] = 1
				kaydet()
				hk.konus([[A, HAZ[i].s], ["Harita", "Yeri haritana işaretlendi."]])])
		hk.konus([[A, m]], l)


func er_meydani(m := "") -> void:
	var y: int = rutbe()[2]
	var al := func(t: String) -> Array:
		var f: int = FIYAT[t] / 2 if t == "okcu" and D.koy[2] else FIYAT[t]
		return ["%s (%d altın)" % [ERAD[t], f], func():
			if er_say() >= y:
				er_meydani("Namın bundan fazlasını toplamaya yetmiyor. ")
			elif D.altin < f:
				er_meydani("Altının yetmiyor. ")
			else:
				D.altin -= f
				er_ekle(t, ERM.x - 3 + randf() * 2, ERM.y - 1 - randf() * 2)
				kaydet()
				ana.cal("celik0", 0, 0, -4)
				er_meydani()]
	hk.konus([["Er meydanı", m + "%d/%d askerin, %d altının var. Her asker sabahları 1 altın yer." % [er_say(), y, D.altin]]], [al.call("mizrak"), al.call("kilic"), al.call("okcu")] + ([al.call("atli")] if D.koy[0] else []) + [["Tamam", komuta_ip]])


func demirci(m := "Ocak sıcak. Ne yapalım?") -> void:
	var l := []
	for q in [["kilic", "Kılıcı bile"], ["yay", "Yayı güçlendir"], ["zirh", "Zırhı sağlamlaştır"]]:
		var f: int = 40 + D[q[0]] * 40
		if D[q[0]] < 3:
			l.append(["%s (%d altın)" % [q[1], f], func():
				if D.altin < f:
					demirci("Altının yetmiyor.")
					return
				D.altin -= f
				D[q[0]] += 1
				guc()
				kaydet()
				ana.cal("celik1", 0, 0, 3)
				demirci("Oldu. Farkını göreceksin.")])
	l.append(["Tamam", func(): ana.okum = 20])
	hk.konus([["Koca Demir", m + " %d altının var." % D.altin]], l)


# ---------- görevler ----------
func hazirlik() -> Array:
	var n := er_say()
	var hi := -1
	for i in 3:
		if hi < 0 and D.soy[i] and not D.haz[i]:
			hi = i
	var hs: int = D.haz[0] + D.haz[1] + D.haz[2]
	var h := Vector2(ana.h.x, ana.h.z)
	var c = null
	for l in cete:
		for u in canli(l):
			if c == null or h.distance_to(Vector2(u.x, u.z)) < h.distance_to(c):
				c = Vector2(u.x, u.z)
	var g = ERM
	for q in gonul:
		if D.altin < 15 and g == ERM or h.distance_to(q.p) < h.distance_to(g):
			g = q.p
	var k: Dictionary = KAMP[1]
	return [
		["Taşocağı çetesini dağıt", D.al[1] == 1, "Taşocağı ganimetini al" if D.kamp[1] else "Taşocağı çetesini dağıt", k.p + Vector2(1.8, 2.4) if D.kamp[1] else k.p],
		["Üç hazineyi bul (%d/3)" % hs, hs == 3, "Hazineyi ara: " + HAZ[hi].ad if hi >= 0 else "Ayça Nine’ye hazine söylentisi sor", HAZ[hi].p + Vector2(5, -4) if hi >= 0 else NINE],
		["120 nama ulaş (%d/120)" % mini(120, D.nam), D.nam >= 120, "Nam kazan: gezen çeteyi yen", c],
		["20 askerin olsun (%d/20)" % n, n >= 20, "Asker bul (%d/20)" % n, g]]


func simdiki() -> Array:
	match int(D.g):
		0: return ["Ayça Nine ile konuş", NINE]
		1:
			if D.al[0]:
				return ["Ayça Nine’ye haber ver", NINE]
			return ["Ganimeti al", KAMP[0].p + Vector2(1.8, 2.4)] if D.kamp[0] else ["Söğüt Deresi çetesini dağıt", KAMP[0].p]
		2: return ["Ayça Nine ile konuş", NINE] if D.nam >= 40 else ["Namını 40’a çıkar: çete yen, hazine bul", null]
		3: return ["Mektubu bul", KAMP[2].p + Vector2(1.8, 2.4)] if D.kamp[2] else ["Kara Geçit kampını bas", KAMP[2].p]
		4: return ["Ayça Nine’ye haber ver", NINE]
	if D.g == 5:
		for q in hazirlik():
			if not q[1]:
				return [q[2], q[3]]
	if D.g == 6 and er_say() < 12:
		return ["Kızılova seferi için asker topla (%d/12)" % er_say(), ERM]
	if D.g < 7:
		return ["Ulukaya’ya yürü: kuzey yolu" if D.g == 5 else "Kızılova seferine çık: kuzey yolu", KUZ]
	return hk.k6.gorev()


func etkiler(p: Vector2) -> Array:  # yakındaki etkileşim
	var be: Array = hk.k6.etki(p)
	if be.size():
		return be
	for q in [[NINE, "Konuş", nine_kon], [ERM, "Asker tut", er_meydani], [DEM, "Demirci", demirci]]:
		if p.distance_to(q[0]) < 2.6:
			return q
	if D.g == 5 and p.distance_to(KUZ) < 5 and hazirlik().all(func(q): return q[1]):
		return [KUZ, "Kuşatmayı başlat", func():
			kaydet()
			hk.kara("Ordun kuzeye yürüdü.", func(): hk.basla(30), 1.6)]
	if D.g == 6 and p.distance_to(KUZ) < 5 and er_say() >= 12:
		return [KUZ, "Sefere çık", func():
			kaydet()
			hk.kara("Ordun Kızılova’ya yürüdü.", func(): hk.basla(40), 1.6)]
	for i in 3:
		var s: Vector2 = KAMP[i].p + Vector2(1.8, 2.4)
		if D.kamp[i] and not D.al[i] and p.distance_to(s) < 2.6:
			return [s, "Ganimeti al", func(): ganimet(i)]
		if not D.haz[i] and p.distance_to(HAZ[i].p) < 2.8:
			return [HAZ[i].p, "Kaz", func(): kaz(i)]
	gonul = gonul.filter(func(g): return hk.k6.var_mi(g.u))
	for g in gonul:
		if p.distance_to(Vector2(g.u.x, g.u.z)) < 2.8:
			return [g.p, "Orduna kat", func(): gonullu_kon(g)]
	return []


# ---------- gün ----------
func gok() -> void:
	var f: float = D.t / GUN * 6
	var i := int(f) % 6
	ana.dunya.ortam_ara(EVRE[i], EVRE[(i + 1) % 6], clampf((fmod(f, 1.0) - 0.55) / 0.45, 0, 1))


func sabah_ol() -> void:
	D.gun += 1
	var once: int = D.altin
	if D.has("kale"):
		D.altin += 15
	hk.k6.sabah()
	var gelen: int = D.altin - once
	var n := er_say()
	if n == 0:
		kaydet()
		return
	if D.altin >= n:
		D.altin -= n
		ana.haber("Sabah · +%d gelir  −%d yemek" % [gelen, n] if gelen else "Sabah · −%d altın yemek" % n)
	else:
		var g := mini(n - int(D.altin), ceili(n / 4.0))
		D.altin = 0
		for t in TUR:
			while g > 0 and say(t) > 0:
				ana.ordu.sil(canli(er[t].u)[-1])
				g -= 1
		hk.soyle("Askerler aç. Birkaçı gece kamptan ayrıldı.", 4)
	kaydet()


func yenil() -> void:
	if hk.k6.kurulus:
		D.altin += hk.k6.UCRET[hk.k6.kurulus.i]
	kaydet()
	D.altin = int(D.altin * 0.7)
	for t in TUR:
		D.er[t] = D.er[t] / 2
	D.dus = 1
	D.t = GUN * 0.9
	hk.cfg.set_value(bol(), "D", D)
	hk.cfg.save(hk.KAYIT)


func birlik_bin(v: bool) -> void:
	binek = v
	for b in ana.ordu.bl:
		if b.tak == 0 and b.tip != 3 and b.u.size() and b.u[0].sabit == "":
			b.binek = v
			for u in b.u:
				ana.ordu.bindir(u, v)


# ---------- her kare ----------
func adim(dt: float) -> void:
	var h = ana.h
	var p := Vector2(h.x, h.z)
	# birlikte binme ve inme
	if ana.atli != binek:
		binek = ana.atli
		hk.ip_bit("dat")
		birlik_bin(binek)
	if hk.k6.duello:
		hk.gorev = "Aybike Hatun’u yen"
		hk.hed = hk.k6.ayb
		hk.etk = null
		hk.k6.adim_dunya(dt)
		return
	yakin = 0
	var son = null
	for u in ana.ordu.l:
		if u.tak == 0:
			continue
		if u.olu > 0:
			if not u.odul:
				u.odul = true
				for i in 3:
					if u in kamp_u[i]:
						D.ol[i].append(u.kj)
				if u.reis:
					var pay := 40 if D.g >= 7 else 25
					kazan(pay, 15, u.ad + " düştü! +%d altın, +15 nam" % pay)
				else:
					kazan(4 if D.g >= 7 else 2, 1)
			continue
		var d := p.distance_to(Vector2(u.x, u.z))
		if not u.nobet:
			if d < 32:
				yakin += 1
				if son == null or d < p.distance_to(Vector2(son.x, son.z)):
					son = u
			if d > 62:  # izi kaybetti, yerine döner
				u.nobet = true
				u.far = 0
				u.hv = false
				u.b.emir = "tut"
				u.tur = [u.ev, u.ev + Vector2(3, 2)]
		elif u.avci:
			u.tur = [p, p]
	for i in 3:
		if not D.kamp[i] and canli(kamp_u[i]).is_empty():
			D.kamp[i] = 1
			hk.soyle(KAMP[i].ad + " dağıldı. Ganimet sandıkta.", 4)
			ana.cal("boru", 0, 0, 0)
			kaydet()
	# yoldaşlar ve dinlenme
	var koyde := p.length() < 24 and yakin == 0
	if koyde and h.can < 100:
		h.can = minf(100, h.can + dt * 10)
	for u in ana.ordu.l:
		if u.tak or u.olu > 0 or u.ad in ["köylü", "gönüllü"]:
			continue
		if u.sabit != "" and yakin == 0 and u.ad != "":
			u.sabit = ""
			u.can = u.enc * 0.5
			ana.ordu.oyna(u, "At_Loop" if u.atl else "Idle_Loop")
			ana.haber(u.ad + " yeniden ayakta.")
		if koyde:
			u.can = minf(u.enc, u.can + dt)
		if u.b.emir == "izle" and yakin == 0 and p.distance_to(Vector2(u.x, u.z)) > 36:
			u.x = h.x - sin(ana.cy) * 13 + randf() * 3
			u.z = h.z - cos(ana.cy) * 13 + randf() * 3
	if yakin == 0:
		for b in ana.ordu.bl:
			if b.tak == 0:
				b.yor = maxf(0, b.yor - dt * 10)
	hk.k6.adim_dunya(dt)
	if hk.don:
		return
	# çeteler, gönüllüler, gün
	ct -= dt
	if ct < 0:
		ct = 28
		cete = cete.filter(func(l): return canli(l).size() > 0)
		if D.g > 0 and cete.size() < 2 and not hk.k6.kurulus:
			cete_cik()
		ana.ordu.bl = ana.ordu.bl.filter(func(b): return b.sag > 0 or b in er.values() or b == ek)
		kaydet()
	gt -= dt
	if gt < 0:
		gt = 45
		if gonul.size() < 3:
			gonullu()
	D.t += dt
	if D.t >= GUN:
		D.t -= GUN
		sabah_ol()
	dt_ -= dt
	if dt_ < 0:
		dt_ = 1.5
		gok()
	if hk.ip == "dkom" and ana.kmt.acik:
		hk.ip_bit("dkom")
	# görev
	if D.isr != null and p.distance_to(D.isr) < 7:
		D.isr = null
	var g := simdiki()
	hk.gorev = "%d düşman" % yakin if yakin else g[0]
	hk.hed = g[1] if D.isr == null else D.isr
	if yakin:
		hk.hed = son if yakin <= 3 else null
	else:
		for i in 3:
			var l := canli(kamp_u[i])
			if D.isr == null and l.size() and l.size() <= 3 and D.ol[i].size() and p.distance_to(KAMP[i].p) < 45:
				hk.gorev = "%s · %d kişi kaldı" % [KAMP[i].kisa, l.size()]
				hk.hed = l[0]
	var e: Array = etkiler(p) if yakin == 0 else []
	if e.size() and not hk.kon.visible:
		hk.etk = {p = e[0], ad = e[1], f = e[2], r = 3.0}
	else:
		hk.etk = null


# ---------- harita ----------
func harita() -> void:
	if hk.don or ana.bitti or panel:
		return
	hk.don = true
	ana.sifirla()
	panel = Control.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	ana.kok.add_child(panel)
	panel.draw.connect(ciz_harita)
	panel.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			tikla(e.position))
	var y := RichTextLabel.new()
	y.bbcode_enabled = true
	y.mouse_filter = Control.MOUSE_FILTER_IGNORE
	y.position = Vector2(ana.kok.size.y + 26, 18)
	y.size = Vector2(ana.kok.size.x - ana.kok.size.y - 40, ana.kok.size.y - 84)
	y.add_theme_font_size_override("normal_font_size", 14)
	y.add_theme_font_override("bold_font", ana.baslik_yazi)
	y.add_theme_font_size_override("bold_font_size", 26)
	var r := rutbe()
	var m := "[b]%s[/b]\n%d nam" % [r[1], D.nam]
	for q in RUT:
		if q[0] > D.nam:
			m += " · %d olunca %s" % [q[0], q[1]]
			break
	m += "\n%d altın · %d/%d asker · %d. gün\nKılıç %d · Yay %d · Zırh %d" % [D.altin, er_say(), r[2], D.gun, D.kilic + 1, D.yay + 1, D.zirh + 1]
	if D.g == 5:
		m += "\n\n[color=#e0b060]Ulukaya için hazırlık[/color]"
		for q in hazirlik():
			m += "\n%s %s" % ["✓" if q[1] else "–", q[0]]
	if D.g in [8, 9]:
		m += "\nHalk %d · Vergi %s" % [D.sad, hk.k6.VERGI[D.ver]]
	if D.g == 8:
		m += "\n\n[color=#e0b060]Bahara kadar[/color]"
		for q in hk.k6.liste():
			m += "\n%s %s" % ["✓" if q[1] else "–", q[0]]
	m += "\n\nBir yere dokun, yolunu işaretleyeyim."
	y.text = m
	panel.add_child(y)
	var b: Button = ana.dugme("Kapat", kapat_harita, Color("#b3202a"))
	b.position = Vector2(ana.kok.size.x - 124, ana.kok.size.y - 58)
	b.size = Vector2(110, 44)
	panel.add_child(b)


func kapat_harita() -> void:
	if panel:
		panel.queue_free()
		panel = null
		hk.don = false


func hp(p: Vector2) -> Vector2:  # dünya -> harita (kuzey yukarı)
	var r: float = ana.kok.size.y / 2 - 12
	return Vector2(r + 14, r + 12) + Vector2(-p.x, -p.y) / 112.0 * r


func noktalar() -> Array:
	var l := [[Vector2.ZERO, 6.0, Color("#3a2a20"), "Kavakaltı"]]
	if D.g >= 5:
		l.append([KUZ, 6.0, Color("#2f6fa8") if D.g > 5 else Color("#a02828"), "Ulukaya"])
	for i in 3:
		if i < 2 or D.g >= 3:
			l.append([KAMP[i].p, 5.0, Color("#7a6a58") if D.kamp[i] else Color("#b3202a"), KAMP[i].kisa + (" köyü" if D.koy[i] else (" ✓" if D.kamp[i] else ""))])
		if D.haz[i]:
			l.append([HAZ[i].p, 3.0, Color("#7a6a58"), "✓"])
		elif D.soy[i]:
			l.append([HAZ[i].p + Vector2(5, -4), -12.0, Color("#9a6a10"), "Hazine?"])
	if D.g >= 8 and D.ayb == 0:
		l.append([hk.k6.AYB, 5.0, Color("#2f6a4a"), "Aybike Hatun"])
	for g in gonul:
		l.append([g.p, 3.5, Color("#2f6fa8"), "Gönüllü"])
	return l


func ciz_harita() -> void:
	var f: Font = ana.tema.default_font
	var o: Vector2 = ana.kok.size
	panel.draw_rect(Rect2(Vector2.ZERO, o), Color(0.1, 0.065, 0.08, 0.96))
	var c := hp(Vector2.ZERO)
	var r := o.y / 2 - 12
	panel.draw_circle(c, r + 3, Color("#5a4028"))
	panel.draw_circle(c, r, Color("#c9ae7c"))
	panel.draw_circle(c, r * 0.72, Color("#d2b988"))
	for q in ana.dunya.YOLLAR:
		var l := PackedVector2Array()
		for k in q:
			l.append(hp(k))
		panel.draw_polyline(l, Color("#a07c4c"), 2.5, true)
	var su := PackedVector2Array()
	for k in ana.dunya.DERE:
		su.append(hp(k.limit_length(110)))
	panel.draw_polyline(su, Color("#6a8a9a"), 4, true)
	for k in ana.dunya.agac:
		for a: Vector2 in ana.dunya.agac[k]:
			if a.length() < 108:
				var q := hp(a)
				panel.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -4), q + Vector2(2.6, 2), q + Vector2(-2.6, 2)]), Color(0.32, 0.36, 0.22, 0.75))
	for n in noktalar():
		var q := hp(n[0])
		if n[1] < 0:
			panel.draw_arc(q, -n[1], 0, TAU, 24, n[2], 2, true)
		else:
			panel.draw_circle(q, n[1], n[2])
		panel.draw_string_outline(f, q + Vector2(-60, absf(n[1]) + 13), n[3], HORIZONTAL_ALIGNMENT_CENTER, 120, 12, 4, Color("#d2b988"))
		panel.draw_string(f, q + Vector2(-60, absf(n[1]) + 13), n[3], HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color("#2a1a14"))
	if D.isr != null:
		var q := hp(D.isr)
		panel.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -8), q + Vector2(5, 0), q + Vector2(0, 8), q + Vector2(-5, 0)]), Color("#e08a20"))
	var k := hp(Vector2(ana.h.x, ana.h.z))
	var y := Vector2(-sin(ana.cy), -cos(ana.cy))
	var s := y.orthogonal()
	panel.draw_colored_polygon(PackedVector2Array([k + y * 11, k - y * 6 + s * 6, k - y * 2, k - y * 6 - s * 6]), Color("#fff8ec"))
	panel.draw_polyline(PackedVector2Array([k + y * 11, k - y * 6 + s * 6, k - y * 2, k - y * 6 - s * 6, k + y * 11]), Color("#2a1a14"), 1.5, true)


func tikla(p: Vector2) -> void:
	var r: float = ana.kok.size.y / 2 - 12
	var w := -(p - hp(Vector2.ZERO)) / r * 112.0
	if w.length() > 112:
		return
	var en := 9.0
	for n in noktalar():
		if n[0].distance_to(w) < en:
			en = n[0].distance_to(w)
			w = n[0]
	D.isr = w.limit_length(105)
	kapat_harita()
	ana.haber("Yol işaretlendi.")


func ciz(cn: Control, f: Font) -> void:
	var simdi := Time.get_ticks_msec() / 1000.0
	if gor_altin < 0 or simdi - gor_an > 60:
		gor_altin = D.altin
	gor_an = simdi
	if D.altin != gor_altin:
		fark = D.altin - gor_altin + (fark if simdi - fark_t < 2.5 else 0)
		fark_t = simdi
		gor_altin = D.altin
	var x := 28.0
	var y := 47.0
	var yaz := func(x: float, m: String, r: Color, b := 14):
		cn.draw_string_outline(f, Vector2(x, y + 5), m, HORIZONTAL_ALIGNMENT_LEFT, -1, b, 5, Color(0, 0, 0, 0.6))
		cn.draw_string(f, Vector2(x, y + 5), m, HORIZONTAL_ALIGNMENT_LEFT, -1, b, r)
		return f.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x
	# güneş: halka dolunca sabah olur, vergi gelir
	var o := Vector2(x, y)
	ana.simge("daire", o, 24, Color(0.1, 0.06, 0.08, 0.7))
	ana.simge("gunes", o, 14, Color("#ffd98a"))
	cn.draw_arc(o, 9.5, -PI / 2, -PI / 2 + TAU * clampf(D.t / GUN, 0.02, 1), 24, Color("#ffc04d"), 2.2)
	# altın
	x += 24
	var art := clampf(1 - (simdi - fark_t) / 0.35, 0, 1)
	ana.simge("altin", Vector2(x, y), 20 + art * 7, Color("#ffc94f"))
	x += 12
	x += yaz.call(x, str(int(D.altin)), Color("#ffe2a0"))
	var net: int = hk.k6.gelir() + (15 if D.has("kale") else 0) - er_say()
	if simdi - fark_t < 2.5:
		x += 5
		x += yaz.call(x, "%+d" % fark, Color("#9be07a") if fark > 0 else Color("#ff8f7a"), 14)
	else:  # sabah kesede ne değişecek
		x += 5
		x += yaz.call(x, "%+d" % net, Color("#9be07a") if net >= 0 else Color("#ff8f7a"), 11)
	# asker
	x += 17
	ana.simge("asker", Vector2(x, y), 19, Color("#cfd8e6"))
	x += 11
	x += yaz.call(x, "%d/%d" % [er_say(), rutbe()[2]], Color("#e6ecf5"))
	# nam
	x += 16
	ana.simge("nam", Vector2(x, y), 20, Color("#e8b04a"))
	x += 12
	yaz.call(x, str(int(D.nam)), Color("#f6e3bd"))


var gor_altin := -1
var gor_an := 0.0
var fark := 0
var fark_t := -9.0
