extends RefCounted
# Beşinci bölüm: "Kızılova Yolu". 40 geçit, 41 ordugâh (kılık), 42 zindan, 43 atlı kaçış, 44 geçit savunması.

const ANAH := Vector2(-22.5, 71.5)
const ZIN := Vector2(0, 88.2)

var hk: Node
var ana: Node
var d3: RefCounted
var deneme := false
var bit := false
var bey = null
var tog = null
var nob: Array = []
var sordu := false
var anahtar := false
var tani_t := 0.0
var ip_t := 0.0
var dalga := 0
var ara := 0.0
var nefes := true
var teslim := false


func kur(s: int) -> void:
	bit = false
	bey = null
	tog = null
	nob = []
	sordu = false
	anahtar = false
	tani_t = 0
	ip_t = 0
	dalga = 0
	ara = 5.0
	nefes = true
	teslim = false
	d3 = hk.d3
	d3.yukle()
	deneme = d3.D.g != 6
	var p: Vector2 = {40: Vector2(0, -86), 41: Vector2(0, 27), 42: Vector2(0, -4.6), 43: Vector2(2, 36), 44: Vector2(0, -70)}[s]
	ana.harita("magara" if s == 42 else "kizilova")
	ana.dunya.ortam({40: "aksam", 41: "kuru", 42: "magara", 43: "safak", 44: "kizil"}[s])
	if s == 42:
		ana.dunya.taban_isik = 1.7
		ana.dunya.env.ambient_light_energy = 1.7
	if s in [40, 44]:
		p.x = ana.dunya.gecit_x(p.y)
	ana.hazirla(p.x, p.y, PI if s == 43 else 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic"
	ana.yay_var = s not in [41, 42]
	ana.kilik = 1 if s in [41, 42] else 0
	ana.tug = s in [40, 44]
	ana.surun = false
	ana.okum = 20
	ana.ordu.at_var = false
	hk.yaz({n = s})
	d3.guc()
	if s in [40, 44]:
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
			d3.er_ekle(t, p.x + (i % 4 - 1.5) * 1.3 + {mizrak = 3.4, kilic = -3.4, okcu = 0}[t], p.y - 5 - i / 4 * 1.4 - (4.0 if t == "okcu" else 0.0))


func cik(l: Array, x: float, z: float, o := {}) -> Array:
	var r := []
	for i in l.size():
		var u = ana.ordu.kisi(1, ["dusman", "dusmanM", "dusmanO", "dusman"][l[i]], l[i], x + (i % 5 - minf(4, l.size() - 1) / 2.0) * 1.9, z + i / 5 * 2.0, PI)
		if l[i] == 3:
			u.kl = "At_Loop"
		u.b.emir = o.get("emir", "saldir")
		u.b.kos = true
		r.append(u)
	return r


func kalan(sur := false) -> Array:
	return ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0 and not u.kacti and u.sabit == "" and (sur or not u.sur))


# ---------- 40: geçit ----------
func s40() -> void:
	var D = ana.dunya
	var alg: String = hk.al("alg", "zindan")
	if alg == "yanina":
		ana.ordu.ekle(d3.ek, "alagun", 0, ana.h.x + 2.6, ana.h.z - 2, {ad = "Alagün", can = 34.0, boy = 1.1, guc = 1.7})
	for k in 2:
		if alg == "surgun" and k == 0:
			continue
		var x: float = D.gecit_x(-52) + (7.4 if k else -7.4)
		var u = ana.ordu.kisi(1, "dusmanO", 2, x, -52, PI)
		u.sur = true
		u.yy = 4.65
	var l := [1, 1, 0, 0, 1, 0, 0, 1, 2, 2, 2, 0, 0]
	for u in cik(l.slice(0, 10) if alg == "zindan" else l, D.gecit_x(-49), -49, {emir = "tut"}):
		u.b.x = u.x
		u.b.z = u.z
	var r = cik([0], D.gecit_x(-46), -44, {emir = "tut"})[0]
	r.t = "kanca"
	r.reis = true
	r.boy = 1.16
	r.can = 30.0
	r.enc = 30.0
	r.guc = 1.5
	hk.perde_ac("Üç gün kuzeye yürüdünüz.\nKızılova geçidi.", 2.2)
	hk.sonra(1.0, func():
		var s := {zindan = [["Koca Demir", "Alagün zindanda konuştu. Gün batarken nöbet değişiyormuş, geçitte adam az."]],
			surgun = [["Tilbe", "Soldaki kule boş. Merdivenine mor bir kumaş bağlamışlar."], ["Sen", "Alagün’ün kumaşı. Önümüzden geçmiş."]],
			yanina = [["Alagün", "Bu geçidi ben de kullandım, o gece. Bugün ters yöne geçeceğim."], ["Tilbe", "Gözüm sırtında."]]}
		hk.konus(s[alg] + [["Elçin", "Kuleleri okla indirebiliriz. Ya da kalkanları kaldırıp koşarız."]], null, func():
			hk.gorev_ver("Geçidi al")
			ana.cal("boru", 0, 0, 2)))


func gecit_bitti() -> void:
	hk.gorev_ver("")
	hk.emirli = false
	hk.konus([["Tilbe", "Bozkırın öbür ucunda ışıklar var. Boran Han’ın ordugâhı."], ["Koca Demir", "Orduyla yürürsek toz bulutunu görürler. Bey’i biz varmadan öldürürler."],
		["Elçin", "Ölen çavuşun kaftanı sağlam. Cebinde de bir kâğıt var: “Kızıl ay.” Parola olmalı."], ["Sen", "Kaftanı ver. Tek başıma gireceğim."]], [
		["Tilbe gelsin: zindanda ve kaçarken yanında dövüşür", func(): es("tilbe", ["Tilbe", "Zindanın arkasında buluşuruz. Benden önce ölme."])],
		["Yamaç gelsin: Han’ın atlarını çözer, peşine az atlı takılır", func(): es("yamac", ["Yamaç", "Bir at çözülünce ötekiler de yürür. Bana bırak."])]])


func es(k: String, m: Array) -> void:
	hk.yaz({es = k})
	hk.konus([m], null, func(): hk.kara("Gece çökünce bozkırı geçtin.", func(): hk.basla(41), 2.0))


# ---------- 41: ordugâh ----------
func s41() -> void:
	for x in [-3.6, 3.6]:
		var u = hk.nobet(x, 45.6, PI, {t = "dusmanM"})
		u.nobet = false
		u.sabit = "Idle_Shield_Loop"
		nob.append(u)
	hk.nobet(-8, 53, 0, {gor = 12.0, tur = [Vector2(-7, 54), Vector2(-25, 54)]})
	hk.nobet(1.5, 60.5, PI, {gor = 17.0, t = "dusmanO"})
	hk.nobet(-1.8, 61.0, 2.4, {gor = 11.0})
	hk.nobet(9, 62, 0, {gor = 12.0, tur = [Vector2(10, 58), Vector2(10, 78)]})
	hk.nobet(-15.5, 68, 1.4, {gor = 12.0, t = "dusmanM"})
	hk.nobet(-8, 82, 0, {gor = 11.0, tur = [Vector2(-10, 81), Vector2(8, 82)]})
	hk.nobet(20, 72, -1.2, {gor = 13.0})
	hk.gorev_ver("Ordugâhın kapısına yürü", Vector2(0, 42))
	hk.perde_ac("Boran Han’ın ordugâhı.\nGece.", 1.8)
	hk.sonra(0.5, func():
		hk.soyle("Bir akıncı gibi yürü. Kimsenin dibine sokulma.", 5)
		hk.ipucu("kilik", "Kılık: askerlerden 4-5 adım uzak dur, kılıç çekme", "Kılık: askerlerden 4-5 adım uzak dur, kılıç çekme")
		ip_t = 9)


func parola() -> void:
	sordu = true
	var h = ana.h
	h.z = minf(h.z, 41.5)
	var K := "Kapı nöbetçisi"
	var yanlis := func():
		hk.soyle("Kapı nöbetçisi: Bu dünkü parola! Tutun şunu!", 3)
		for u in nob:
			u.sabit = ""
			u.b.emir = "saldir"
		cik([0, 0], 0, 56)
		ana.cal("boru", 0, 0, 0)
		hk.gorev_ver("Nöbetçileri sustur")
	hk.konus([[K, "Dur. Parola?"]], [
		["“Kızıl ay.”", func():
			hk.konus([[K, "Geç. Çavuşunu görürsen söyle, zindancı yine anahtarı çadırında unutmuş."]], null, ice)],
		["“Kara at.”", yanlis],
		["“Bozkır yeli.”", yanlis]])


func ice() -> void:
	hk.gorev_ver("Zindancının çadırından anahtarı al", ANAH)
	hk.etk_kur(ANAH, "Anahtarı al", func():
		anahtar = true
		hk.soyle("Ağır bir demir anahtar. Zindan, kuzeydeki kayanın dibinde.", 4)
		hk.gorev_ver("Zindan kapısına git", ZIN)
		hk.etk_kur(ZIN, "Kapıyı aç", func():
			ana.cal("kapi", 0, 0, -6)
			hk.kara("", func(): hk.basla(42), 0.3), 2.8), 2.6)


# ---------- 42: zindan ----------
func s42() -> void:
	hk.esya_koy("e_kafes", 0, 4.3, 0, Basis(Vector3.UP, PI), "kafes")
	bey = ana.ordu.kisi(0, "bey", 0, 0.2, 4.3, PI)
	bey.ad = "köylü"
	bey.sabit = "Diz_Loop"
	bey.kl = "Diz_Loop"
	if hk.al("es", "tilbe") == "tilbe":
		var g = ana.ordu.grup(0, 0.8, -5.4)
		ana.ordu.ekle(g, "tilbe", 2, 0.9, -5.4, {ad = "Tilbe", can = 18.0, boy = 0.94, guc = 1.4})
		ana.ordu.emir(g, "saldir")
	var l := cik([0, 1, 0], 0, 1.4)
	for u in l:
		u.sabit = "Idle_Loop"
	l[1].t = "kanca"
	l[1].mz = false
	l[1].reis = true
	l[1].can = 26.0
	l[1].enc = 26.0
	l[1].boy = 1.14
	l[1].guc = 1.4
	l[1].ad = "Zindancı"
	hk.perde_ac("Zindan.", 1.0)
	hk.sonra(0.6, func():
		hk.konus([["Zindancı", "Bu saatte nöbet değişmez. Aç başlığını."], ["Sen", "Haklısın. Ben değişmeye değil, almaya geldim."]], null, func():
			ana.kilik = 2
			for u in l:
				u.sabit = ""
			hk.gorev_ver("Zindancıyı ve adamlarını alt et")
			hk.boss = l[1]))


func bey_konus() -> void:
	hk.boss = null
	hk.gorev_ver("")
	hk.esya_al("kafes")
	bey.sabit = "Idle_Loop"
	bey.a = atan2(ana.h.x - bey.x, ana.h.z - bey.z)
	ana.cy = atan2(bey.x - ana.h.x, bey.z - ana.h.z)
	ana.h.a = ana.cy
	var B := "Bey"
	var k: Array = {zindan = ["Sen", "Zindanda. Halk yargılayacak."], surgun = ["Sen", "Sürgünde. Ama yolumuzu o açtı."], yanina = ["Sen", "Yaşıyor. Geçitte, bizim yanımızda dövüştü."]}[hk.al("alg", "zindan")]
	var c: Array = {zindan = [B, "Yargı… İyi. Ben olsam öldürürdüm, yanlış olurdu."], surgun = [B, "Demek hâlâ utanabiliyor."], yanina = [B, "O hâlde ona soracağım bir soru var. Bir tane."]}[hk.al("alg", "zindan")]
	hk.konus([[B, "Bu kaftanı tanırım. Yüzünü tanımam. Kimin adamısın?"], ["Sen", "Aldağ’ın. Tuğu meydandan ben kaldırdım."],
		[B, "Bir er, öyle mi? Kardeşim yaşıyor mu?"], k, c,
		[B, "Dinle. Han’ın istediği ben değilim, mührüm. Baharda on bin atlıyla inecek, elinde benim imzamla."], [B, "Peki beni neden çıkarıyorsun? Tahtıma oturayım diye mi?"]], [
		["“Taht senin, Beyim. Ben emanetçiyim.”", func(): cevap(1, [B, "Emanetçi, ha? En iyi beyler hep öyle dedi. Yürü, vaktimiz yok."])],
		["“Halk artık bana bakıyor. Ama senin sesine de ihtiyacım var.”", func(): cevap(0, [B, "Güzel. Yalan söyleseydin seninle gelmezdim. Yürü."])]])


func cevap(s: int, m: Array) -> void:
	hk.yaz({bey = s})
	hk.konus([m], null, func():
		hk.kara("Zindanın arka ağzında atlar bekliyordu.\nBorular çalmaya başladı." if hk.al("es") == "tilbe" else "Yamaç iki at tutuyordu.\nÖtekiler bozkıra dağılmıştı.", func(): hk.basla(43), 2.2))


# ---------- 43: kaçış ----------
func s43() -> void:
	ana.atli = true
	ana.ordu.at_var = true
	ana.ordu.ax = ana.h.x
	ana.ordu.az = ana.h.z
	ana.ordu.aa = PI
	var g = ana.ordu.grup(0, 2, 39)
	g.binek = true
	g.fa = PI
	g.ofs = Vector2(-1.8, -2.6)
	bey = ana.ordu.ekle(g, "bey", 3, 4, 38, {ad = "Bey", can = 48.0})
	bey.sivil = true
	bey.kl = "At_Loop"
	var t: String = hk.al("es", "tilbe")
	var q = ana.ordu.ekle(g, t, 3, 0, 40, {ad = "Tilbe" if t == "tilbe" else "Yamaç", can = 26.0, guc = 1.4})
	q.kl = "At_Loop"
	ana.ordu.emir(g, "izle")
	takip([3, 3, 3], -3, 53)
	hk.gorev_ver("Bey’i geçide götür", Vector2(ana.dunya.gecit_x(-64), -64))
	hk.perde_ac("", 0.3)
	hk.sonra(0.2, func():
		hk.soyle("Bey: Sür! Ben hâlâ at tutmayı bilirim!", 3.5)
		ana.cal("boru", 0, 0, 2))


func takip(l: Array, x: float, z: float) -> void:
	cik(l.slice(0, l.size() - 1) if hk.al("es", "tilbe") == "yamac" else l, x, z)


# ---------- 44: savunma ----------
func s44() -> void:
	var D = ana.dunya
	for i in 6:
		hk.esya_koy("e_kazik", D.gecit_x(-57) - 7.5 + i * 3.0, -57 + (i % 2) * 0.7, 0, Basis.IDENTITY)
	bey = ana.ordu.kisi(0, "bey", 0, ana.h.x + 1.5, -88, 0)
	bey.ad = "köylü"
	bey.sabit = "Idle_Loop"
	hk.gorev_ver("Geçidi tut")
	hk.perde_ac("Geçit.\nGüneş doğarken.", 1.6)
	hk.sonra(0.4, func():
		hk.soyle("Koca Demir: Kazıkları çaktık. Dar yerde kalırsak sayıları işe yaramaz!", 4.5)
		hk.ipucu("gecit", "“Tut” emri ver: ordu dar yerde beklesin", "2: Tut. Ordu dar yerde beklesin")
		ip_t = 8)


func dalga_cik() -> void:
	dalga += 1
	ana.cal("boru", 0, 0, 0)
	var x: float = ana.dunya.gecit_x(-34)
	match dalga:
		1: cik([0, 1, 0, 1, 0, 2, 2, 0, 0], x, -30)
		2:
			hk.soyle("Atlılar! Kazıkların gerisinde kalın!", 3)
			cik([3, 3, 3, 3, 3, 3], x, -26)
			cik([1, 0, 2, 2], x, -20)
		3:
			hk.soyle("Toğrul: Babamın esirini geri verin, belki yaşarsınız!", 4)
			cik([1, 0, 1, 0, 1, 2, 2, 0, 0, 0], x, -27)
			tog = cik([0], x, -31)[0]
			tog.t = "togrul"
			tog.ad = "Toğrul, Han’ın oğlu"
			tog.reis = true
			tog.boy = 1.15
			tog.can = 72.0
			tog.enc = 72.0
			tog.guc = 1.8
			hk.boss = tog


func han_gel() -> void:
	hk.emirli = false
	var x: float = ana.dunya.gecit_x(-46)
	for i in 9:
		var u = cik([3], x + (i - 4) * 1.9, -42 + absf(i - 4) * 0.7)[0]
		u.sabit = "At_Loop"
		if i == 4:
			u.t = "han"
			u.boy = 1.1
			u.z = -45
	tog.x = x + 1.5
	tog.z = -52.5
	tog.a = 0
	ana.h.x = x
	ana.h.z = -55.5
	ana.h.a = 0
	ana.cy = 0
	ana.cp = 0.02
	var B := "Boran Han"
	hk.perde_ac("Bozkır sustu.", 1.4)
	hk.sonra(1.2, func():
		hk.konus([[B, "Bir er. Bana bir er dediler. Oğlumu dize getiren bir er."], ["Sen", "Aldağ’ın eri."], [B, "Oğlumu ver. Bugün daha fazla kan dökülmesin."]], [
			["Toğrul’u geri ver: söz karşılığında", func(): karar("ver", [[B, "Sözünü tuttun. Ben de tutacağım: kar erimeden gelmem."]])],
			["Toğrul’u rehin tut: Han bahara kadar düşünsün", func(): karar("rehin", [["Sen", "Oğlun bizde kalacak. Ekmeğimizi yer, dilimizi öğrenir."], [B, "Saçının teline dokunursan Aldağ’da taş üstünde taş kalmaz."]])]]))


func karar(s: String, m: Array) -> void:
	hk.yaz({togrul = s})
	hk.konus(m + [["Boran Han", "Baharda görüşürüz, tuğ taşıyan. On bin atlıyla."]], null, func():
		hk.kara("Atlılar bozkıra döndü.", func():
			for u in ana.ordu.l.filter(func(q): return q.tak == 1 and q.olu == 0):
				ana.ordu.sil(u)
			bey.x = ana.h.x + 0.4
			bey.z = ana.h.z - 3.6
			bey.a = 0
			ana.cy = PI
			ana.h.a = PI
			var p := Vector2(bey.x, bey.z)
			hk.gorev_ver("Bey’le konuş", p)
			hk.etk_kur(p, "Konuş", muhur, 3.4), 1.4))


func muhur() -> void:
	hk.gorev_ver("")
	var e: bool = hk.al("bey", 1) == 1
	hk.konus([["Bey", "Ben bu halkı bir gecede kaybettim. Sen bir tuğla geri topladın."],
		["Bey", "Emanetçiyim demiştin. Emaneti sahibine veriyorum." if e else "Halk bana bakıyor demiştin. Gördüm, haklıymışsın."],
		["Bey", "Al bu mührü. Bacaklarım at taşımaz artık, ama aklım hâlâ yerinde. Danışırsan söylerim."]], [
		["Mührü al", func():
			ana.cal("boru", 0, 0, 3)
			bey.sabit = "Diz_Loop"
			for u in ana.ordu.l:
				if u.tak == 0 and u.olu == 0 and not u.atl:
					u.sabit = "Diz_Loop"
			hk.soyle("Artık Aldağ’ın Beyi sensin.", 6)
			hk.sonra(6.5, son)]])


func son() -> void:
	var m := "%d askerin geçitten döndü. Bey özgür, mühür sende. " % d3.er_say()
	m += "Toğrul babasına döndü, Han sana bir söz borçlu." if hk.al("togrul") == "ver" else "Toğrul Ulukaya’da rehin, Han’ın eli kolu bağlı."
	if not deneme:
		m += "\nArtık Aldağ Beyi’sin: 40 asker taşırsın."
	m += "\nKar eriyince on bin atlı gelecek."
	hk.kara("", func():
		if not deneme:
			for t in d3.TUR:
				d3.D.er[t] = d3.say(t)
			d3.D.g = 7
			d3.D.nam = maxi(300, int(d3.D.nam) + 80)
			d3.D.altin += 200
			hk.cfg.set_value("dunya", "D", d3.D)
		hk.yaz({n = 20, bitti = maxi(5, int(hk.al("bitti", 0)))})
		hk.kapat()
		ana.menu("Mühür sende", m), 0.4)


# ---------- her kare ----------
func adim(dt: float) -> void:
	var h = ana.h
	var y := kalan()
	if ip_t > 0:
		ip_t -= dt
		if ip_t <= 0:
			hk.ip_bit("kilik")
			hk.ip_bit("gecit")
	match hk.as_:
		40:
			var s := kalan(true)
			hk.gorev = "Geçidi al · %d düşman" % s.size() if s.size() else ""
			hk.hed = s[0] if s.size() and s.size() < 4 else null
			if s.is_empty() and not bit:
				bit = true
				ana.cal("boru", 0, 0, 2)
				hk.soyle("Geçit bizim.", 3)
				hk.sonra(3.0, gecit_bitti)
		41: ordugah(dt, y)
		42:
			if ana.kilik == 2 and y.is_empty() and not bit:
				bit = true
				hk.boss = null
				hk.gorev_ver("Kafesi aç", Vector2(0, 2.4))
				hk.etk_kur(Vector2(0, 2.6), "Kafesi aç", bey_konus, 2.2)
		43: kacis(y)
		44: savunma(dt, y)


func ordugah(dt: float, y: Array) -> void:
	var h = ana.h
	if not sordu and h.z > 40.5 and ana.kilik == 1:
		parola()
		return
	if nob.any(func(u): return u.sabit != "" and u.can < u.enc):
		sordu = true
		for u in nob:
			u.sabit = ""
			u.b.emir = "saldir"
	var ac := y.filter(func(u): return not u.nobet)
	if ac.size():
		if ana.kilik == 1:
			ana.kilik = 2
			hk.soyle("Tanıdılar!", 2)
			tani_t = 3.0
		if tani_t > 0:
			tani_t -= dt
			if tani_t <= 0 and dalga < 2:
				dalga += 1
				cik([0, 1], 14 if h.x < 0 else -14, 74)
	elif ana.kilik == 2:
		ana.kilik = 1
		h.can = maxf(h.can, 60)
		hk.soyle("Gören kalmadı. Başlığını indir, yürümeye devam et.", 3.5)
		if hk.etk == null:
			ice()


func kacis(y: Array) -> void:
	var h = ana.h
	if bit:
		return
	if bey.sabit != "":
		bit = true
		hk.kara("Bey attan düştü. Yeniden dene.", func(): hk.basla(43), 1.8)
		return
	var W := [[22.0, [3, 3, 3], -30.0, 6.0, "Soldan geliyorlar!"], [0.0, [3, 3, 3], 32.0, -14.0, "Sağdan da! Durma, sür!"], [-14.0, [1, 1, 1, 2, 2], 3.0, -41.0, "Mızraklılar yolu kesmiş! Yanlarından dolan!"]]
	if dalga < 3 and h.z < W[dalga][0]:
		var q: Array = W[dalga]
		dalga += 1
		if dalga == 3:
			cik(q[1], q[2], q[3])
		else:
			takip(q[1], -q[2], q[3])
		ana.cal("boru", 0, 0, -2)
		hk.soyle(q[4], 2.6)
	hk.gorev = "Bey’i geçide götür · Bey: %%%d" % int(100 * bey.can / bey.enc)
	if h.z < -60 and Vector2(h.x, h.z).distance_to(Vector2(bey.x, bey.z)) < 26:
		bit = true
		hk.kara("Geçitte ordun bekliyordu.\nPeşinizdeki toz büyüyordu.", func(): hk.basla(44), 2.0)


func savunma(dt: float, y: Array) -> void:
	if teslim:
		return
	hk.gorev = "Geçidi tut · " + ("%d düşman" % y.size() if y.size() else "hazırlan")
	hk.hed = y[0] if y.size() and y.size() < 4 else null
	if y.is_empty():
		if not nefes:
			nefes = true
			ara = 6.0
			ana.h.can = minf(100, ana.h.can + 40)
			ana.okum = maxi(ana.okum, 12)
			for u in ana.ordu.l:
				if u.tak == 0 and u.olu == 0 and u != bey:
					u.can = minf(u.enc, u.can + u.enc * 0.4)
					if u.sabit != "":
						u.sabit = ""
						ana.ordu.oyna(u, "Idle_Loop")
			hk.soyle("Çekildiler. Bir dahaki daha kalabalık olacak.", 3)
		ara -= dt
		if ara <= 0 and dalga < 3:
			nefes = false
			dalga_cik()
	for u in y:  # kazıklar atlıyı durdurur
		if u.atl and u.z < -54.5 and u.tur.is_empty():
			u.tur = [Vector2.ZERO]
			u.hz = 0
			u.z += 0.8
			ana.cal("darbe0", u.x, u.z, 3)
			ana.ordu.yarala(u, 7.0)
	if tog and (tog.can < 13 or tog.olu > 0):
		teslim = true
		hk.boss = null
		tog.can = 13
		tog.olu = 0
		tog.hv = false
		tog.sabit = "Diz_Loop"
		for u in kalan():
			ana.ordu.sil(u)
		hk.hed = null
		hk.gorev = ""
		ana.cal("boru", 0, 0, 2)
		hk.soyle("Toğrul diz çöktü! Akıncılar geri çekiliyor!", 3)
		hk.sonra(3.0, func(): hk.kara("", han_gel, 0.2))
