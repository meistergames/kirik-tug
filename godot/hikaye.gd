extends Node
# Hikâyenin ortak yanı (konuşma, ipucu, görev, kayıt) ve birinci bölüm: "Meydandan Sonra".

const YER := {tug = Vector2(2.2, -21), kilic = Vector2(-2, -13), kamp = Vector2(3, 4), yay = Vector2(-5.2, 14.5), boru = Vector2(4, 40), at = Vector2(-9, 45)}
const YOLAT := [Vector2(20, 72), Vector2(66, 50), Vector2(86, -4), Vector2(54, -68), Vector2(-26, -84)]
const YOLKOS := [Vector2(-44, 52), Vector2(-76, 22), Vector2(-82, -32), Vector2(-30, -83)]
const MG := Vector2(-30, -92)
const KAYIT := "user://kayit.cfg"

var ana: Node
var acik := false
var don := false  # konuşma veya karartma: oyun bekler
var as_ := 0
var t := 0.0
var gorev := ""
var hed = null  # Vector2 ya da Er
var etk = null
var yol: Array = []
var isler: Array = []
var esya := {}
var at_sec = null
var sargi = null
var tuggos = null
var bin := false
var at_izin := false
var n1 = null
var n2 = null
var til = null
var bekle := false
var izci := false
var kalkt := 0.0
var yuruyus := 0.0
var bak0 := -1.0
var bakis := 0.0
var ok_atti := false
var kalk_t := 0.0
# yazılar
var ip := ""
var ip_d := ""
var ip_f := ""
var gor := {}
var alt := ""
var alt_t := 0.0
var fark := 0.0
var perde := ColorRect.new()
var perde_y := Label.new()
var ptw: Tween
var kon: PanelContainer
var kon_ad: Label
var kon_m: Label
var kon_s: VBoxContainer
var kl: Array = []
var ks = null
var kb = null
var cfg := ConfigFile.new()
var emirli := false  # yoldaşlara emir düğmeleri
var b2: RefCounted
var d3: RefCounted
var k4: RefCounted
var k5: RefCounted
var k6: RefCounted
var k7: RefCounted
var boss = null  # üstte can çubuğu görünen reis


func kur() -> void:
	b2 = load("res://bolum2.gd").new()
	b2.hk = self
	b2.ana = ana
	d3 = load("res://serbest.gd").new()
	d3.hk = self
	d3.ana = ana
	k4 = load("res://kale.gd").new()
	k4.hk = self
	k4.ana = ana
	k5 = load("res://kizilova.gd").new()
	k5.hk = self
	k5.ana = ana
	k6 = load("res://beylik.gd").new()
	k6.hk = self
	k6.ana = ana
	k6.d3 = d3
	k7 = load("res://taht.gd").new()
	k7.hk = self
	k7.ana = ana
	cfg.load(KAYIT)
	gor = cfg.get_value("oyun", "ipucu", {})
	perde.color = Color(0.03, 0.02, 0.04)
	perde.modulate.a = 0
	perde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	ana.kok.add_child(perde)
	perde_y.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde_y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	perde_y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	perde_y.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	perde_y.add_theme_font_override("font", ana.baslik_yazi)
	perde_y.add_theme_font_size_override("font_size", 24)
	perde.add_child(perde_y)
	kon = PanelContainer.new()
	kon.add_theme_stylebox_override("panel", ana.kutu(Color(0.11, 0.07, 0.09, 0.93), 8, 14))
	kon.custom_minimum_size.x = 540
	kon.visible = false
	kon.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not (ks != null and kl.is_empty()):
			ile())
	ana.kok.add_child(kon)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kon.add_child(v)
	kon_ad = ana.yazi("", 14)
	kon_ad.add_theme_color_override("font_color", Color("#e0b060"))
	kon_m = ana.yazi("", 18, true)
	kon_m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kon_m.custom_minimum_size.x = 510
	kon_s = VBoxContainer.new()
	kon_s.add_theme_constant_override("separation", 6)
	kon_s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q in [kon_ad, kon_m, kon_s]:
		v.add_child(q)


# ---------- kayıt ----------
func al(k: String, y = null):
	return cfg.get_value("hikaye", k, y) if cfg.has_section_key("hikaye", k) else y


func yaz(o: Dictionary) -> void:
	for k in o:
		cfg.set_value("hikaye", k, o[k])
	cfg.save(KAYIT)


# ---------- anlatım ----------
func sonra(s: float, f: Callable) -> void:
	isler.append([s, f])


func soyle(m: String, s := 4.0) -> void:
	alt = m
	alt_t = s


func ipucu(k: String, dok: String, fare: String) -> void:
	if gor.has(k) or ip == k or as_ >= 20:  # ipuçları yalnız ilk iki bölümde, birer kez
		return
	ip = k
	ip_t = 0.0
	ip_d = dok
	ip_f = fare


var ip_t := 0.0


func ip_bit(k: String) -> void:
	if not gor.has(k):
		gor[k] = 1
		cfg.set_value("oyun", "ipucu", gor)
		cfg.save(KAYIT)
	if ip == k:
		ip = ""


func kara(m: String, f: Callable, s := 1.4) -> void:  # karart, yazıyı göster, sahneyi değiştir, aç
	don = true
	ana.sifirla()
	perde_y.text = m
	if ptw:
		ptw.kill()
	ptw = create_tween()
	ptw.tween_property(perde, "modulate:a", 1.0, 0.7)
	ptw.tween_interval(s if m != "" else 0.05)
	ptw.tween_callback(ana.yukleniyor.bind(true))
	ptw.tween_interval(0.12)
	ptw.tween_callback(f)
	ptw.tween_interval(0.35)
	ptw.tween_callback(ana.yukleniyor.bind(false))
	ptw.tween_callback(func():
		if ks == null and kl.is_empty() and not kon.visible:
			don = false)
	ptw.tween_property(perde, "modulate:a", 0.0, 0.8)


func konus(l: Array, sec = null, son = null) -> void:
	don = true
	ana.sifirla()
	kl = l.duplicate()
	ks = sec
	kb = son
	kon.visible = true
	ile()


func ile() -> void:
	for c in kon_s.get_children():
		c.queue_free()
	if kl.is_empty():
		kon.visible = false
		don = false
		var f = kb
		kb = null
		if f:
			f.call()
		return
	var k: Array = kl.pop_front()
	kon_ad.text = k[0]
	kon_m.text = k[1]
	if kl.is_empty() and ks != null:
		for s in ks:
			var b: Button = ana.dugme(s[0], func():
				ks = null
				kon.visible = false
				don = false
				s[1].call())
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			kon_s.add_child(b)
	else:
		var d: Label = ana.yazi("Devam ›", 13)
		d.modulate.a = 0.6
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		kon_s.add_child(d)


func gorev_ver(m: String, p = null) -> void:
	gorev = m
	hed = p


func hedp():
	if hed == null:
		return null
	return hed if hed is Vector2 else Vector2(hed.x, hed.z)


func etk_kur(p: Vector2, ad: String, f: Callable, r := 2.0) -> void:
	etk = {p = p, ad = ad, f = f, r = r}


func etk_yakin() -> bool:
	return acik and etk != null and not don and etk.p.distance_to(Vector2(ana.h.x, ana.h.z)) < etk.r


func etk_yap() -> void:
	if not etk_yakin():
		return
	ip_bit("al")
	var f: Callable = etk.f
	etk = null
	ana.cal("savur", 0, 0, -8)
	f.call()


# ---------- kurulum ----------
func perde_ac(m: String, s: float, ac := 1.0) -> void:  # sahne kararmış açılır
	if ptw:
		ptw.kill()
	perde.modulate.a = 1
	perde_y.text = m
	don = true
	ptw = create_tween()
	ptw.tween_interval(0.1)
	ptw.tween_callback(ana.yukleniyor.bind(false))
	ptw.tween_interval(s)
	ptw.tween_callback(func(): don = kon.visible)
	ptw.tween_property(perde, "modulate:a", 0.0, ac)


func kapat() -> void:
	if d3.panel:
		d3.panel.queue_free()
		d3.panel = null
	ana.kG = 1.0
	ana.yG = 1.0
	ana.zG = 1.0
	emirli = false
	boss = null
	ana.kilik = 0
	ana.hal = {}
	ana.atli = false
	acik = false
	don = false
	isler.clear()
	etk = null
	hed = null
	gorev = ""
	ip = ""
	alt_t = 0
	fark = 0
	kl = []
	ks = null
	kb = null
	kon.visible = false
	yol = []
	at_izin = false
	bin = false
	izci = false
	bekle = false
	n1 = null
	n2 = null
	til = null
	for k in esya:
		if is_instance_valid(esya[k]):
			esya[k].queue_free()
	esya.clear()
	ana.ordu.hik = false
	ana.ordu.at_var = true


func esya_koy(ad: String, x: float, z: float, y: float, b: Basis, anahtar := "") -> void:
	var d := MeshInstance3D.new()
	d.mesh = load("res://model/%s0.res" % ad)
	d.material_override = ana.dunya.renkli()
	d.transform = Transform3D(b, Vector3(x, ana.dunya.yer(x, z) + y, z))
	ana.dunya.add_child(d)
	ana.dunya.engel_ekle(ad, Vector2(x, z))
	esya[anahtar if anahtar else str(esya.size())] = d


func esya_al(k: String) -> void:
	if esya.has(k):
		esya[k].queue_free()
		esya.erase(k)


func nobet(x: float, z: float, a: float, o := {}):
	var u = ana.ordu.kisi(1, o.get("t", "dusman"), 0, x, z, a)
	u.nobet = true
	u.gor_m = o.get("gor", 13.0)
	u.tur = o.get("tur", [])
	u.boru = o.get("boru", false)
	u.kl = "Idle_Loop"
	return u


func meydan_kur(p: Vector2) -> void:  # savaştan kalanlar
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var tl := ["kilicli", "dusman", "mizrakli", "dusmanM", "okcu", "dusmanO"]
	for i in 34:
		var x := r.randf_range(-16, 16)
		var z := -42 + r.randf() * 38
		if Vector2(x, z).distance_to(p) < 1.8 or Vector2(x, z).distance_to(YER.tug) < 1.2:
			continue
		ana.ordu.ceset_koy(tl[i % 6], x, z, r.randf() * TAU, i % 9 == 4)
	ana.ordu.ceset_koy("kilicli", YER.kilic.x + 0.9, YER.kilic.y + 0.4, 2.0, false)
	for i in 22:
		var x := r.randf_range(-17, 17)
		var z := -43 + r.randf() * 40
		var b := Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.5, 0.5))
		match i % 5:
			0: esya_koy("e_mizrak", x, z, -0.15, b)
			1: esya_koy("e_mizrakK", x, z, -0.1, b)
			2: esya_koy("e_kalkanM", x, z, 0.09, Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, 0.12))
			3: esya_koy("e_kalkanD", x, z, 0.09, Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, -0.15))
			4: esya_koy("e_kilic", x, z, 0.04, Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2))
	for q in [[-7.0, -24.0, 0.12], [9.0, -31.0, -0.2], [6.5, -9.0, 0.25]]:
		esya_koy("e_sancak", q[0], q[1], -0.2, Basis(Vector3.UP, q[0]) * Basis(Vector3.BACK, q[2]))
	ana.dunya.yer_oklari(46, r)


func basla(s: int) -> void:
	kapat()
	as_ = s
	acik = true
	t = 0
	at_sec = al("at")
	sargi = al("sargi")
	tuggos = al("tuggos")
	if s >= 60:
		k7.kur(s)
		return
	if s >= 50:
		k6.kur(s)
		return
	if s >= 40:
		k5.kur(s)
		return
	if s >= 30:
		k4.kur(s)
		return
	if s >= 20:
		yaz({n = 20})
		d3.kur()
		return
	if s >= 10:
		b2.kur(s)
		return
	var p: Vector2 = {1: Vector2(0, -33), 3: Vector2(-2, -14), 5: Vector2(-5, 12), 6: Vector2(-3, 34), 7: Vector2(0, -4.6), 8: MG + Vector2(2, 7)}[s]
	ana.harita("magara" if s == 7 else "meydan")
	ana.dunya.ortam("magara" if s == 7 else ("safak" if s == 8 else "firtina"))
	ana.hazirla(p.x, p.y, 0.0)
	ana.ordu.hik = true
	ana.silah = "kilic" if s >= 3 else "yok"
	ana.yay_var = s >= 5
	ana.tug = s >= 3
	ana.okum = 0 if s < 5 else (6 if s == 5 else 8)
	ana.surun = s == 1
	if s == 1:
		ana.h.can = 45
		ana.h.kl = "Surun_Loop"
	elif s < 7:
		ana.h.can = 75
	ana.ordu.at_var = s < 7 or (s == 8 and at_sec == true)
	if s > 1:
		yaz({n = s})
	if s < 7:
		meydan_kur(p)
		ana.ordu.ax = YER.at.x
		ana.ordu.az = YER.at.y
		ana.ordu.aa = 1.9
		if s <= 3:
			n1 = nobet(YER.kamp.x - 0.2, YER.kamp.y - 1.6, 0.0, {gor = 11.0})
		if s <= 5:
			n2 = nobet(YER.boru.x, YER.boru.y, PI, {t = "borucu", gor = 17.0, boru = true})
			esya_koy("e_yay", YER.yay.x, YER.yay.y, 0.55, Basis(Vector3.UP, 0.8) * Basis(Vector3.RIGHT, -0.35), "yay") if s < 5 else null
		if s == 1:
			esya_koy("e_tug", YER.tug.x, YER.tug.y, 0.12, Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, 1.25), "tug")
			esya_koy("e_kilic", YER.kilic.x, YER.kilic.y, 0.75, Basis(Vector3.UP, 1.1) * Basis(Vector3.RIGHT, PI - 0.2), "kilic")
			esya_koy("e_kalkan", YER.kilic.x - 0.6, YER.kilic.y + 0.2, 0.1, Basis(Vector3.RIGHT, 0.15), "kalkan")
	match s:
		1: s1()
		3: s3()
		5: s5()
		6: s6()
		7: s7()
		8: s8()


# ---------- sahneler ----------
func s1() -> void:
	perde_ac("Aldağ Beyliği bir günde düştü.\nMeydanda kimse sağ kalmadı sandılar.", 3.0, 1.6)
	sonra(1.2, func(): soyle("…Yağmur. Soğuk. Hâlâ nefes alıyorum.", 4.5))
	gorev_ver("Sancağa sürün", YER.tug)
	etk_kur(YER.tug, "Sancağı al", func():
		ana.tug = true
		esya_al("tug")
		as_ = 2
		ana.dunya.simsek()
		soyle("Aldağ’ın tuğu… İkiye bölünmüş. Ama hâlâ burada.", 4.5)
		gorev_ver("Bir silah bul", YER.kilic)
		etk_kur(YER.kilic, "Kılıcı al", func():
			esya_al("kilic")
			esya_al("kalkan")
			ana.surun = false
			ana.silah = "kilic"
			ana.h.can = maxf(ana.h.can, 75)
			ana.h.hiz = 1.0
			ana.ordu.oyna(ana.h, "Kalk")
			kalkt = 1.45
			soyle("Affet kardeşim. Sana artık gerekmiyor.", 3.5)))


func s3() -> void:
	as_ = 3
	yaz({n = 3})
	gorev_ver("Nöbetçiyi sessizce indir", n1)
	if n1.olu == 0:
		soyle("Ateşin başında biri var. Sırtı bana dönük.")


func s5() -> void:
	as_ = 5
	yaz({n = 5})
	gorev_ver("Borucuyu boru çalmadan indir", n2)
	soyle("Tepede biri daha. Elinde boru var, çalarsa hepsi gelir.")


func s6() -> void:
	as_ = 6
	yaz({n = 6})
	gorev_ver("Kaç")
	ana.cal("boru", 0, 0, -8)
	konus([["Uzaktan nal sesleri geliyor", "Nasıl kaçacaksın?"]], [
		["Ata bin: hızlı, ama iz bırakır", func():
			at_sec = true
			gorev_ver("Ata ulaş", YER.at)
			etk_kur(YER.at, "Ata bin", func():
				at_izin = true
				if ana.silah == "yay":
					ana.silah_deg()
				ana.binis()
				bin = true
				ipucu("at", "Solda sürükle: atı sür", "WASD: atı sür")
				for i in 3:
					var u = ana.ordu.kisi(1, "dusman", 3, YER.at.x + 8 + i * 3, YER.at.y - 26, 0.0)
					u.b.emir = "saldir"
					u.b.kos = true
				soyle("Atlılar! Arkana bakma.", 3)
				ana.cal("boru", 0, 0, 0)
				yol = YOLAT.duplicate()
				yol_son(), 3.0)],
		["Ormandan koş: yavaş, ama gizli", func():
			at_sec = false
			yol = YOLKOS.duplicate()
			nobet(-62, 40, 2.4, {gor = 12.0, tur = [Vector2(-62, 40), Vector2(-54, 30)]})
			nobet(-84, 2, 0, {gor = 12.0, tur = [Vector2(-86, -4), Vector2(-74, 4)]})
			nobet(-66, -55, -1, {gor = 12.0, tur = [Vector2(-66, -58), Vector2(-58, -50)]})
			soyle("Ormanda devriye var. Yavaş ve sessiz.", 4)
			yol_son()]])


func yol_son() -> void:
	gorev_ver("Mağaraya sür" if at_sec else "Mağaraya ulaş", yol[0])


func s7() -> void:
	ana.cy = 0.1
	til = ana.ordu.kisi(0, "tilbe", 2, 0.4, 3.6, PI)
	til.ad = "Tilbe"
	til.boy = 0.94
	til.sabit = "Yay_Cek"
	til.can = 6
	bekle = true
	gorev_ver("Işığa yaklaş", til)
	soyle("Burada biri var…")


func tilbe_konus() -> void:
	bekle = false
	gorev_ver("")
	ana.cy = atan2(til.x - ana.h.x, til.z - ana.h.z)
	ana.h.a = ana.cy
	var dev := func(s: String, g: int):
		tuggos = g
		yaz({tuggos = g})
		til.sabit = "Diz_Loop"
		konus([["Tilbe", s], ["Tilbe", "Ben Tilbe. Sabaha kadar okçuydum, şimdi topal bir okçuyum."], ["Heybende tek bir sargı var", "Kime?"]], [
			["Tilbe’nin yarasını sar", func(): sar(1, "Bunu unutmam. Ben borcumu okla öderim.")],
			["Kendi yaranı sar", func(): sar(0, "Doğrusu bu. Ayakta kalan taşır, yatan taşınır.")]])
	konus([["Karanlıktan bir ses", "Bir adım daha atarsan bu ok boğazına girer."], ["Yaralı okçu", "Söyle, kimsin?"]], [
		["Kırık tuğu göster", func(): dev.call("O tuğ… Düştüğünü gözümle gördüm. Demek biri yerden kaldırmış.", 1)],
		["Kılıcını yere bırak", func(): dev.call("Ya çok cesursun ya da çok yorgun. İkisi de olur.", 0)],
		["“Ben de senin gibi kaçıyorum.”", func(): dev.call("Bugün herkes kaçıyor. Otur, ama ellerini göreyim.", 0)]])


func sar(g: int, s: String) -> void:
	sargi = g
	yaz({sargi = g})
	konus([["Tilbe", s], ["Tilbe", "Sana bir şey diyeceğim. Savaştan önceki gece nöbetteydim."],
		["Tilbe", "Bizim kamptan göğe bir ateş oku yükseldi. Kızılova atlıları o işaretle geldi."],
		["Sen", "Bizim kampımızdan mı?"], ["Tilbe", "Bizimkinden. Biri kapıyı içeriden açtı."]], null,
		func(): kara("Biri sizi sattı.", func(): basla(8), 2.0))


func s8() -> void:
	ana.cy = 0.35
	til = ana.ordu.kisi(0, "tilbe", 2, MG.x - 1, MG.y + 6.5, 0.3)
	til.ad = "Tilbe"
	til.boy = 0.94
	til.can = 16.0 if sargi == 1 else 9.0
	til.enc = til.can
	ana.h.can = 100 if sargi == 0 else 65
	if at_sec:
		ana.ordu.ax = MG.x + 6
		ana.ordu.az = MG.y + 9
		ana.ordu.aa = 0.5
	sonra(2.6, func():
		if at_sec:
			konus([["Tilbe", "At izlerini sürmüşler. İki izci, aşağıdalar."], ["Tilbe", "Biri bile geri dönerse arkasından yüzü gelir. Sen öne çık, ben arkandan atarım."]], null, func():
				for q in [["dusman", 0, 6.0], ["dusmanO", 2, 13.0]]:
					var u = ana.ordu.kisi(1, q[0], q[1], MG.x + q[2], MG.y + 32, PI)
					u.b.emir = "saldir"
				izci = true
				at_izin = true
				gorev_ver("İzcilerin hiçbiri dönmesin")
				ana.cal("boru", 0, 0, -4))
		else:
			konus([["Tilbe", "Gece boyu dinledim. Kimse gelmedi, ormandan gelmen akıllıcaydı."], ["Tilbe", "Ama atımız yok, yolumuz uzun."]], null, son))


func son() -> void:
	gorev_ver("")
	konus([["Tilbe", "O tuğu sakla. Bir gün yeniden dikeceğiz." if tuggos == 1 else "Peki şimdi ne yapacaksın?"], ["Sen", "Önce adını öğreneceğim. Bizi satanın adını."]], null, func():
		kara("", func():
			yaz({n = 10, bitti = maxi(1, int(al("bitti", 0)))})
			var m := "Atla kaçtın, izciler seni buldu ama artık bir atın var." if at_sec else "Ormandan kaçtın, kimse izini bulamadı."
			m += "\n" + ("Tek sargını Tilbe’ye verdin, sana bir can borçlu." if sargi == 1 else "Yaranı kendin sardın, Tilbe topallayarak yürüyor.")
			kapat()
			ana.menu("Seni kim sattı?", m), 0.4))


func oldu() -> void:  # kahraman düştü
	if as_ == 20:
		d3.yenil()
	await get_tree().create_timer(2.0).timeout
	if not acik:
		return
	var v: VBoxContainer = ana.kart_ac()
	v.add_child(ana.yazi("Yere düştün", 28, true))
	v.add_child(ana.yazi("Köylüler seni bulur. Altınının bir kısmını ve askerlerinin yarısını kaybettin." if as_ == 20 else "Son sahneden devam edersin.", 14))
	v.add_child(ana.dugme("Yeniden dene", func():
		ana.kart_kapat()
		kara("", func(): basla(int(al("n", 1)) if int(al("n", 1)) > 0 else 1), 0.3), Color("#b3202a")))
	v.add_child(ana.dugme("Ana menü", func():
		kapat()
		ana.menu()))


# ---------- her kare ----------
func adim(dt: float) -> void:
	alt_t -= dt
	if kon.visible:
		kon.size = kon.get_combined_minimum_size()
		kon.position = Vector2((ana.kok.size.x - kon.size.x) / 2, ana.kok.size.y - kon.size.y - 12)
	if not don:
		for i in range(isler.size() - 1, -1, -1):
			isler[i][0] -= dt
			if isler[i][0] <= 0:
				var f: Callable = isler[i][1]
				isler.remove_at(i)
				f.call()
				if not acik:
					return
	if don or ana.bitti:
		return
	t += dt
	var h = ana.h
	var p := Vector2(h.x, h.z)
	var dus: Array = ana.ordu.l.filter(func(u): return u.tak == 1 and u.olu == 0)
	fark = 0
	for u in dus:
		if u.nobet:
			fark = maxf(fark, u.far)
	if etk_yakin():
		ipucu("al", "Ortadaki düğmeye dokun", "E: al")
	if kalkt > 0:
		kalkt -= dt
		if kalkt <= 0:
			s3()
		return
	if as_ >= 60:
		k7.adim(dt)
		return
	if as_ >= 50:
		k6.adim(dt)
		return
	if as_ >= 40:
		k5.adim(dt)
		return
	if as_ >= 30:
		k4.adim(dt)
		return
	if as_ >= 20:
		d3.adim(dt)
		return
	if as_ >= 10:
		b2.adim(dt)
		return
	match as_:
		1, 2:
			if as_ == 1 and t > 1.5:
				if not gor.has("yuru"):
					ipucu("yuru", "Solda sürükle: sürün", "WASD: sürün")
				else:
					ipucu("bak", "Sağda sürükle: etrafına bak", "Fareyi oynat: etrafına bak")
			yuruyus += h.hz * dt
			if yuruyus > 1.5:
				ip_bit("yuru")
			if ip == "bak":
				if bak0 < 0:
					bak0 = bakis
				if bakis - bak0 > 0.6:
					ip_bit("bak")
		3:
			if n1.olu == 0:
				if n1.nobet:
					if p.distance_to(Vector2(n1.x, n1.z)) < 3:
						ip_bit("sessiz")
						ipucu("vur", "Kırmızı düğme: vur", "Sol tık: vur")
					else:
						ipucu("sessiz", "Parmağını az sürükle: sessiz yürü", "Shift basılı: sessiz yürü")
				else:
					dovus_ip()
			else:
				ip_bit("vur")
				if ip == "sessiz":
					ip_bit("sessiz")
				as_ = 4
				soyle("Bir gölge gibi. Devam." if n1.sesiz else "Ses çıktı. Acele etmeliyim.", 3)
				gorev_ver("Devrilmiş arabaya bak", YER.yay)
				etk_kur(YER.yay, "Yayı al", func():
					esya_al("yay")
					ana.yay_var = true
					ana.okum = 6
					s5(), 2.4)
		5:
			if ana.silah != "yay":
				ipucu("silah", "Yay düğmesi: yaya geç", "Q: yaya geç")
			else:
				ip_bit("silah")
				ipucu("nisan", "Kırmızıyı basılı tut, sürükleyip nişan al, bırak", "Sol tuşu basılı tut, nişan al, bırak")
				if ana.okum < 6:
					ip_bit("nisan")
			if dus.is_empty():
				ip_bit("nisan")
				s6()
		6:
			if yol.size():
				if bin and h.hz > 6:
					ip_bit("at")
				if p.distance_to(yol[0]) < (9.0 if yol.size() > 1 else 5.0):
					yol.pop_front()
					if yol.size():
						yol_son()
					else:
						yaz({at = at_sec})
						kara("Kayaların arasında bir mağara.\nİçeride ateş ışığı var.", func(): basla(7), 2.0)
		7:
			if bekle and p.distance_to(Vector2(til.x, til.z)) < 4.6:
				tilbe_konus()
		8:
			if izci:
				dovus_ip()
				if dus.is_empty():
					izci = false
					gorev_ver("")
					sonra(1.5, son)
				elif hed == null or hed.olu > 0:
					hed = dus[0]


func fark_var() -> bool:  # yakında habersiz nöbetçi varsa eğilerek yürünür
	return ana.ordu.l.any(func(u): return u.nobet and u.olu == 0 and Vector2(u.x - ana.h.x, u.z - ana.h.z).length() < 22)


func dovus_ip() -> void:
	ip_bit("sessiz")
	if not gor.has("kalkan"):
		ipucu("kalkan", "Kalkan düğmesini basılı tut: vuruşu karşıla", "Sağ tuş basılı: kalkan")
		if ana.kalkan:
			kalk_t += 0.016
			if kalk_t > 0.3:
				ip_bit("kalkan")
	elif not gor.has("kacin"):
		ipucu("kacin", "Sıyrıl düğmesi: vuruştan kaç", "Boşluk: sıyrıl")
		if ana.kac_t > 0:
			ip_bit("kacin")


# ---------- çizim ----------
func metin(cn: Control, f: Font, m: String, y: float, b: int, r: Color, g := 560.0) -> void:
	var x: float = ana.kok.size.x / 2 - g / 2
	if y == 28 and emirli:  # can çubuğu ile emir düğmeleri arasına sığdır
		var yer: float = ana.kok.size.x - 216 - (286 if as_ == 20 else 206)
		while b > 10 and f.get_string_size(m, HORIZONTAL_ALIGNMENT_LEFT, -1, b).x > yer:
			b -= 1
		cn.draw_string_outline(f, Vector2(214, y), m, HORIZONTAL_ALIGNMENT_LEFT, yer, b, 5, Color(0, 0, 0, 0.6))
		cn.draw_string(f, Vector2(214, y), m, HORIZONTAL_ALIGNMENT_LEFT, yer, b, r)
		return
	cn.draw_string_outline(f, Vector2(x, y), m, HORIZONTAL_ALIGNMENT_CENTER, g, b, 5, Color(0, 0, 0, 0.6 * r.a))
	cn.draw_string(f, Vector2(x, y), m, HORIZONTAL_ALIGNMENT_CENTER, g, b, r)


func ciz(cn: Control, f: Font) -> void:
	if don:
		return
	var o: Vector2 = ana.kok.size
	if as_ == 20:
		d3.ciz(cn, f)
	var p = hedp()
	if gorev != "":
		var m := gorev
		if p != null:
			m += " · %d m" % int(p.distance_to(Vector2(ana.h.x, ana.h.z)))
		metin(cn, f, m, 28, 15, Color(1, 0.93, 0.8))
	if boss != null and boss.olu == 0:
		cn.draw_rect(Rect2(o.x / 2 - 130, 58, 260, 11), Color(0, 0, 0, 0.55))
		cn.draw_rect(Rect2(o.x / 2 - 128, 60, 256 * clampf(boss.can / boss.enc, 0, 1), 7), Color("#b8862e"))
		metin(cn, f, boss.ad, 54, 13, Color(1, 0.88, 0.65))
	if fark > 0.04:
		cn.draw_rect(Rect2(o.x / 2 - 60, 38, 120, 7), Color(0, 0, 0, 0.5))
		cn.draw_rect(Rect2(o.x / 2 - 59, 39, 118 * fark, 5), Color("#e8b84a").lerp(Color("#e0463a"), fark))
		metin(cn, f, "Fark ediliyorsun", 60, 12, Color(1, 0.85, 0.7))
	if ip != "":
		ip_t += ana.get_process_delta_time()
		if ip_t > 9:  # okunmuştur
			ip_bit(ip)
	if ip != "":
		metin(cn, f, ip_d if ana.dokunmatik else ip_f, 84, 16, Color("#ffd98a"))
	if alt_t > 0:
		metin(cn, f, alt, o.y - 92, 17, Color(1, 1, 1, minf(1, alt_t * 2)), 460)
	if p == null:
		return
	var w := Vector3(p.x, ana.dunya.yer(p.x, p.y) + (2.5 if not hed is Vector2 else 1.5), p.y)
	var arka: bool = ana.cam.is_position_behind(w)
	var e: Vector2 = ana.ic(ana.cam.unproject_position(w))
	if arka:
		e = Vector2(o.x - e.x, o.y * 0.55)
		e.x = 26.0 if e.x < o.x / 2 else o.x - 26
	e.x = clampf(e.x, 26, o.x - 26)
	e.y = clampf(e.y, 96, o.y - 120)
	var y := 6.0 + sin(Time.get_ticks_msec() * 0.005) * 1.5
	cn.draw_colored_polygon(PackedVector2Array([e + Vector2(0, y + 3), e + Vector2(-y, 0), e + Vector2(0, -y - 3), e + Vector2(y, 0)]), Color("#f0c060"))
