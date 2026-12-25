extends RefCounted
# Yedinci bölüm: "Taht". 60 beylerin ordugâhı, 61 meydan savaşı, 62 payitaht sokakları, 63 taht odası, 64 cülus.

const SUN := Vector2(-22, -52)
const YAH := Vector2(21, -47)
const KIZ := Vector2(25, -74)
const OTAG := Vector2(0, -82)
const SARAY := Vector2(0, 70)

var hk: Node
var ana: Node
var d3: RefCounted
var k6: RefCounted
var deneme := false
var kon := [0, 0, 0]  # beylerle konuşuldu mu
var it := [0, 0, 0]  # ittifak: Sungur, Yahşi, Kızılova
var kisi := {}
var duello := false
var dus = null
var dalga := 0
var ara := 0.0
var bit := false
var evren = null
var vezir = null
var teslim := false
var engel := 0
var soz := 0


func kur(s: int) -> void:
	d3 = hk.d3
	k6 = hk.k6
	d3.yukle()
	k6.d3 = d3
	deneme = d3.D.g != 10
	kon = [0, 0, 0]
	it = hk.al("ittifak", [1, 1, 1]) if s > 60 else [0, 0, 0]
	kisi = {}
	duello = false
	dalga = 0
	ara = 6.0
	bit = false
	evren = null
	vezir = null
	teslim = false
	engel = 0
	soz = 0
	var p: Vector2 = {60: Vector2(0, -78), 61: Vector2(0, -52), 62: Vector2(0, 5), 63: Vector2(0, -12), 64: Vector2(0, -15)}[s]
	ana.hal = {}
	ana.harita("taht" if s >= 63 else "payitaht")
	ana.dunya.ortam({60: "aksam", 61: "gun", 62: "kuru", 63: "taht", 64: "culus"}[s])
	if s < 63:
		ana.dunya.kapi_ac(s == 62)
	ana.hazirla(p.x, p.y, 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = s != 64
	ana.tug = s in [61, 62, 63]
	ana.surun = false
	ana.okum = 20
	ana.ordu.at_var = s == 61
	ana.ordu.ax = 4.0
	ana.ordu.az = -56.0
	hk.at_izin = s == 61
	hk.yaz({n = s})
	d3.guc()
	if deneme:
		ana.kG = 1.6
		ana.yG = 1.6
		ana.zG = 0.55
	call("s%d" % s)


func dost(t: String, x: float, z: float, a: float, poz := "Idle_Loop"):
	var u = ana.ordu.kisi(0, t, 0, x, z, a)
	u.ad = "köylü"
	u.sabit = poz
	u.kl = poz
	u.boy = {demir = 1.16, tilbe = 0.94, elcin = 0.95, sungur = 1.1, han = 1.1}.get(t, 1.0)
	return u


func dusman(l: Array, z: float) -> void:  # [tip, sayı, x]
	for q in l:
		var b = ana.ordu.bolum(1, q[0], q[1], q[2], z + (6.0 if q[0] == 2 else 0.0))
		b.emir = "saldir"
		b.bek = -1
		for u in b.u:
			u.t = ["evK", "evM", "evO", "evK"][q[0]]


func kalan() -> Array:
	return ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0 and not u.kacti and u.sabit == "")


# ---------- 60: beylerin ordugâhı ----------
func s60() -> void:
	kisi = {0: dost("sungur", SUN.x, SUN.y, 0.6, "Idle_Shield_Loop"), 1: dost("yahsi", YAH.x, YAH.y, -0.8, "Idle_Talking_Loop"), 2: dost("togrul", KIZ.x, KIZ.y, -1.4)}
	for q in [["kilicli", SUN, 3], ["mizrakli", SUN, 4], ["okcu", YAH, 4], ["koylu", YAH, 2], ["dusman", KIZ, 4]]:
		for i in q[2]:
			var a: float = i * 1.4 + (1.0 if q[0] in ["mizrakli", "koylu"] else 0.0)
			dost(q[0], q[1].x + sin(a) * 4.6, q[1].y + 1.5 + cos(a) * 3.4, a + PI)
	for q in [["tilbe", -2.0, -84.5, 0.3], ["yamac", 2.2, -84.6, -0.3], ["elcin", -3.4, -82.8, 0.9], ["demir", 3.6, -82.6, -0.9], ["aybike", 1.0, -85.6, 0]]:
		dost(q[0], q[1], q[2], q[3])
	hk.perde_ac("Payitaht önleri.\nYedi beyin çadırları.", 2.4)
	hk.sonra(1.0, func():
		hk.konus([["Aybike Hatun", "Surların dibinde kim var kim yok. Karahisar Beyi Evren üç beyi yanına almış, taht benim diyor."],
			["Elçin", "Ötekiler kararsız. Yarın kılıç çekilmeden onlarla konuşman lazım."], ["Tilbe", "Kaç bey yanındaysa, yarın o kadar yalnız değiliz."]]))


func siradaki() -> int:
	var en := -1
	var h := Vector2(ana.h.x, ana.h.z)
	for i in 3:
		if not kon[i] and (en < 0 or h.distance_to([SUN, YAH, KIZ][i]) < h.distance_to([SUN, YAH, KIZ][en])):
			en = i
	return en


func bey_oldu(i: int, v: int, m: Array) -> void:
	kon[i] = 1
	it[i] = v
	hk.konus(m, null, func():
		if v:
			ana.cal("boru", 0, 0, -2)
			ana.haber("%s yanında!" % ["Sungur Bey", "Yahşi Bey", "Kızılova"][i]))


func konus(i: int) -> void:
	kisi[i].a = atan2(ana.h.x - kisi[i].x, ana.h.z - kisi[i].z)
	match i:
		0: hk.konus([["Sungur Bey", "Demirkapı söze bakmaz, bileğe bakar. Han’ı yendin diyorlar. Göster."]], [
			["Kılıcını çek", duello_bas],
			["Askerlerine 150 altın dağıt", func():
				if d3.D.altin < 150 and not deneme:
					hk.konus([["Sungur Bey", "Kesen benden hafif. Kılıç bedava."]])
				else:
					d3.D.altin = maxi(0, int(d3.D.altin) - 150)
					d3.kayit()
					bey_oldu(0, 1, [["Sungur Bey", "Askerim güldü, ben de gülerim. Demirkapı seninle."]])],
			["“Sana ihtiyacım yok.”", func(): bey_oldu(0, 0, [["Sungur Bey", "Dilin uzunmuş. Yarın uzaktan izlerim."]])]])
		1:
			var iyi: bool = d3.D.sad >= 50
			hk.konus([["Yahşi Bey", "Akova’da kılıç az, ambar çok. Ben tahta oturana değil, sofraya oturana bakarım."],
				["Yahşi Bey", "Senin köylerden gelenler türkü söylüyor. Bu bana yeter." if iyi else "Senin köylerden gelenlerin yüzü gülmüyor. Bana bir söz ver."]], [
				["“Akova’nın sofrası sofram olsun.”" if iyi else "“Tahta oturursam üç yıl köylüden vergi almam.”", func():
					hk.yaz({soz = 0 if iyi else 1})
					bey_oldu(1, 1, [["Yahşi Bey", "Okçularım senin. Yaşlıyım, ama bu günü görmek isterim."]])],
				["“Bana tarafını söyle, türkü anlatma.”", func(): bey_oldu(1, 0, [["Yahşi Bey", "Acelesi olanın sofrası dağılır evlat. Ben beklerim."]])]])
		2:
			if hk.al("han", "yemin") == "yemin":
				bey_oldu(2, 1, [["Toğrul", "Babam yemin etti. Bozkırda yemin kardan geç erir."], ["Toğrul", "Atlılarım yarın sağ kanadında."]])
			else:
				hk.konus([["Toğrul", "Babam zincirinde, ben kapındayım. Onu ver, atlılarım senin olsun."]], [
					["Boran Han’ı serbest bırak", func():
						hk.yaz({han = "yemin"})
						bey_oldu(2, 1, [["Toğrul", "Bunu unutmam. Bozkır da unutmaz."]])],
					["“Han yerinde kalacak.”", func(): bey_oldu(2, 0, [["Toğrul", "O hâlde yarın atlarımız su içer, biz de bakarız."]])]])


func duello_bas() -> void:
	duello = true
	ana.ordu.sil(kisi[0])
	ana.h.x = SUN.x
	ana.h.z = SUN.y - 5
	ana.h.a = 0
	ana.h.can = 100
	ana.cy = 0
	ana.silah = "kilic"
	dus = ana.ordu.kisi(1, "sungur", 0, SUN.x, SUN.y, PI)
	dus.reis = true
	dus.boy = 1.1
	dus.can = 66.0
	dus.enc = 66.0
	dus.guc = 1.7
	dus.ad = "Sungur Bey"
	dus.b.emir = "saldir"
	hk.boss = dus
	ana.cal("boru", 0, 0, 0)


func evren_gel() -> void:
	hk.yaz({ittifak = it})
	hk.gorev_ver("")
	var e = dost("evren", 1.2, -76.0, PI, "Idle_Shield_Loop")
	e.boy = 1.12
	for x in [-1.4, 3.6]:
		dost("evK", x, -75.0, PI, "Idle_Shield_Loop")
	ana.h.x = 0.4
	ana.h.z = -79.6
	hk.konus([["Evren Bey", "Demek çamurdan çıkan er bu. Sana bir iyilik: şafaktan önce dön, başın yerinde kalsın."], ["Sen", "Şafakta buradayım."],
		["Evren Bey", "Taht soyla alınır, er. Senin soyun ne?"], ["Sen", "O gece meydanda kalanlar."]], null, func():
			hk.kara("%d bey yanında.\nŞafak." % (1 + it[0] + it[1] + it[2]), func(): hk.basla(61), 2.2))


# ---------- 61: meydan savaşı ----------
func s61() -> void:
	k6.deneme = deneme
	k6.ordu()
	var L := [["Demirkapı", "sungur", "mizrakli", 1, -20.0, -48.0], ["Akova", "yahsi", "okcu", 2, 7.5, -56.0], ["Kızılova", "togrul", "dusman", 3, 22.0, -46.0]]
	for i in 3:
		if not it[i]:
			continue
		var q: Array = L[i]
		var b = ana.ordu.grup(0, q[4], q[5])
		b.ad = q[0]
		b.tip = q[3]
		b.ofs = [Vector2(-14, -4), Vector2(5, -10), Vector2(-17, -8)][i]
		if i != 1:
			ana.ordu.ekle(b, q[1], 3 if i == 2 else 0, q[4], q[5] + 2, {ad = ["Sungur", "", "Toğrul"][i], can = 34.0, guc = 1.7, boy = 1.1})
		for k in 7:
			var u = ana.ordu.ekle(b, q[2], q[3], q[4] + (k % 4 - 1.5) * (2.3 if i == 2 else 1.4), q[5] - k / 4 * 2.0, {can = [11.0, 8.0, 14.0][i]})
			if i == 2:
				u.kl = "At_Loop"
		var o: Vector2 = ana.ordu.orta(b)
		b.x = o.x
		b.z = o.y
		ana.ordu.emir(b, "tut")
	hk.gorev_ver("Evren’in ordusunu yen")
	hk.perde_ac("", 0.3)
	hk.sonra(0.4, func():
		hk.soyle("Bugün kimse kaçmayacak!", 3.5)
		ana.cal("boru", 0, 0, 2))


func savas(dt: float) -> void:
	var y := kalan()
	hk.gorev = "Evren’in ordusunu yen · " + ("%d düşman" % y.size() if y.size() else "hazırlan")
	hk.hed = y[0] if y.size() and y.size() < 4 else null
	if evren:
		hk.hed = evren
		if evren.can < 24 or evren.olu > 0:
			bit = true
			hk.boss = null
			hk.gorev = ""
			hk.hed = null
			evren.olu = 0
			ana.cal("boru", 0, 0, 0)
			for u in ana.ordu.l.filter(func(q): return q.tak == 1):
				ana.ordu.sil(u)
			sevin()
			hk.soyle("Evren atına atlayıp kapıya kaçtı!", 3.5)
			hk.sonra(3.8, func(): hk.kara("Vezir kapıları kapattı.\nAma payitaht uyumadı.", func(): hk.basla(62), 2.4))
		return
	if y.is_empty():
		if dalga and ara == 6.0:
			k6.nefes_al()
		ara -= dt
		if ara <= 0:
			dalga += 1
			ara = 6.0
			ana.cal("boru", 0, 0, 0)
			var n: int = it[0] + it[1] + it[2]
			match dalga:
				1: dusman([[0, 11 + n, -6.0], [1, 9, 6.0], [2, 8 + n / 2, 0.0]], -12)
				2:
					dusman([[3, 5 + n, -17.0], [3, 5, 17.0], [0, 9, 0.0], [1, 8, 8.0], [2, 7, 0.0]], -12)
					hk.soyle("Atlılar kanatlardan geliyor!", 3)
				3:
					dusman([[0, 11, -5.0], [1, 9 + n, 5.0], [2, 7, 0.0]], -13)
					evren = ana.ordu.kisi(1, "evren", 0, 0, -9, PI)
					evren.reis = true
					evren.boy = 1.12
					evren.can = 88.0
					evren.enc = 88.0
					evren.guc = 2.0
					evren.ad = "Evren Bey"
					evren.b.emir = "saldir"
					hk.boss = evren
					hk.soyle("Evren Bey kendisi geliyor!", 3)


func sevin() -> void:
	ana.cal("nara", 0, 0, 3)
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0 and not u.atl:
			u.sabit = "Zafer_Loop"


# ---------- 62: sokaklar ----------
func s62() -> void:
	d3.yoldas(0, 2.5, true)
	var f = dost("koyluK", 3.4, 7.0, -2.2, "Idle_Talking_Loop")
	kisi = {f = f}
	hk.emirli = true
	hk.perde_ac("Gece yarısı.\nKüçük kapı içeriden açıldı.", 2.2)
	hk.sonra(0.8, func():
		hk.konus([["Fırıncı kadın", "Yirmi yıldır bu şehre ekmek yaparım. Kapının kolunu da bilirim, nöbetçinin uykusunu da."],
			["Fırıncı kadın", "Vezirin muhafızları caddeyi kesti. Saraya üç engel var."], ["Koca Demir", "Yine beş kişiyiz. İlk günkü gibi."]], null, func():
				engel_kur()))


func engel_kur() -> void:
	engel += 1
	var z: float = [0, 22, 38, 54][engel]
	var l: Array = [[], [0, 1, 0, 2, 0], [0, 1, 0, 2, 2, 1, 0, 0, 1], [0, 1, 0, 0, 2, 1, 2, 0, 1, 0, 2]][engel]
	for i in l.size():
		var u = ana.ordu.kisi(1, ["muhafiz", "mizrakli", "evO"][l[i]], l[i], (i % 5 - 2) * 1.9, z + 2 + i / 5 * 2.0 + (2.0 if l[i] == 2 else 0.0), PI)
		if l[i] == 1:
			u.t = "evM"
		u.can *= 1.25
		u.enc = u.can
		u.b.emir = "tut"
		u.b.x = u.x
		u.b.z = u.z
		u.b.bek = 1e9
	hk.gorev_ver("Birinci engeli aş" if engel == 1 else ("İkinci engeli aş" if engel == 2 else "Son engeli aş"), Vector2(0, z))


func sokak() -> void:
	if engel == 0 or bit:
		return
	var y := kalan()
	if y.size():
		hk.gorev = "%s engeli aş · %d muhafız" % [["", "Birinci", "İkinci", "Son"][engel], y.size()]
		if ana.h.z > [0, 22, 38, 54][engel] - 16:
			for u in y:
				u.b.emir = "saldir"
		return
	ana.h.can = minf(100, ana.h.can + 40)
	ana.okum = maxi(ana.okum, 14)
	for u in ana.ordu.l:
		if u.tak == 0 and u.olu == 0 and u.ad != "köylü":
			u.can = minf(u.enc, u.can + u.enc * 0.4)
			if u.sabit != "":
				u.sabit = ""
				ana.ordu.oyna(u, "Idle_Loop")
	if engel == 1:
		var g = ana.ordu.grup(0, 0, 14)
		g.ad = "Halk"
		g.ofs = Vector2(0, -6)
		for i in 7:
			ana.ordu.ekle(g, "koyluM", 1, (-7.0 if i % 2 else 7.0), 12.0 + i * 1.4, {can = 10.0})
		ana.ordu.emir(g, "izle")
		ana.cal("boru", 0, 0, 0)
		hk.soyle("Kapılar açılıyor, halk sokağa iniyor!", 3.5)
	elif engel == 2:
		hk.soyle("Saray görünüyor. Dağılmayın!", 3)
	if engel < 3:
		engel_kur()
		return
	bit = true
	hk.gorev_ver("Sarayın kapısına git", SARAY)
	hk.etk_kur(SARAY, "Kapıyı aç", func():
		ana.cal("kapi", 0, 0, 3)
		hk.kara("", func(): hk.basla(63), 0.4), 3.4)


# ---------- 63: taht odası ----------
func s63() -> void:
	hk.esya_koy("e_taht", 0, 16.6, 0, Basis(Vector3.UP, PI))
	d3.yoldas(0, -14.5, true)
	evren = ana.ordu.kisi(1, "evren", 0, -0.9, 12.6, PI)
	evren.sabit = "Idle_Shield_Loop"
	evren.ad = "Evren Bey"
	evren.reis = true
	evren.boy = 1.12
	evren.can = 95.0
	evren.enc = 95.0
	evren.guc = 2.0
	vezir = dost("vezir", 2.6, 14.0, PI, "Idle_Talking_Loop")
	for i in 6:
		var u = ana.ordu.kisi(1, "muhafiz", 0, -4.5 if i % 2 else 4.5, 4.0 + i / 2 * 3.0, PI)
		u.sabit = "Idle_Shield_Loop"
	hk.gorev_ver("Tahta doğru yürü", Vector2(0, 5))
	hk.perde_ac("Taht odası.", 1.4)


func taht_konus() -> void:
	soz = 1
	hk.gorev_ver("")
	hk.konus([["Vezir", "Bu odaya er girmez. Er, bu odanın kapısında ölür."], ["Sen", "Kapıda ölenlerin adını biliyor musun, Vezir? Ben biliyorum."],
		["Evren Bey", "Yeter laf. Muhafızlar! Şu tuğu yere indirin!"]], null, func():
			for u in ana.ordu.l:
				if u.tak == 1:
					u.sabit = ""
					u.b.emir = "saldir"
			hk.boss = evren
			ana.cal("boru", 0, 0, 0)
			hk.gorev_ver("Evren Bey’i yen", evren))


func oda() -> void:
	if soz == 0:
		if ana.h.z > 1.0:
			taht_konus()
		return
	if teslim:
		return
	hk.gorev = "Evren Bey’i yen"
	hk.hed = evren
	if evren.can < 14 or evren.olu > 0:
		teslim = true
		evren.olu = 0
		evren.can = 14
		evren.hv = false
		evren.sabit = "Diz_Loop"
		hk.boss = null
		hk.gorev = ""
		hk.hed = null
		for u in kalan():
			u.sabit = "Diz_Loop"
			u.hv = false
		ana.cal("boru", 0, 0, 2)
		hk.sonra(2.4, vezir_kon)


func vezir_kon() -> void:
	hk.konus([["Vezir", "…Muhafızlar kılıç indirsin. Taht sahibini buldu."], ["Vezir", "Sen kılıçtan anlarsın, ben defterden. Otur tahta, mühür bende kalsın. Kimse bilmez."],
		["Tilbe", "Bir gecede üç efendi değiştirdi bu adam."]], [
		["Veziri görevden al: hesabını halka versin", func(): vezir_karar("yargi", ["Vezir", "Halka mı? Halk bizi okuyamaz bile…"])],
		["Kalsın, ama defterler her cuma meydanda okunsun", func(): vezir_karar("defter", ["Vezir", "Meydanda mı? …Alışırım herhâlde."])]])


func vezir_karar(s: String, m: Array) -> void:
	hk.yaz({vezir = s})
	hk.konus([m, ["Evren Bey", "Bana ne yapacaksın, er?"]], [
		["Beyliğine dönsün, kılıcı burada kalsın", func(): evren_karar("don", ["Evren Bey", "Kılıçsız bir bey… Demek yeni usul bu."])],
		["Kızılova sınırına gitsin, orada köy kursun", func(): evren_karar("sinir", ["Evren Bey", "Ben mi, köy mü? …Peki."])]])


func evren_karar(s: String, m: Array) -> void:
	hk.yaz({evren = s})
	hk.konus([m], null, func(): hk.kara("Üç gün sonra.", func(): hk.basla(64), 2.2))


# ---------- 64: cülus ----------
func s64() -> void:
	hk.esya_koy("e_taht", 0, 16.6, 0, Basis(Vector3.UP, PI))
	var sol := [["nine", -9.0], ["koyluK", -6.6], ["demir", -4.2], ["yamac", -1.8], ["koylu", 0.6], ["sungur" if it[0] else "kilicli", 3.0], ["aybike", 5.4], ["bey", 7.8]]
	var sag := [["koylu", -9.0], ["kilicli", -6.6], ["elcin", -4.2], ["tilbe", -1.8], ["mizrakli", 0.6], ["yahsi" if it[1] else "okcu", 3.0], ["togrul" if it[2] else "mizrakli", 5.4], ["vezir" if hk.al("vezir") == "defter" else "muhafiz", 7.8]]
	for i in 8:
		kisi[sol[i][0]] = dost(sol[i][0], 3.3, sol[i][1], -PI / 2)
		kisi[sag[i][0]] = dost(sag[i][0], -3.3, sag[i][1], PI / 2)
		dost(["muhafiz", "kilicli"][i % 2], 5.0, sol[i][1] + 1.2, -PI / 2, "Idle_Shield_Loop")
		dost(["kilicli", "muhafiz"][i % 2], -5.0, sol[i][1] + 1.2, PI / 2, "Idle_Shield_Loop")
	hk.gorev_ver("Tahta yürü", Vector2(0, 14.4))
	hk.perde_ac("Cülus günü.", 2.0)
	hk.etk_kur(Vector2(0, 14.4), "Tahta otur", otur, 2.0)


func yuru() -> void:
	var L := [[-10.0, "Ayça Nine: O sancak sırtında taşınmak için yapılmamıştı, dememiş miydim?"], [-3.0, "Tilbe: Topal bir okçuyla başladın. Unutma."], [5.5, "Bey: Emaneti doğru kişiye vermişim."]]
	if soz < 3 and ana.h.z > L[soz][0]:
		hk.soyle(L[soz][1], 4.2)
		soz += 1


func otur() -> void:
	bit = true
	hk.gorev_ver("")
	var h = ana.h
	ana.kilik = 3
	h.x = 0
	h.z = 16.5
	h.a = PI
	h.hz = 0
	h.yy = 0.2
	ana.silah = "yok"
	ana.ordu.oyna(h, "At_Loop")
	hk.don = true
	for u in ana.ordu.l:
		if u.tak == 0:
			u.a = atan2(-u.x, 16.0 - u.z)
			u.sabit = "Zafer_Loop" if u.t in ["muhafiz", "kilicli", "mizrakli", "koylu", "demir", "yamac"] else "Idle_Loop"
	ana.cal("boru", 0, 0, 4)
	hk.konus([["Sen", "Bir gece çamurun içinde, kırık bir tuğun yanında uyandım. Nefes alıyordum, hepsi buydu."],
		["Sen", "Bu taht benim değil. O gece kalkamayanların. Ben yalnız oturuyorum."], ["Sen", "Tuğu tamir etmeyin. Kırık kalsın, görenler hatırlasın."]], null, sonsoz)


func sonsoz() -> void:
	var L := []
	L.append({zindan = "Alagün’ü halk yargıladı. Ömrünü yıktığı köyleri onararak geçirdi.", surgun = "Alagün’den bir daha haber alınmadı. Her bahar Ulukaya kapısına bir demet kır çiçeği bırakıldı.", yanina = "Alagün sınırda, yeğenlerine okuma öğretirken yaşlandı."}[hk.al("alg", "zindan")])
	L.append("Kızılova yeminini tuttu. İki ülkenin çocukları aynı dereden at suladı." if hk.al("han", "yemin") == "yemin" else "Boran Han payitahtta öldü. Toğrul onu bozkıra gömdü ve kimseye kızmadı.")
	L.append("Köylüden üç yıl vergi alınmadı. Dördüncü yıl kendileri getirdi." if hk.al("soz", 0) else "Söğüt Deresi’nin atları, Taşocağı’nın ustaları dört bir yana ün saldı.")
	L.append("Vezirin defterleri her cuma meydanda okundu. Önce kimse dinlemedi, sonra herkes geldi." if hk.al("vezir") == "defter" else "Vezirin hesabını halk sordu. Defterin son sayfası boş çıktı.")
	L.append("Evren Bey sınırda bir köy kurdu. Adını Çamur koydu." if hk.al("evren") == "sinir" else "Evren Bey kılıçsız yaşadı. İlk defa rahat uyuduğunu söylerdi.")
	L.append("Kırık tuğ hâlâ tahtın yanında durur.\n\nSON")
	hk.don = true
	slayt(L)


func slayt(l: Array) -> void:
	if l.is_empty():
		son()
		return
	hk.kara(l.pop_front(), func(): slayt(l), 4.6)


func son() -> void:
	if not deneme:
		d3.D.g = 11
		d3.D.nam = maxi(1000, int(d3.D.nam) + 200)
		d3.D.altin += 500
		hk.cfg.set_value(d3.bol(), "D", d3.D)
	hk.yaz({n = 20, bitti = 7})
	hk.kapat()
	ana.menu("Padişah", "Yenik bir askerdin. Şimdi bir ülken var.\n“Hikâyeye devam et” ile Aldağ’da dolaşabilirsin.")


# ---------- her kare ----------
func adim(dt: float) -> void:
	match hk.as_:
		60:
			if duello:
				hk.gorev = "Sungur Bey’i yen"
				hk.hed = dus
				var ye: bool = dus.can < 15 or dus.olu > 0
				if ye or ana.h.can < 24:
					duello = false
					hk.boss = null
					hk.gorev_ver("")
					ana.ordu.sil(dus)
					kisi[0] = dost("sungur", SUN.x, SUN.y, PI, "Idle_Shield_Loop")
					ana.h.can = 100
					if ye:
						bey_oldu(0, 1, [["Sungur Bey", "Ha! Kalkanım ikiye ayrıldı! Demirkapı arkanda, er bey."]])
					else:
						hk.konus([["Sungur Bey", "Kalk. Fena değildin. Bir daha dene ya da kesene davran."]])
				return
			var i := siradaki()
			var h := Vector2(ana.h.x, ana.h.z)
			if i >= 0:
				hk.gorev = "Beylerle konuş (%d/3)" % (kon[0] + kon[1] + kon[2])
				hk.hed = [SUN, YAH, KIZ][i]
				if h.distance_to(hk.hed) < 3.2:
					hk.etk = {p = hk.hed, ad = "Konuş", f = func(): konus(i), r = 3.3}
				else:
					hk.etk = null
			elif not bit:
				hk.gorev = "Otağına dön"
				hk.hed = OTAG
				hk.etk = null
				if h.distance_to(OTAG) < 4:
					bit = true
					evren_gel()
		61:
			if not bit:
				savas(dt)
		62: sokak()
		63: oda()
		64:
			if not bit:
				yuru()
