extends RefCounted
# Dördüncü bölüm: "Ulukaya Kalesi". 30 karar, 31 koçbaşı, 32 gece, 33 avlu, 34 Alagün.

const KY := 6.2
const KAPI := Vector2(0, 34.5)

var hk: Node
var ana: Node
var d3: RefCounted
var deneme := false
var koc: Node3D
var iten: Array = []
var kz := 0.0
var vt := 0.0
var vr := 0
var dalga := 0
var ic := false
var alarm := false
var bit := false
var bekle := false
var duello := false
var teslim := false
var yardim := false
var al = null
var son_hz := 0.0


func kur(s: int) -> void:
	koc = null
	iten = []
	kz = -12
	vt = 1.2
	vr = 0
	dalga = 0
	ic = false
	alarm = false
	bit = false
	bekle = false
	duello = false
	teslim = false
	yardim = false
	al = null
	d3 = hk.d3
	d3.yukle()
	deneme = d3.D.g != 5
	var p: Vector2 = {30: Vector2(0, -34), 31: Vector2(0, -20), 32: Vector2(-46, 57), 33: Vector2(0, 24), 34: Vector2(0, 53)}[s]
	ana.harita("ulukaya")
	ana.dunya.ortam({30: "safak", 31: "gun", 32: "kuru", 33: "aksam", 34: "aksam"}[s])
	ana.dunya.kapi_ac(s >= 33)
	ana.hazirla(p.x, p.y, 0.0 if s != 32 else -PI / 2)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = true
	ana.tug = true
	ana.surun = false
	ana.okum = 20
	ana.ordu.at_var = false
	hk.yaz({n = s})
	d3.guc()
	if s != 32:
		ordu_kur(p)
		hk.emirli = true
	call("s%d" % s)


func ordu_kur(p: Vector2) -> void:
	d3.yoldas(p.x, p.y - 3, true)
	var n: Dictionary = {mizrak = 8, kilic = 6, okcu = 6} if deneme else d3.D.er
	for t in n:
		if t == "atli":
			continue
		for i in n[t]:
			d3.er_ekle(t, p.x + (i % 5 - 2) * 1.4 + {mizrak = 6, kilic = -6, okcu = 0}[t], p.y - 6 - i / 5 * 1.5)


func cik(l: Array, x: float, z: float) -> Array:
	var r := []
	for i in l.size():
		var u = ana.ordu.kisi(1, ["dusman", "dusmanM", "dusmanO", "dusman"][l[i]], l[i], x + (i % 4 - 1.5) * 1.7, z + i / 4 * 1.7, PI)
		if l[i] == 3:
			u.kl = "At_Loop"
		u.b.emir = "saldir"
		u.b.kos = true
		r.append(u)
	return r


func kalan(sur := false) -> Array:
	return ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0 and not u.kacti and u.sabit == "" and (sur or not u.sur))


# ---------- 30: karar ----------
func s30() -> void:
	hk.perde_ac("Ulukaya Kalesi.\nSabah.", 2.0)
	ana.cp = 0.05
	hk.sonra(1.4, func():
		hk.konus([["Koca Demir", "Surlar sağlam, ama kapı ahşap. Bir koçbaşı yaptım, onu iten olur, koruyan lazım."], ["Tilbe", "Batı surunda nöbet zayıf. Gece bir halatla içeri girer, kapıyı içeriden açarsın."], ["Elçin", "Karar senin, Beyim."]], [
			["Koçbaşıyla kapıyı kır: bütün ordunla, gündüz", func(): yol("koc", 31, "Davullar çaldı.")],
			["Gece gizlice gir, kapıyı içeriden aç: tek başına", func(): yol("gece", 32, "Gece yarısını beklediniz.")]]))


func yol(y: String, s: int, m: String) -> void:
	hk.yaz({yol = y})
	hk.kara(m, func(): hk.basla(s), 2.0)


# ---------- 31: koçbaşı ----------
func s31() -> void:
	koc = Node3D.new()
	var d := MeshInstance3D.new()
	d.mesh = load("res://model/e_koc0.res")
	d.material_override = ana.dunya.renkli()
	koc.add_child(d)
	ana.dunya.add_child(koc)
	hk.esya["koc"] = koc
	for i in 4:
		var u = ana.ordu.kisi(0, "koylu", 0, 0, 0, 0)
		u.ad = "köylü"
		u.sabit = "Idle_Loop"
		iten.append(u)
	for x in [-22.0, -16.0, -10.5, 10.5, 16.0, 22.0]:
		var u = cik([2], x, 34.5)[0]
		u.x = x
		u.z = 34.3
		u.sur = true
		u.yy = KY - (ana.dunya.yer(x, 34.3) - ana.dunya.yer(0, 34.3))
	koc_koy()
	hk.perde_ac("", 0.3)
	hk.sonra(0.3, func():
		hk.soyle("Koca Demir: Koçbaşının yanından ayrılmayın!", 4)
		ana.cal("boru", 0, 0, 2))


func koc_koy() -> void:
	var g := 0.0
	if vt < 0.45 and kz >= 28.4:
		g = sin((0.45 - vt) / 0.45 * PI) * -1.3
	koc.position = Vector3(0, ana.dunya.yer(0, kz), kz + g)
	for i in 4:
		var u = iten[i]
		u.x = 1.75 if i % 2 else -1.75
		u.z = kz + g + (1.5 if i > 1 else -1.5)
		u.a = 0


func koc_adim(dt: float, y: Array) -> void:
	var h = ana.h
	var p := Vector2(0, kz)
	var ys := 1 if Vector2(h.x, h.z).distance_to(p) < 10 else 0
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0 and u.sabit == "" and Vector2(u.x, u.z).distance_to(p) < 10:
			ys += 1
	var en: int = y.filter(func(u): return Vector2(u.x, u.z).distance_to(p) < 8).size()
	var git := en == 0 and ys >= 3 and kz < 28.4
	if git:
		kz += 1.5 * dt
	for u in iten:
		u.sabit = "Walk_Loop" if git else ("Diz_Loop" if en else "Idle_Loop")
	var D := [[-4.0, [0, 1, 0, 0, 2], -44.0, 12.0, "Yan kapıdan çıktılar! Koçbaşını koruyun!"], [8.0, [1, 0, 2, 0, 1, 0], 44.0, 18.0, "Bu kez doğudan geliyorlar!"], [19.0, [3, 3, 3, 0, 0, 1], -44.0, 22.0, "Atlılar! Mızraklılar öne!"]]
	if dalga < 3 and kz > D[dalga][0]:
		var q: Array = D[dalga]
		dalga += 1
		cik(q[1], q[2], q[3])
		ana.cal("boru", 0, 0, 0)
		hk.soyle(q[4], 3)
	if kz >= 28.4 and en == 0 and ys >= 3:
		vt -= dt
		if vt < 0:
			vt = 2.1
			vr += 1
			ana.cal("kapi", 0, 0, 5)
			ana.sarsinti = 0.35
			ana.dunya.kapi_salla(vr)
			if vr >= 4:
				ana.dunya.kapi_kir()
				koc.position.z = 25
				for u in iten:
					ana.ordu.sil(u)
				iten = []
				hk.yaz({n = 33})
				hk.as_ = 33
				s33()
				return
	koc_koy()
	hk.gorev = "Kapı kırılıyor · %d/4" % vr if kz >= 28.4 and en == 0 else ("Koçbaşını koru · %d düşman dibinde" % en if en else ("Koçbaşıyla ilerle · %%%d" % int((kz + 12) / 40.4 * 100) if git else "Koçbaşının yanına git, yoksa ilerlemez"))
	hk.hed = null
	if en:
		hk.hed = y[0]
		for u in y:
			if Vector2(u.x, u.z).distance_to(p) < Vector2(hk.hed.x, hk.hed.z).distance_to(p):
				hk.hed = u
	elif Vector2(h.x, h.z).distance_to(p) > 9:
		hk.hed = p


# ---------- 32: gece ----------
func s32() -> void:
	hk.nobet(-20, 47, 0, {gor = 11.0, tur = [Vector2(-21, 42), Vector2(-21, 66)]})
	hk.nobet(-9, 56, 1, {gor = 11.0, t = "dusmanM"})
	hk.nobet(2, 45, PI, {gor = 11.0, tur = [Vector2(9, 47), Vector2(-9, 47)]})
	hk.nobet(6.6, 39.2, -1.6, {gor = 9.0})
	hk.nobet(12, 62, 2, {gor = 12.0, tur = [Vector2(12, 66), Vector2(12, 42)]})
	hk.esya_koy("e_mizrak", -28.6, 57, -0.2, Basis(Vector3.BACK, -0.1))
	hk.gorev_ver("Batı suruna git", Vector2(-29.9, 57))
	hk.perde_ac("Gece yarısı.\nBatı suru.", 1.6)
	hk.sonra(0.6, func(): hk.soyle("Tilbe: Biz karanlıkta bekliyoruz. Kapı açılınca geliriz.", 4))
	hk.etk_kur(Vector2(-29.9, 57), "Halatla tırman", func():
		hk.kara("", func():
			ana.h.x = -23.6
			ana.h.z = 57
			ana.cy = PI / 2 + PI
			ana.h.a = ana.cy
			ic = true
			hk.soyle("İçerideyim. Kapının kolu güney duvarında.", 4)
			hk.gorev_ver("Kapı koluna gizlice ulaş", Vector2(4.4, 38.4))
			hk.etk_kur(Vector2(4.4, 38.4), "Kapıyı aç", func():
				ana.cal("kapi", 0, 0, 3)
				bit = true
				hk.kara("Kapı gıcırdayarak açıldı.\nOrdun içeri akıyor.", func(): hk.basla(33), 2.0), 2.6), 0.0), 2.8)


# ---------- 33: avlu ----------
func s33() -> void:
	hk.hed = null
	hk.etk = null
	ana.dunya.acik = true
	ana.h.can = 100
	ana.okum = maxi(ana.okum, 14)
	var g: bool = hk.al("yol", "koc") == "gece"
	cik([0, 1, 0, 1, 0, 1, 0, 0], 0, 47)
	cik([2, 2, 2] if g else [2, 2, 2, 2], 0, 61)
	if not g:
		cik([0, 1, 0], 13, 55)
	var r = cik([0], -4, 51)[0]
	r.t = "kanca"
	r.reis = true
	r.boy = 1.18
	r.can = 32.0
	r.enc = 32.0
	r.guc = 1.6
	r.ad = "Kale komutanı"
	for b in ana.ordu.bl:
		if b.tak == 0 and b.u.size() and b.u[0].sabit == "":
			ana.ordu.emir(b, "izle")
	if hk.perde.modulate.a > 0.5:
		hk.perde_ac("", 0.3)
	hk.soyle("Avluya! Tuğun peşinden!", 3)
	ana.cal("boru", 0, 0, 2)


# ---------- 34: Alagün ----------
func s34() -> void:
	hk.as_ = 34
	hk.yaz({n = 34})
	for u in kalan(true):
		ana.ordu.sil(u)
	al = ana.ordu.kisi(1, "alagun", 0, 0, 66.6, PI)
	al.ad = "Alagün"
	al.reis = true
	al.boy = 1.14
	al.can = 85.0
	al.enc = 85.0
	al.guc = 1.9
	al.sabit = "Idle_Shield_Loop"
	bekle = true
	hk.gorev_ver("Alagün’le yüzleş", al)
	if hk.perde.modulate.a > 0.5:
		hk.perde_ac("", 0.3)


func al_konus() -> void:
	bekle = false
	ana.cy = atan2(al.x - ana.h.x, al.z - ana.h.z)
	ana.h.a = ana.cy
	var A := "Alagün"
	hk.konus([[A, "Demek o asker sensin. Çamurdan bir tuğ kaldırıp kalemin kapısına dayandın."], ["Sen", "O gece ateş okunu sen attın. Binlerce kişi öldü."],
		[A, "Zaten öleceklerdi! Kardeşim kazanamayacağı bir savaşa sürdü hepimizi. Ben kalanı kurtardım."], ["Sen", "Kalan benim. Beni kurtarmadın."], [A, "O hâlde gel, bitirelim."]], null, func():
			al.sabit = ""
			al.b.emir = "saldir"
			cik([0, 1, 0, 1], 0, 64)
			ana.cal("boru", 0, 0, 0)
			hk.boss = al
			duello = true)


func al_son() -> void:
	var A := "Alagün"
	hk.boss = null
	hk.konus([[A, "Bitir öyleyse. Ama bilmen gereken bir şey var."], [A, "Kardeşim ölmedi. Bey yaşıyor. Kızılova’da, Boran Han’ın zindanında."], ["Tilbe", "Yalan söylüyor olabilir."],
		[A, "Mührü hâlâ parmağında. Han onu canlı tutuyor, çünkü Aldağ’ın gerçek sahibi o."], ["Sen", "Aldağ’ın sahibi, onu ayağa kaldıranlardır."]], [
		["Zindana at, halk yargılasın", func(): karar("zindan", ["Koca Demir", "Kapısına en sağlam kilidimi takarım."])],
		["Sürgün et, bir daha dönmesin", func(): karar("surgun", ["Elçin", "Merhametin duyulacak. İnşallah pişman olmayız."])],
		["Yanına al, Kızılova yolunu bilen o", func(): karar("yanina", ["Tilbe", "Ona sırtımı dönmem. Sen de dönme."])]])


func karar(s: String, m: Array) -> void:
	hk.yaz({alg = s})
	if s == "surgun":
		ana.ordu.sil(al)
	hk.konus([m], null, func():
		var p := Vector2(0, 67.6)
		hk.gorev_ver("Tuğu burca çek", p)
		hk.etk_kur(p, "Tuğu burca çek", burc, 3.0))


func burc() -> void:
	hk.gorev_ver("")
	ana.tug = false
	hk.emirli = false
	ana.dunya.burc_tugu()
	ana.cal("boru", 0, 0, 3)
	hk.soyle("Ulukaya yeniden Aldağ’ın.", 6)
	var l: Array = ana.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0)
	for i in l.size():
		var u = l[i]
		u.sabit = "Zafer_Loop"
		u.x = (i % 8 - 3.5) * 1.6
		u.z = 57 - i / 8 * 1.7
		u.a = 0
	ana.h.x = 0
	ana.h.z = 60.5
	ana.h.a = 0
	ana.cy = 0
	ana.cp = -0.12
	hk.sonra(7.0, son)


func son() -> void:
	var n: int = d3.er_say()
	var s: String = hk.al("alg", "zindan")
	var m := "%d askerinle surların içindesin. " % n
	m += {zindan = "Alagün zindanda, halkın kararını bekliyor.", surgun = "Alagün tek başına sınırın ötesine yürüdü.", yanina = "Alagün artık yanında yürüyor, ama kimse ona güvenmiyor."}[s]
	if not deneme:
		m += "\nArtık komutansın: 30 asker taşırsın, kale her sabah 15 altın kazandırır."
	m += "\nVe Bey hâlâ yaşıyor."
	hk.kara("", func():
		if not deneme:
			for t in d3.TUR:
				d3.D.er[t] = d3.say(t)
			d3.D.g = 6
			d3.D.kale = 1
			d3.D.nam = maxi(200, int(d3.D.nam) + 60)
			d3.D.altin += 150
			hk.cfg.set_value("dunya", "D", d3.D)
		hk.yaz({n = 20, bitti = maxi(4, int(hk.al("bitti", 0)))})
		hk.kapat()
		ana.menu("Ulukaya senin", m), 0.4)


# ---------- her kare ----------
func adim(dt: float) -> void:
	var h = ana.h
	var y := kalan()
	match hk.as_:
		31: koc_adim(dt, y)
		32:
			if not ic:
				h.x = minf(h.x, -29.2)
			if not alarm and ana.ordu.l.any(func(u): return u.tak and u.olu == 0 and not u.nobet):
				alarm = true
				hk.sonra(3.5, func():
					if hk.as_ == 32 and not bit and ana.ordu.l.any(func(u): return u.tak and u.olu == 0 and not u.nobet):
						cik([0, 1, 0], 0, 64)
						ana.cal("boru", 0, 0, 0)
						hk.soyle("Alarm! Kapıya koş!", 3))
		33:
			hk.gorev = "Avluyu al · %d düşman" % y.size() if y.size() else ""
			hk.hed = null
			if h.z < 36 and Vector2(h.x, h.z).distance_to(KAPI) > 5:
				hk.hed = KAPI + Vector2(0, 2.5)
			elif y.size() and y.size() <= 4:
				hk.hed = y[0]
			if y.is_empty() and not bit:
				bit = true
				for u in kalan(true):
					ana.ordu.sil(u)
				ana.cal("boru", 0, 0, 2)
				hk.soyle("Avlu bizim! Sur okçuları teslim oldu.", 4)
				h.can = maxf(h.can, 80)
				for u in ana.ordu.l:
					if u.tak == 0 and u.olu == 0 and u.ad != "köylü":
						u.can = minf(u.enc, u.can + u.enc * 0.4)
						if u.sabit == "Diz_Loop":
							u.sabit = ""
							ana.ordu.oyna(u, "Idle_Loop")
				hk.sonra(3.5, s34)
		34:
			if bekle and Vector2(h.x, h.z).distance_to(Vector2(al.x, al.z)) < 7:
				al_konus()
			if duello and not teslim:
				hk.gorev = "Alagün’ü yen"
				hk.hed = al
				if al.can < 44 and not yardim:
					yardim = true
					cik([0, 1, 2, 2], 0, 64)
					hk.soyle("Alagün: Muhafızlar!", 2.5)
					ana.cal("boru", 0, 0, 0)
				if al.can < 14 or al.sabit != "":
					teslim = true
					al.can = 14
					al.hv = false
					al.sabit = "Diz_Loop"
					for u in kalan():
						ana.ordu.sil(u)
					ana.cal("boru", 0, 0, 2)
					hk.soyle("Alagün kılıcını düşürdü. Muhafızları teslim oldu.", 3)
					hk.hed = null
					hk.gorev = ""
					hk.sonra(3.0, al_son)
