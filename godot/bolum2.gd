extends RefCounted
# İkinci bölüm: "Aldağ Düşmedi". Köye giriş (10), kamp baskını (11), hazırlık (12), köy savunması (13).

const MUH := Vector2(0, -1.2)
const KAFES := Vector2(7.2, 7.0)
const KM := Vector2(8.2, 9.2)

var hk: Node
var ana: Node
var ek = null  # yoldaşların birliği
var nine = null
var esir: Array = []
var kb = null
var kanca = null
var acildi := false
var bit := false
var konustu := false
var dalga := 0
var ara := 0.0
var nefes := true
var teslim := false
var dik := false
var dikili := false
var olu := 0
var ip_t := 0.0


func kur(s: int) -> void:
	ek = null
	nine = null
	esir = []
	kb = null
	kanca = null
	acildi = false
	bit = false
	konustu = false
	dalga = 0
	ara = 6.0
	nefes = true
	teslim = false
	dik = false
	dikili = false
	olu = 0
	ip_t = 0
	var p: Vector2 = {10: Vector2(0, -46), 11: Vector2(0, -36), 12: Vector2(0.6, -4.6), 13: Vector2(0, 9)}[s]
	ana.harita("kamp" if s == 11 else "kavakalti")
	ana.dunya.ortam({10: "safak", 11: "kuru", 12: "aksam", 13: "aksam"}[s])
	ana.hazirla(p.x, p.y, 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = true
	ana.tug = true
	ana.surun = false
	ana.okum = {10: 12, 11: 14, 12: 14, 13: 20}[s]
	ana.ordu.at_var = s == 10 and hk.at_sec == true
	hk.yaz({n = s})
	if s != 11:
		hk.esya_koy("e_kuyu", -3.0, 1.6, 0, Basis(Vector3.UP, 0.4))
	call("s%d" % s)


# ---------- kişiler ----------
func ekip(x: float, z: float, hep: bool) -> void:
	ek = ana.ordu.grup(0, x, z)
	ana.ordu.ekle(ek, "tilbe", 2, x, z - 1.5, {ad = "Tilbe", can = 16.0 if hk.sargi == 1 else 11.0, boy = 0.94})
	if hep:
		katil(x, z)
	ana.ordu.emir(ek, "izle")


func katil(x: float, z: float) -> void:
	ana.ordu.ekle(ek, "demir", 1, x + 1.2, z, {ad = "Koca Demir", can = 28.0, boy = 1.16, guc = 1.6})
	ana.ordu.ekle(ek, "yamac", 0, x - 1.2, z, {ad = "Yamaç", can = 19.0})
	ana.ordu.ekle(ek, "elcin", 0, x + 2.6, z, {ad = "Elçin", can = 17.0, boy = 0.95, guc = 1.2})


func koylu(t: String, x: float, z: float, a: float, poz := "Idle_Loop"):
	var u = ana.ordu.kisi(0, t, 0, x, z, a)
	u.ad = "köylü"
	u.sabit = poz
	u.kl = poz
	return u


func dusman(l: Array, z: float) -> void:  # [tür, x, seçenekler]
	for i in l.size():
		var q: Array = l[i]
		var t: String = {0: "dusman", 1: "dusmanM", 2: "dusmanO", 3: "dusman"}[q[0]]
		var o: Dictionary = q[2] if q.size() > 2 else {}
		var u = ana.ordu.kisi(1, o.get("t", t), q[0], q[1], z + i % 3 * 1.6, PI)
		if o.has("can"):
			u.can = o.can
			u.enc = o.can
		u.boy = o.get("boy", u.boy)
		u.guc = o.get("guc", 1.0)
		u.ad = o.get("ad", "")
		u.b.emir = "saldir"
		u.b.kos = true
		if o.get("reis", false):
			u.reis = true


func kalan() -> Array:
	return ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0 and not u.kacti and u.sabit == "")


# ---------- 10: köye giriş ----------
func s10() -> void:
	ekip(0, -48, false)
	if hk.at_sec:
		ana.atli = true
		ana.ordu.ax = ana.h.x
		ana.ordu.az = ana.h.z
	nine = koylu("nine", MUH.x, MUH.y, PI)
	koylu("koylu", -6.0, 7.5, 1.9)
	koylu("koyluK", 6.4, 9.0, -2.4)
	hk.nobet(MUH.x - 1.7, MUH.y - 0.7, 1.1, {gor = 15.0})
	hk.nobet(MUH.x + 1.7, MUH.y - 0.7, -1.1, {gor = 15.0})
	hk.gorev_ver("Köye gir", MUH)
	hk.perde_ac("İki gün sonra.\nKavakaltı köyü.", 2.2)
	hk.sonra(0.8, func(): hk.soyle("Meydanda iki yağmacı var. Yaşlı bir kadını sıkıştırıyorlar.", 5))


func konus_nine() -> void:
	nine.a = atan2(ana.h.x - nine.x, ana.h.z - nine.z)
	nine.sabit = "Idle_Talking_Loop"
	hk.gorev_ver("")
	var git := func(m: String): hk.kara(m, func(): hk.basla(11), 2.4)
	hk.konus([["Ayça Nine", "Sırtındaki o tuğ… Aldağ’ın tuğu düştü diyorlardı." if hk.tuggos == 1 else "Sırtındaki tuğu saklama evlat. Gördüm ben onu."],
		["Ayça Nine", "Ben Ayça. Dün gece üç kişimizi götürdüler: demircimiz Koca Demir, kardeşi Yamaç, çobanımız Elçin."],
		["Ayça Nine", "Yarın da tahıla gelecekler. Kampları derenin ötesinde."]], [
		["“Bu gece üçünü de geri getireceğim.”", func(): git.call("Ayça Nine: O hâlde bu gece ateşi söndürmem.")],
		["“İki kişiyiz. Bir kampa karşı ne yapabiliriz?”", func(): git.call("Ayça Nine: Bir ordu da bir kişiyle başlar, evlat.")]])


# ---------- 11: kamp ----------
func s11() -> void:
	for q in [[-7.0, 9.0, 2.4], [1.0, 14.0, PI], [-9.5, 1.0, 1.6], [12.5, 2.5, -1.9]]:
		hk.esya_koy("e_cadir", q[0], q[1], 0, Basis(Vector3.UP, q[2]))
	hk.esya_koy("e_kafes", KM.x, KM.y, 0, Basis(Vector3.UP, 0.35 + PI), "kafes")
	hk.esya_koy("e_sancak", -3.4, 7.6, -0.1, Basis(Vector3.UP, 0.5))
	ekip(0, -38, false)
	hk.nobet(-1.4, 3.0, 0.2, {gor = 11.0})
	hk.nobet(6, -4, PI, {gor = 13.0, tur = [Vector2(8, -6), Vector2(-8, -8)]})
	hk.nobet(5.4, 4.6, -2.2, {gor = 10.0, t = "dusmanM"})
	hk.nobet(-12.6, 8, -1.5, {gor = 12.0, tur = [Vector2(-13, 13), Vector2(-13, -4)]})
	for q in [["demir", KM.x + 0.3, KM.y + 0.2, 1.16], ["yamac", KM.x - 0.8, KM.y - 0.3, 1.0], ["elcin", KM.x + 1.0, KM.y - 0.5, 0.95]]:
		var u = koylu(q[0], q[1], q[2], PI + 0.35, "Diz_Loop")
		u.boy = q[3]
		esir.append(u)
	hk.gorev_ver("Kafese ulaş", KAFES)
	hk.etk_kur(KAFES, "Kafesi aç", kafes_ac, 2.6)
	hk.perde_ac("Gece.\nYağmacı kampı.", 1.8)
	hk.sonra(0.6, func(): hk.soyle("Tilbe: Sen önden git. Seni görmeden ben ok atmam.", 5))


func kafes_ac() -> void:
	acildi = true
	hk.hed = null
	hk.esya_al("kafes")
	hk.esya_koy("e_kafes", KM.x, KM.y, -0.25, Basis(Vector3.UP, 0.35 + PI) * Basis(Vector3.RIGHT, -0.18))
	for u in esir:
		ana.ordu.sil(u)
	katil(5.6, 6.6)
	ana.ordu.emir(ek, "saldir")
	for u in kalan():
		u.nobet = false
		u.b.emir = "saldir"
	dusman([[0, -7.0, {reis = true, can = 30.0, boy = 1.2, guc = 1.6}], [0, 1.0], [2, -3.0], [1, 3.0]], 17)
	ana.cal("boru", 0, 0, 2)
	hk.emirli = true
	hk.soyle("Koca Demir: Üç gündür bu anı bekliyorum!", 3.5)
	hk.ipucu("emir", "Üstteki emirler yoldaşlarını yönetir", "1 2 3: yoldaşlarına emir ver")
	ip_t = 6


# ---------- 12: hazırlık ----------
func s12() -> void:
	ekip(-0.6, -3.4, true)
	for u in ek.u:
		u.sabit = "Idle_Loop"
	var yer := {"Tilbe": Vector2(-1.8, -4.2), "Koca Demir": Vector2(2.3, -2.6), "Yamaç": Vector2(3.0, -4.2), "Elçin": Vector2(-2.4, -2.4)}
	nine = koylu("nine", 0.4, -1.6, PI, "Idle_Talking_Loop")
	for u in ek.u:
		u.x = yer[u.ad].x
		u.z = yer[u.ad].y
		u.a = atan2(ana.h.x - u.x, ana.h.z - u.z)
		if u.ad == "Koca Demir":
			u.sabit = "Idle_Talking_Loop"
	koylu("koylu", -4.4, -0.4, 2.4)
	koylu("koyluK", 4.6, 0.2, -2.6)
	koylu("koylu", 1.8, 0.6, PI)
	hk.gorev_ver("")
	hk.perde_ac("Kavakaltı. Ertesi gün.", 1.2)
	var git := func(h: int, k: Array, m: String):
		hk.yaz({halk = h})
		hk.konus([k], null, func(): hk.kara(m, func(): hk.basla(13), 1.8))
	hk.sonra(0.9, func():
		hk.konus([["Koca Demir", "Kafesi açan eli unutmam. Çekicim de mızrağım da senin."],
			["Ayça Nine", "Kaçanlar haber uçurmuş. Tahsildar Kanca akşama burada, yanında yirmiye yakın adamla."],
			["Tilbe", "Biz beş kişiyiz. Bir şey düşünmemiz lazım."]], [
			["Köylülere mızrak ver: çok olursunuz, ama ölebilirler", func(): git.call(1, ["Ayça Nine", "Toprağımızı biz de savunuruz."], "Akşama kadar mızrak tutmayı öğrettiniz.")],
			["Kazık çak, köylüyü sakla: azsınız, ama atlılar geçemez", func(): git.call(0, ["Koca Demir", "Otuz kazık. Akşama yetiştiririm."], "Akşama kadar kazık çaktınız.")]]))


# ---------- 13: savunma ----------
func s13() -> void:
	ekip(0, 10, true)
	if hk.al("halk", 0) == 1:
		kb = ana.ordu.grup(0, 0, 17)
		for i in 6:
			ana.ordu.ekle(kb, "koyluM", 1, (i - 2.5) * 1.35, 17, {can = 9.0})
		ana.ordu.emir(kb, "tut")
		kb.x = 0
		kb.z = 17
	else:
		for i in 12:
			hk.esya_koy("e_kazik", -16.5 + i * 3.0, 33.0 + (i % 2) * 0.8, 0, Basis.IDENTITY)
	hk.emirli = true
	hk.gorev_ver("Köyü savun")
	hk.perde_ac("", 0.3)
	hk.sonra(0.2, func():
		hk.soyle("Kuzeyden geliyorlar!", 4)
		ana.cal("boru", 0, 0, 0))


func dalga_cik() -> void:
	dalga += 1
	ana.cal("boru", 0, 0, 0)
	match dalga:
		1: dusman([[0, -6.0], [0, -2.0], [0, 2.0], [0, 6.0], [2, -4.0], [2, 4.0]], 54)
		2:
			dusman([[3, -9.0], [3, 0.0], [3, 9.0], [3, 4.5]], 58)
			dusman([[1, -4.0], [1, 4.0]], 52)
			hk.soyle("Atlılar! Mızrakları öne!" if kb else "Atlılar kazıklara doğru geliyor!", 3)
		3:
			dusman([[0, 0.0, {t = "kanca", reis = true, can = 46.0, boy = 1.18, guc = 1.7}], [0, -4.0], [0, 4.0], [2, -7.0], [2, 7.0]], 52)
			for u in ana.ordu.l:
				if u.t == "kanca":
					kanca = u
			hk.soyle("Kanca: O tuğu yere atın, belki yaşarsınız!", 4)


func kanca_konus() -> void:
	olu = 0
	if kb:
		olu = 6 - kb.u.filter(func(u): return u.olu == 0).size()
	hk.emirli = false
	var h = ana.h
	ana.cy = atan2(kanca.x - h.x, kanca.z - h.z)
	hk.konus([["Kanca", "Dur! Beni öldürürsen o mektubu kimse okuyamaz."], ["Sen", "Hangi mektubu?"],
		["Kanca", "Savaştan önce gelen mektup. Aldağ kampının yerini, saatini, kapısını yazıyordu."],
		["Tilbe", "Mühre bak… Bu, Beyin kendi kardeşinin mührü. Alagün’ün."],
		["Sen", "Alagün savaş sabahı yanımızdaydı. Bize “dayanın” diyen oydu."]], [
		["Kanca’yı serbest bırak: Aldağ’ın düşmediğini duyursun", func(): karar(1)],
		["Kanca’yı esir tut: bildiklerini anlatsın", func(): karar(0)]])


func karar(s: int) -> void:
	hk.yaz({serbest = s})
	if s == 1:
		kanca.sabit = ""
		kanca.kacti = true
		kanca.ad = ""
	hk.konus([["Tilbe", "Artık adını bilecekler. Bu iyi mi kötü mü, göreceğiz."] if s == 1 else ["Koca Demir", "Ambarda kalır. Kapısını ben beklerim."],
		["Ayça Nine", "Evlat, o sancak sırtında taşınmak için yapılmadı."]], null, func():
			dik = true
			hk.gorev_ver("Tuğu köyün ortasına dik", MUH)
			hk.etk_kur(MUH, "Tuğu dik", tug_dik, 2.8))


func tug_dik() -> void:
	dikili = true
	hk.gorev_ver("")
	ana.tug = false
	hk.esya_koy("e_tug", MUH.x, MUH.y, 0, Basis.from_scale(Vector3.ONE * 2.1), "dikili")
	var l: Array = ana.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0)
	for i in l.size():
		var a: float = i * TAU / maxf(1, l.size()) + 0.3
		var u = l[i]
		u.sabit = "Idle_Loop"
		u.x = MUH.x + sin(a) * 3.8
		u.z = MUH.y + cos(a) * 3.8
		u.a = a + PI
	for i in 6:
		var a := i * 1.05 + 0.6
		koylu(["nine", "koylu", "koyluK"][i % 3] if i < 1 else ["koylu", "koyluK"][i % 2], MUH.x + sin(a) * 5.6, MUH.y + cos(a) * 5.6, a + PI)
	ana.cal("boru", 0, 0, 0)
	hk.soyle("Aldağ düşmedi.", 6)
	hk.sonra(7.0, son)


func son() -> void:
	var halk: int = hk.al("halk", 0)
	var s: int = hk.al("serbest", 0)
	var m := "Dört yoldaşın ve bir köyün var. "
	m += ("%d köylü toprağı için düştü." % olu if olu else "Köylülerin hepsi sağ kaldı.") if halk == 1 else "Kazıklar işe yaradı, tek köylü bile ölmedi."
	m += "\n" + ("Kanca adını Kızılova’ya taşıyor." if s == 1 else "Kanca ambarda, anlatacak çok şeyi var.") + " Ve artık haini biliyorsun: Alagün."
	hk.kara("", func():
		hk.yaz({n = 20, bitti = maxi(2, int(hk.al("bitti", 0)))})
		hk.kapat()
		ana.menu("Aldağ düşmedi", m), 0.4)


# ---------- her kare ----------
func adim(dt: float) -> void:
	var h = ana.h
	var d := kalan()
	if ip_t > 0:
		ip_t -= dt
		if ip_t <= 0:
			hk.ip_bit("emir")
	match hk.as_:
		10:
			if ana.atli and Vector2(h.x, h.z).distance_to(MUH) < 27:
				ana.at_birak()
				hk.soyle("Atı ağaca bağladım. Buradan sonrası yaya.", 3)
			if d.is_empty() and not konustu:
				konustu = true
				hk.gorev_ver("Yaşlı kadınla konuş", MUH)
				hk.etk_kur(MUH, "Konuş", konus_nine, 2.8)
		11:
			if acildi and not bit:
				hk.gorev = "Kampı temizle · %d düşman" % d.size()
				hk.hed = d[0] if d.size() and d.size() < 4 else null
				if d.is_empty():
					bit = true
					hk.hed = null
					hk.gorev = ""
					hk.emirli = false
					hk.soyle("Kamp bizim. Eve dönüyoruz.", 3)
					hk.sonra(2.8, func(): hk.kara("Sabaha karşı köye beş kişi döndünüz.", func(): hk.basla(12), 2.0))
		13:
			if not teslim:
				savun(dt, d)


func savun(dt: float, d: Array) -> void:
	hk.gorev = "Köyü savun · " + ("%d düşman" % d.size() if d.size() else "hazırlan")
	hk.hed = d[0] if d.size() and d.size() < 4 else null
	if d.is_empty():
		if not nefes:
			nefes = true
			ara = 6.0
			ana.h.can = minf(100, ana.h.can + 40)
			ana.okum = maxi(ana.okum, 10)
			for u in ana.ordu.l:
				if u.tak == 0 and u.olu == 0:
					u.can = minf(u.enc, u.can + u.enc * 0.4)
					if u.sabit != "" and u.ad != "köylü":
						u.sabit = ""  # yere çöken yoldaş toparlanır
						ana.ordu.oyna(u, "Idle_Loop")
			hk.soyle("Biraz nefes alın. Yine gelecekler.", 3)
		ara -= dt
		if ara <= 0 and dalga < 3:
			nefes = false
			dalga_cik()
	if kb == null:  # kazıklar atlıyı durdurur
		for u in d:
			if u.atl and u.z < 35.5 and u.tur.is_empty():
				u.tur = [Vector2.ZERO]
				u.hz = 0
				u.z += 0.8
				ana.cal("darbe0", u.x, u.z, 3)
				ana.ordu.yarala(u, 9.0)
	if kanca and (kanca.can < 12 or kanca.sabit != ""):
		teslim = true
		kanca.can = 12
		kanca.sabit = "Diz_Loop"
		kanca.hv = false
		for u in kalan():
			u.kacti = true
			u.hv = false
		hk.hed = null
		hk.gorev = ""
		hk.soyle("Kanca diz çöktü! Adamları kaçıyor!", 3)
		ana.cal("boru", 0, 0, 0)
		hk.sonra(3.0, kanca_konus)
