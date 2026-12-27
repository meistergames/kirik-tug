extends Node3D
# Kırık Tuğ — Godot savaş denemesi. Giriş, kamera, kahraman ve arayüz burada;
# askerler ordu.gd, köy ve ışık dunya.gd içinde.

const ORDU := preload("res://ordu.gd")
const DUNYA := preload("res://dunya.gd")
const KOMUTA := preload("res://komuta.gd")
const HIKAYE := preload("res://hikaye.gd")
const YER := Vector2(0, -37)  # savaş alanının ortası

var dunya: Node3D
var ordu: Node3D
var kmt: RefCounted
var hik: Node
var yay_var := true
var tug := false
var surun := false
var hal := {}  # haritanın hâli: kurulan köyler, kış, bahar
var kilik := 0  # 1 düşman kılığında, 2 tanındı
var yag := AudioStreamPlayer.new()
var cam := Camera3D.new()
var h: RefCounted  # kahraman
var cy := 0.0
var cp := 0.16
var cd := 4.4
var yakin := 1.0  # kullanıcının yakınlaştırması
var dokunmatik := true  # son kullanılan aygıt: parmak mı, fare ve klavye mi
var kilit_yok := 0
var kis := 0.0
var kG := 1.0
var yG := 1.0
var zG := 1.0
var git := Vector2.ZERO
var parmak := {}
var basla := false
var bitti := false
var vk := 0
var sira := 0.0
var vt := 0.0
var uzak := 0.0
var alcak := 0.0
var vur_ok := false
var kac_t := 0.0
var son_yara := 9.0
var dusen := 0
var sarsinti := 0.0
var sesci: Node
var adim_no := 0
var agiz_m := ""
var agiz_t := 0.0
var dur_t := 0.0  # isabet anında kısa duraksama
var izler := {}
var iz_no := 0
var serit_m := ImmediateMesh.new()  # kılıç izi
var serit: Array = []
var kon_u = null
var kon_a := 0.5
var kon_k := 0.0  # konuşma kamerası
var kon_p := Vector3.ZERO
var kon_b := Vector3.ZERO
var zor := 1  # 0 kolay, 1 normal, 2 zor
var silah := "kilic"
var okum := 20
var ger := 0.0
var geriyor := false
var kalkan := false
var atli := false
var agir := false
var basili := 0.0
var son_vurus := ""
var yak := 0.0  # nişan alırken kamera yaklaşır
var duyuru := ""
var duyuru_t := 0.0
var toz_t := 0.0
var toz := CPUParticles3D.new()
# ölçüm
var kare := PackedFloat32Array()
var gecen := 0.0
var secilen := 60
var olcek := 1.0
var golge := true
var yavas := 0.0
var goster := 0.0
# arayüz
var kok := Control.new()
var dik := false
var bilgi := Label.new()
var canlar: Control
var dugmeler: Control
var kart: PanelContainer
var gece_d: Button
var tema := Theme.new()
var baslik_yazi: FontFile
var ses := {}
var ses_no := 0
var sesler: Array[AudioStreamPlayer] = []


func _ready() -> void:
	dokunmatik = DisplayServer.is_touchscreen_available()
	hik = HIKAYE.new()
	hik.ana = self
	add_child(hik)
	ordu = ORDU.new()
	ordu.ana = self
	kmt = KOMUTA.new()
	kmt.ana = self
	add_child(ordu)
	cam.fov = 50
	cam.near = 0.1
	cam.far = 420
	add_child(cam)
	for a in ["celik0", "celik1", "celik2", "darbe0", "darbe1", "savur0", "savur1", "adim_toprak0", "adim_toprak1", "adim_toprak2", "adim_tas0", "adim_tas1", "adim_tas2", "adim_kar0", "adim_kar1", "adim_kar2", "nida0", "nida1", "nida2", "inilti0", "inilti1", "inilti2", "nara", "dusme", "ok_sap", "kalkan", "kisneme", "tik", "yay", "nal", "boru", "gok", "kapi"]:
		ses[a] = load("res://ses/%s.wav" % a)
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sesler.append(p)
	toz_kur()
	sesci = load("res://ses.gd").new()
	sesci.ana = self
	add_child(sesci)
	arayuz()
	get_viewport().size_changed.connect(boyut)
	boyut()
	hik.kur()
	yag.stream = load("res://ses/yagmur.wav")
	yag.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	yag.stream.loop_end = int(yag.stream.get_length() * yag.stream.mix_rate)
	yag.volume_db = -16
	add_child(yag)
	menu()


func harita(ad: String) -> void:
	if dunya and dunya.harita == ad and dunya.hal == hal:
		return
	if dunya:
		dunya.queue_free()
	dunya = DUNYA.new()
	dunya.harita = ad
	dunya.hal = hal
	add_child(dunya)
	if kal_iste != kalite:
		kalite_kur(kal_iste)
	else:
		dunya.gunes.shadow_enabled = golge
		dunya.kalite(kalite)
	soguk = true


var soguk := false  # yeni harita: malzemeler ve müzik karanlıkta hazırlanır
var yavas_n := 0
var kare_n := 0
var uzun := 0.0
var yur_a := 0.0  # nişandayken yürünen yön
var geri_adim := false


func isit() -> void:
	soguk = false
	sesci.isit(["cenk", "ruzgar", "cenk_ses"] + (["yol", "gece", "kuslar", "gece_ses"] if hik.as_ == 20 else ["meydan"]))
	var T := cam.global_transform
	var y := [Vector3(h.x, 0, h.z + 3)]
	for q in dunya.find_children("*", "OmniLight3D", true, false):
		if y.size() < 5:
			y.append(Vector3(q.global_position.x, 0, q.global_position.z + 1.5))
	var isik := dunya.find_children("*", "OmniLight3D", true, false).filter(func(q): return q.visible)
	var tv := toz.visible
	toz.visible = true
	var v := get_viewport()
	var sc := v.scaling_3d_scale
	for i in y.size() + 3:  # her ateşin yanı, yukarıdan bütün harita, sonra ikisi ateş ışığı olmadan
		var tepe := i == y.size() or i == y.size() + 2
		var p: Vector3 = y[i if i < y.size() else 0]
		p.y = dunya.yer(p.x, p.z)
		ordu.isit(p)
		if i == y.size() + 1:
			for q in isik:
				q.visible = false
		cam.global_transform = Transform3D(Basis(), p + (Vector3(0, 90, -60) if tepe else Vector3(0, 2.4, -5))).looking_at(p + Vector3.UP, Vector3.UP)
		for k in [1.0, 0.8]:  # hafifletilmiş görüntünün malzemeleri ayrıdır
			v.scaling_3d_scale = sc * k
			RenderingServer.force_draw(false)
	for q in isik:
		q.visible = true
	v.scaling_3d_scale = sc
	toz.visible = tv
	cam.global_transform = T
	ordu.ciz(cam.position, cy, 0.016)


func _notification(n: int) -> void:  # pencere bırakılınca basılı tuş takılı kalmasın
	if n in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT] and h:
		sifirla()


func sifirla() -> void:
	git = Vector2.ZERO
	parmak.clear()
	geriyor = false
	kalkan = false
	ger = 0
	basili = 0
	if h:
		h.hz = 0


func hazirla(x: float, z: float, a: float) -> void:
	kart_kapat()
	ordu.temizle(x, z)
	h = ordu.h
	h.a = a
	cy = a
	cp = 0.16
	savas_sifirla()


func kart_kapat() -> void:
	if kart:
		kart.queue_free()
		kart = null


const CESIT := {savur = 2, adim_toprak = 3, adim_tas = 3, adim_kar = 3, nida = 3, inilti = 3}


func adim_sesi() -> void:  # ayak yere değdikçe, zemine göre
	if atli or surun or h.hz < 0.5 or h.can <= 0 or not (ordu.ADIM.has(h.kl) or h.kl in ["Crouch_Fwd_Loop", "Kalkan_Yuru_Loop", "Yay_Yuru_Loop"]):
		return
	var f := int(fposmod(h.s / ordu.KL[h.kl][2], 1.0) * 2)
	if f == adim_no:
		return
	adim_no = f
	var z := "adim_toprak"
	if dunya.hal.get("kis", false):
		z = "adim_kar"
	elif dunya.harita in ["magara", "taht"] or dunya.harita == "ulukaya" and h.z > 33 or dunya.harita == "payitaht" and h.z > -3:
		z = "adim_tas"
	cal(z, 0, 0, -13 if h.kl == "Crouch_Fwd_Loop" else (-4 if h.hz > 3 else -8))


func cal(ad: String, x := 0.0, z := 0.0, guc := 0.0) -> void:
	var u := Vector2(x - h.x, z - h.z).length() if x != 0.0 or z != 0.0 else 0.0
	if u > 22.0:
		return
	if CESIT.has(ad):
		ad += str(randi() % CESIT[ad])
	var p := sesler[ses_no]
	ses_no = (ses_no + 1) % sesler.size()
	p.stream = ses[ad]
	p.volume_db = guc - 7.0 - u * 1.3
	p.pitch_scale = randf_range(0.9, 1.12)
	p.play()


# ---------- ekran ----------
func boyut() -> void:
	var w := Vector2(get_viewport().get_visible_rect().size)
	var k: float = DisplayServer.screen_get_scale()
	k = clampf(k, 1.0, 4.0)
	dik = DisplayServer.is_touchscreen_available() and w.y > w.x
	var l := Vector2(w.y, w.x) if dik else w
	var o := maxf(k, l.y / 460.0)
	kok.scale = Vector2(o, o)
	kok.size = l / o
	kok.rotation = PI / 2 if dik else 0.0
	kok.position = Vector2(w.x, 0) if dik else Vector2.ZERO
	cam.keep_aspect = Camera3D.KEEP_WIDTH if dik else Camera3D.KEEP_HEIGHT
	olcek = clampf(2.0 / k, 0.5, 0.999)  # tam 1 olursa ilk küçültmede bütün malzemeler yeniden derlenir
	get_viewport().msaa_3d = Viewport.MSAA_2X
	get_viewport().scaling_3d_scale = olcek


func ic(p: Vector2) -> Vector2:
	return kok.get_transform().affine_inverse() * p


func yazi(m: String, b: int, serif := false) -> Label:
	var l := Label.new()
	l.text = m
	l.add_theme_font_size_override("font_size", b)
	if serif:
		l.add_theme_font_override("font", baslik_yazi)
	return l


func kutu(c: Color, r := 8, p := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(p)
	return s


func dugme(m: String, f: Callable, c := Color("#4a3338")) -> Button:
	var b := Button.new()
	b.text = m
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 44)
	b.add_theme_stylebox_override("normal", kutu(c))
	b.add_theme_stylebox_override("hover", kutu(c.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", kutu(c.darkened(0.2)))
	b.pressed.connect(func(): cal("tik", 0, 0, -6))
	b.pressed.connect(f)
	return b


func arayuz() -> void:
	var kat := CanvasLayer.new()
	add_child(kat)
	var iy: FontFile = load("res://yazi/inter-latin.woff2")
	iy.fallbacks = [load("res://yazi/inter-latin-ext.woff2")]
	baslik_yazi = load("res://yazi/alegreya-latin.woff2")
	baslik_yazi.fallbacks = [load("res://yazi/alegreya-latin-ext.woff2")]
	tema.default_font = iy
	tema.default_font_size = 15
	kok.theme = tema
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kat.add_child(kok)
	bilgi.position = Vector2(16, 60)
	bilgi.modulate.a = 0.6
	bilgi.add_theme_font_size_override("font_size", 11)
	bilgi.add_theme_constant_override("outline_size", 4)
	bilgi.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	kok.add_child(bilgi)
	canlar = Control.new()
	canlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canlar.set_anchors_preset(Control.PRESET_FULL_RECT)
	canlar.draw.connect(ciz_canlar)
	canlar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var im: Image = load("res://simge.png").get_image()
	im.generate_mipmaps()
	simge_d = ImageTexture.create_from_image(im)
	kok.add_child(canlar)


func vur_yer() -> Vector2:
	return Vector2(kok.size.x - 84, kok.size.y - 80)


func kac_yer() -> Vector2:
	return Vector2(kok.size.x - 56, kok.size.y - 176)


func kalkan_yer() -> Vector2:
	return Vector2(kok.size.x - 182, kok.size.y - 50)


func silah_yer() -> Vector2:
	return Vector2(kok.size.x - 150, kok.size.y - 140)


func at_yer() -> Vector2:
	return Vector2(kok.size.x / 2, kok.size.y - 34)


func at_yakin() -> bool:
	if hik.acik and (not hik.at_izin or hik.as_ == 6 and atli or not ordu.at_var):
		return false
	return atli or Vector2(ordu.ax - h.x, ordu.az - h.z).length() < 3.6


func haber(m: String) -> void:
	duyuru = m
	duyuru_t = 1.5


func toz_kur() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.7, 0.7)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	var r := Gradient.new()
	r.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	g.gradient = r
	g.width = 32
	g.height = 32
	m.albedo_texture = g
	q.material = m
	toz.mesh = q
	toz.amount = 26
	toz.lifetime = 1.1
	toz.local_coords = false
	toz.emitting = false
	toz.visible = false
	toz.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	toz.emission_sphere_radius = 0.45
	toz.direction = Vector3.UP
	toz.spread = 60
	toz.initial_velocity_min = 0.4
	toz.initial_velocity_max = 1.2
	toz.gravity = Vector3(0, -0.4, 0)
	toz.scale_amount_min = 0.7
	toz.scale_amount_max = 1.9
	var ra := Gradient.new()
	ra.colors = PackedColorArray([Color(0.62, 0.52, 0.42, 0.34), Color(0.62, 0.52, 0.42, 0)])
	toz.color_ramp = ra
	add_child(toz)
	iz_kur()


const SIM := {kilic = 0, yay = 1, kalkan = 2, siyril = 3, at = 4, altin = 5, asker = 6, nam = 7, gunes = 8, hucum = 9, tut = 10, izle = 11, komuta = 12, harita = 13, daire = 14, halka = 15}
var simge_d: Texture2D


func simge(ad: String, o: Vector2, b: float, r := Color.WHITE) -> void:  # hepsi tek dokuda, tek çizimde gider
	var i: int = SIM[ad]
	canlar.draw_texture_rect_region(simge_d, Rect2(o - Vector2(b, b) / 2, Vector2(b, b)), Rect2(i % 4 * 128, i / 4 * 128, 128, 128), r)


func ciz_canlar() -> void:
	if h == null or not basla or (hik.acik and hik.don):
		return
	var f := tema.default_font
	canlar.draw_rect(Rect2(16, 16, 190, 12), Color(0, 0, 0, 0.5))
	canlar.draw_rect(Rect2(18, 18, 186 * clampf(h.can / 100.0, 0, 1), 8), Color("#c23a3a"))
	if hik.acik:
		hik.ciz(canlar, f)
	else:
		ordu_cubugu(f)
	if bitti or hik.don:
		return
	kmt.ciz(canlar, f)
	if duyuru_t > 0:
		var a := minf(1, duyuru_t * 2)
		canlar.draw_string_outline(f, Vector2(kok.size.x / 2 - 150, 92), duyuru, HORIZONTAL_ALIGNMENT_CENTER, 300, 17, 5, Color(0, 0, 0, 0.5 * a))
		canlar.draw_string(f, Vector2(kok.size.x / 2 - 150, 92), duyuru, HORIZONTAL_ALIGNMENT_CENTER, 300, 17, Color(1, 0.9, 0.7, a))
	if kmt.acik:
		return
	var koyu := Color(0.2, 0.14, 0.16, 0.7)
	if hik.etk_yakin():
		var r := Rect2(at_yer() - Vector2(62, 18), Vector2(124, 38))
		canlar.draw_style_box(kutu(Color("#c79a4a"), 19, 0), r)
		canlar.draw_string(f, r.position + Vector2(0, 25), hik.etk.ad + ("" if dokunmatik else " (E)"), HORIZONTAL_ALIGNMENT_CENTER, 124, 15, Color("#2a1a20"))
	var dl := [[vur_yer(), 46.0, "kilic" if silah == "kilic" else "yay", Color(0.68, 0.15, 0.17, 0.85)], [silah_yer(), 32.0, "yay" if silah == "kilic" else "kilic", koyu]]
	if surun or silah == "yok":
		dl = []
	elif not yay_var:
		dl.pop_back()
	if not atli and not surun and silah != "yok":
		dl.append([kac_yer(), 32.0, "siyril", koyu])
		if silah == "kilic":
			dl.append([kalkan_yer(), 36.0, "kalkan", Color(0.42, 0.3, 0.2, 0.9) if kalkan else koyu])
	if at_yakin():
		dl.append([at_yer(), 30.0, "at", Color(0.45, 0.32, 0.14, 0.85) if not atli else koyu])
	if silah == "yay":
		var c := kok.size / 2
		var r := lerpf(17, 6, clampf(ger, 0, 1))
		canlar.draw_arc(c, r, 0, TAU, 28, Color(1, 1, 1, 0.85), 1.6, true)
		canlar.draw_circle(c, 1.8, Color(1, 1, 1, 0.9))
	for d in dl:
		var bas_: bool = d[0] == vur_yer() and (basili > 0 or geriyor)
		simge("daire", d[0], d[1] * 2.08, d[3].lightened(0.12) if bas_ else d[3])
		simge("halka", d[0], d[1] * 2.08, Color(1, 1, 1, 0.6 if bas_ else 0.38))
		simge(d[2], d[0] - Vector2(0, 0 if dokunmatik else d[1] * 0.12), d[1] * (1.02 if bas_ else 1.12), Color(1, 0.96, 0.88))
		if not dokunmatik:
			var tus: String = "" if d[0] == vur_yer() else {yay = "Q", kilic = "Q", siyril = "boşluk", kalkan = "sağ tık", at = "F"}.get(d[2], "")
			canlar.draw_string(f, d[0] + Vector2(-50, d[1] * 0.78), tus, HORIZONTAL_ALIGNMENT_CENTER, 100, 11, Color("#ffd98a"))
	if not dokunmatik and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and kilit_yok < 2:
		canlar.draw_string_outline(f, Vector2(kok.size.x / 2 - 200, kok.size.y - 14), "Tıkla", HORIZONTAL_ALIGNMENT_CENTER, 400, 13, 4, Color(0, 0, 0, 0.6))
		canlar.draw_string(f, Vector2(kok.size.x / 2 - 200, kok.size.y - 14), "Tıkla", HORIZONTAL_ALIGNMENT_CENTER, 400, 13, Color("#ffd98a"))
	if silah == "yay":
		canlar.draw_string(f, vur_yer() + Vector2(-50, 26 if dokunmatik else 32), "%d ok" % okum, HORIZONTAL_ALIGNMENT_CENTER, 100, 13)
	for q in parmak.values():
		if q.r == "j":
			simge("halka", q.b, 96, Color(1, 1, 1, 0.45))
			simge("daire", q.b + git * Vector2(44, -44), 42, Color(1, 1, 1, 0.35))
	if h.can < 35 and h.can > 0:
		canlar.draw_rect(Rect2(Vector2.ZERO, kok.size), Color(0.5, 0, 0, 0.16 * (1.0 - h.can / 35.0) + 0.04))


func ordu_cubugu(f: Font) -> void:  # iki ordunun kalan gücü
	var o := 342.0
	var m: int = ordu.mavi
	var k: int = ordu.kizil
	canlar.draw_rect(Rect2(o - 122, 16, 244, 10), Color(0, 0, 0, 0.5))
	var g := 240.0 * m / maxf(1, m + k)
	canlar.draw_rect(Rect2(o - 120, 18, g, 6), Color("#5c8fc0"))
	canlar.draw_rect(Rect2(o - 120 + g, 18, 240 - g, 6), Color("#a8483a"))
	canlar.draw_string_outline(f, Vector2(o - 120, 44), "Aldağ %d" % m, HORIZONTAL_ALIGNMENT_LEFT, 120, 14, 4, Color(0, 0, 0, 0.55))
	canlar.draw_string(f, Vector2(o - 120, 44), "Aldağ %d" % m, HORIZONTAL_ALIGNMENT_LEFT, 120, 14)
	canlar.draw_string_outline(f, Vector2(o, 44), "Kızılova %d" % k, HORIZONTAL_ALIGNMENT_RIGHT, 120, 14, 4, Color(0, 0, 0, 0.55))
	canlar.draw_string(f, Vector2(o, 44), "Kızılova %d" % k, HORIZONTAL_ALIGNMENT_RIGHT, 120, 14)


func kart_ac() -> VBoxContainer:
	kart_kapat()
	var orta := CenterContainer.new()
	kart = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", kutu(Color(0.165, 0.102, 0.125, 0.94), 8, 18))
	var tasi := Control.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(orta)
	orta.add_child(kart)
	tasi.queue_free()
	kart.tree_exited.connect(orta.queue_free)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	v.custom_minimum_size.x = 340
	kart.add_child(v)
	return v


func menu(bas := "Kırık Tuğ", m := "Yenik bir asker. Kırık bir sancak.\nPadişahlığa uzanan yol.") -> void:
	hik.kapat()
	harita("meydan")
	dunya.ortam("firtina" if bas == "Kırık Tuğ" else "safak")
	ordu.temizle(0, -30)
	h = ordu.h
	h.a = 0.4
	h.kl = "Surun_Loop"
	h.hiz = 0.0
	surun = true
	silah = "yok"
	tug = false
	atli = false
	basla = false
	bitti = false
	ordu.at_var = false
	hik.meydan_kur(Vector2(0, -30))
	cy = 0.4
	if hik.perde.modulate.a > 0.01:
		hik.perde_ac("", 0.1)
	hik.don = false
	var v := kart_ac()
	v.add_child(yazi(bas, 36, true))
	var a := yazi(m, 15)
	a.modulate.a = 0.85
	v.add_child(a)
	var n: int = hik.al("n", 0)
	if n > 1:
		v.add_child(dugme("Hikâyeye devam et", func():
			kart_kapat()
			hik.kara("", func(): hik.basla(n), 0.3), Color("#b3202a")))
	var bt: int = hik.al("bitti", 0)
	if n <= 1:
		var ad: Array = [["Hikâyeye başla", 1], ["2. bölüm: Aldağ Düşmedi", 10], ["3. bölüm: Serbest Aldağ", 20], ["4. bölüm: Ulukaya Kalesi", 30], ["5. bölüm: Kızılova Yolu", 40], ["6. bölüm: Kar Eriyene Kadar", 20], ["7. bölüm: Taht", 60]][mini(bt, 6)]
		v.add_child(dugme(ad[0], func():
			kart_kapat()
			hik.kara("", func(): hik.basla(ad[1]), 0.0), Color("#b3202a")))
	var br := HBoxContainer.new()
	br.add_theme_constant_override("separation", 8)
	var bl := yazi("Bölüm", 14)
	bl.modulate.a = 0.7
	br.add_child(bl)
	for q in [["1", 1], ["2", 10], ["3", 20], ["4", 30], ["5", 40], ["6", 50], ["7", 60]]:
		var dg := dugme(q[0], func():
			kart_kapat()
			hik.yaz({bol = "dunya"})
			var s0: int = q[1]
			if s0 == 50:  # kıştan başlar; sırası gelmemişse deneme kaydıyla
				s0 = 20
				hik.d3.yukle()
				if not hik.d3.D.g in [7, 8, 9]:
					hik.d3.deneme_kur()
			hik.kara("", func(): hik.basla(s0), 0.0))
		dg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		br.add_child(dg)
	v.add_child(br)
	var sr := HBoxContainer.new()
	sr.add_theme_constant_override("separation", 8)
	zor = hik.al("zor", 1)
	sesci.acik = hik.al("muzik", 1) == 1
	for q in [["Savaş alanı", savas_menu], ["Müzik: %s" % ("Açık" if sesci.acik else "Kapalı"), func():
		hik.yaz({muzik = 0 if sesci.acik else 1})
		menu(bas, m)], ["Zorluk: %s" % ["Kolay", "Normal", "Zor"][zor], func():
		hik.yaz({zor = (zor + 1) % 3})
		menu(bas, m)], ["Kontroller", kontrol_karti]]:
		var dg := dugme(q[0], q[1])
		dg.custom_minimum_size = Vector2(0, 40)
		dg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sr.add_child(dg)
	v.add_child(sr)


func kontrol_karti() -> void:
	var v := kart_ac()
	v.add_child(yazi("Kontroller", 26, true))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 3)
	var l := [["Solda sürükle", "yürü"], ["Sağda sürükle", "etrafına bak"], ["İki parmak", "yakınlaş, uzaklaş"], ["Vur", "dokun: vuruş, basılı tut: ağır vuruş"], ["Yay", "yaya geç; basılı tut, nişan al, bırak"], ["Kalkan", "basılı tut"], ["Sıyrıl", "vuruştan kaç"]] if dokunmatik else [["W A S D", "yürü"], ["Fare", "etrafına bak (tıkla: fareyi kilitle, Esc: bırak)"], ["Tekerlek, + ve −", "yakınlaş, uzaklaş"], ["Sol tık", "vur; basılı tut: ağır vuruş"], ["Q", "kılıç ve yay arasında geç"], ["Yayda sol tık", "basılı tut, nişan al, bırak"], ["Sağ tık", "kalkan"], ["Boşluk", "sıyrıl"], ["E", "al, konuş"], ["F", "ata bin, in"], ["1  2  3", "Hücum, Tut, Peşimden"], ["C", "komutan modu"], ["M", "harita"]]
	for q in l:
		var a := yazi(q[0], 14)
		a.add_theme_color_override("font_color", Color("#e0b060"))
		g.add_child(a)
		g.add_child(yazi(q[1], 14))
	v.add_child(g)
	v.add_child(yazi("Simgeler: game-icons.net (CC BY 3.0)", 11))
	v.add_child(dugme("Geri", menu))


func savas_menu() -> void:
	hik.kapat()
	yakin = 1.0
	basla = false
	surun = false
	silah = "kilic"
	tug = false
	harita("kavakalti")
	ordu.kur(60)
	h = ordu.h
	var v := kart_ac()
	v.add_child(yazi("Kavakaltı önünde savaş", 28, true))
	var a := yazi("Solda sürükle: yürü. Sağda sürükle: bak.\nKılıçta basılı tut: ağır vuruş. Yayda basılı tut, sürükle, bırak.\nAtın yanında: Bin. Sağ üstte emirler ve Komuta." if dokunmatik else "WASD yürü, sol tuş vur, sağ tuş kalkan, boşluk sıyrıl.\nQ yay, basılı tut ve bırak. F ata bin. 1 2 3 emir, C komuta.", 14)
	a.modulate.a = 0.85
	v.add_child(a)
	var s := HBoxContainer.new()
	s.add_theme_constant_override("separation", 8)
	var l: Array[Button] = []
	for n in [40, 60, 100]:
		var b := dugme("%d asker" % n, func(): pass)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			secilen = n
			for q in l:
				q.modulate = Color.WHITE if q == b else Color(1, 1, 1, 0.55))
		b.modulate.a = 1.0 if n == secilen else 0.55
		l.append(b)
		s.add_child(b)
	v.add_child(s)
	gece_d = dugme("Gece savaşı" if not dunya.gece else "Akşam savaşı", func():
		dunya.isik(not dunya.gece)
		gece_d.text = "Gece savaşı" if not dunya.gece else "Akşam savaşı")
	v.add_child(gece_d)
	v.add_child(dugme("Savaşa gir", savas, Color("#b3202a")))
	v.add_child(dugme("Ana menü", menu))


func savas() -> void:
	kart_kapat()
	hik.kapat()
	var gk: bool = dunya.gece
	harita("kavakalti")
	dunya.isik(gk)
	ordu.kur(secilen)
	h = ordu.h
	cy = 0
	cp = 0.16
	yay_var = true
	tug = false
	surun = false
	savas_sifirla()
	haber("Askerlerin emir bekliyor")
	duyuru_t = 3.0


func savas_sifirla() -> void:
	basla = true
	kmt.acik = false
	dunya.uzak_bak(false)
	bitti = false
	dusen = 0
	gecen = 0
	vt = 0
	kac_t = 0
	son_yara = 9
	silah = "kilic"
	okum = 20
	ger = 0
	geriyor = false
	kalkan = false
	atli = false
	agir = false
	basili = 0
	duyuru_t = 0
	h.bel = 0
	kare.clear()
	git = Vector2.ZERO
	parmak.clear()


func bitir(kazandi: bool) -> void:
	if bitti:
		return
	bitti = true
	if hik.acik:
		hik.oldu()
		return
	if kmt.acik:
		kmt.ac(false)
	await get_tree().create_timer(2.2).timeout
	var v := kart_ac()
	var m := "Meydan Aldağ'ın" if kazandi else ("Yere düştün" if h.can <= 0 else "Meydan Kızılova'nın")
	v.add_child(yazi(m, 28, true))
	v.add_child(yazi("Senin düşürdüğün düşman: %d" % dusen, 15))
	var k := kare.duplicate()
	k.sort()
	if k.size() > 30:
		var t := 0.0
		for q in k:
			t += q
		var ort := k.size() / t
		var kotu := 1.0 / k[int(k.size() * 0.95)]
		v.add_child(yazi("%d asker, ortalama %d kare/sn, en kötü an %d" % [secilen, round(ort), round(kotu)], 15))
		var e := yazi("40 ve üstü akıcıdır. Görüntü keskinliği %%%d%s." % [round(100 * get_viewport().scaling_3d_scale / olcek), "" if golge else ", gölgeler kapandı"], 13)
		e.modulate.a = 0.75
		v.add_child(e)
	v.add_child(dugme("Yeniden savaş", savas_menu, Color("#b3202a")))
	v.add_child(dugme("Ana menü", menu))


# ---------- giriş ----------
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		dokunmatik = true
	elif e is InputEventKey or e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION and (not e is InputEventMouseMotion or e.relative.length() > 3):
		dokunmatik = false
	if not basla or bitti or hik.don:
		return
	if e is InputEventMouseButton and e.pressed and not kmt.acik and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		yaklas(0.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.09)
		return
	if e is InputEventKey and e.pressed and e.keycode in [KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT, KEY_EQUAL]:
		yaklas(1.09 if e.keycode in [KEY_MINUS, KEY_KP_SUBTRACT] else 0.92)
		return
	if e is InputEventKey and hik.acik and e.pressed and not e.echo and e.physical_keycode == KEY_E:
		hik.etk_yap()
	if e is InputEventKey and hik.acik and hik.emirli and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_C when hik.as_ == 20 and (kmt.acik or hik.d3.er_say() >= 8): kmt.ac(not kmt.acik)
			KEY_M when hik.as_ == 20 and not kmt.acik: hik.d3.harita()
			KEY_1: kmt.emir("saldir")
			KEY_2: kmt.emir("tut")
			KEY_3: kmt.emir("izle")
	if e is InputEventKey and not hik.acik and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_C, KEY_TAB: kmt.ac(not kmt.acik)
			KEY_1: kmt.emir("saldir")
			KEY_2: kmt.emir("tut")
			KEY_3: kmt.emir("izle")
	if kmt.acik:
		kmt.giris(e)
		return
	if e is InputEventScreenTouch:
		var p := ic(e.position)
		if e.pressed:
			if kmt.dugme_bas(p):
				pass
			elif hik.etk_yakin() and p.distance_to(at_yer()) < 62:
				hik.etk_yap()
			elif hik.acik and (surun or silah == "yok") and p.x > kok.size.x * 0.45:
				parmak[e.index] = {r = "b", b = p, s = p}
			elif p.distance_to(vur_yer()) < 52:
				parmak[e.index] = {r = "v", b = p, s = p}
				bas()
			elif not atli and p.distance_to(kac_yer()) < 40:
				siyril()
			elif yay_var and p.distance_to(silah_yer()) < 38:
				silah_deg()
			elif not atli and silah == "kilic" and p.distance_to(kalkan_yer()) < 44:
				parmak[e.index] = {r = "k", b = p, s = p}
				kalkan = true
			elif at_yakin() and p.distance_to(at_yer()) < 38:
				binis()
			elif p.x < kok.size.x * 0.45 and not parmak.values().any(func(q): return q.r == "j"):
				parmak[e.index] = {r = "j", b = p, s = p, t = Time.get_ticks_msec()}
			else:
				parmak[e.index] = {r = "b", b = p, s = p}
			# iki parmak birlikte boş yere konduysa yakınlaştırma
			var bos: Array = parmak.keys().filter(func(i): return parmak[i].r == "b" or parmak[i].r == "j" and Time.get_ticks_msec() - parmak[i].get("t", 0) < 220 and git.length() < 0.35)
			if parmak.has(e.index) and parmak[e.index].r in ["b", "j"] and bos.size() == 2:
				for i in bos:
					parmak[i].r = "z"
				git = Vector2.ZERO
				kis = parmak[bos[0]].s.distance_to(parmak[bos[1]].s)
		else:
			if parmak.has(e.index):
				match parmak[e.index].r:
					"j": git = Vector2.ZERO
					"v": birak()
					"k": kalkan = false
			parmak.erase(e.index)
	elif e is InputEventScreenDrag and parmak.has(e.index):
		var p := ic(e.position)
		var q: Dictionary = parmak[e.index]
		if q.r == "j":
			var g: Vector2 = ((p - q.b) / 44.0).limit_length(1.0) * Vector2(1, -1)
			var ac := absf(atan2(g.x, g.y))  # ileri (veya geri) iterken ufak yana kayma sayılmaz
			if ac < 0.24 or ac > PI - 0.24:
				g.x = 0
			elif ac < 0.5:
				g.x *= (ac - 0.24) / 0.26
			git = g
		elif q.r == "z":
			q.s = p
			var iki: Array = parmak.values().filter(func(w): return w.r == "z")
			if iki.size() == 2:
				var u: float = iki[0].s.distance_to(iki[1].s)
				if u > 12 and kis > 12:
					yaklas(kis / u)
				kis = u
		else:
			cy -= (p.x - q.s.x) * 0.0052
			hik.bakis += absf(p.x - q.s.x) * 0.0052
			cp = clampf(cp + (p.y - q.s.y) * 0.0045, -0.2, 0.8)
		q.s = p
	elif e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e is InputEventMouseMotion:
			cy -= e.relative.x * 0.003 / kok.scale.x
			hik.bakis += absf(e.relative.x) * 0.003
			cp = clampf(cp + e.relative.y * 0.003 / kok.scale.x, -0.2, 0.8)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and (kmt.dugme_bas(ic(e.position)) or fare_dugme(ic(e.position))):
				pass
			elif e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and kilit_yok < 2:
				kilit_yok += 1  # tarayıcı izin vermezse iki denemeden sonra kilitsiz sürer
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			elif e.pressed:
				bas()
			else:
				birak()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			kalkan = e.pressed and silah == "kilic" and not atli
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_SPACE: siyril()
			KEY_Q: silah_deg()
			KEY_F:
				if hik.etk_yakin():
					hik.etk_yap()
				else:
					binis()


func yaklas(k: float) -> void:
	yakin = clampf(yakin * k, 0.55, 2.2)


func fare_dugme(p: Vector2) -> bool:  # fareyle ekrandaki düğmeye tıklama
	if hik.etk_yakin() and p.distance_to(at_yer()) < 62:
		hik.etk_yap()
	elif surun or silah == "yok":
		return false
	elif yay_var and p.distance_to(silah_yer()) < 34:
		silah_deg()
	elif not atli and p.distance_to(kac_yer()) < 34:
		siyril()
	elif at_yakin() and p.distance_to(at_yer()) < 34:
		binis()
	else:
		return false
	return true


func fare_adim() -> void:  # konuşma, menü ve komutada imleç serbest
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		kilit_yok = 0
		if not basla or bitti or hik.don or kmt.acik or kart != null or dokunmatik:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func bas() -> void:
	if silah == "yok" or surun:
		return
	basili = 0.0001
	if silah == "kilic":
		vurus()
	elif okum > 0 and h.can > 0 and kac_t <= 0:
		geriyor = true
		ger = 0
	else:
		haber("Ok kalmadı")


func birak() -> void:
	basili = 0
	if geriyor:
		if ger > 0.3:
			ok_birak()
		geriyor = false
		ger = 0


func silah_deg() -> void:
	if h.can <= 0 or kac_t > 0 or not yay_var or silah == "yok":
		return
	silah = "yay" if silah == "kilic" else "kilic"
	kalkan = false
	geriyor = false
	ger = 0
	vt = 0
	basili = 0
	cal("savur", 0, 0, -9)


func binis() -> void:
	if h.can <= 0 or kac_t > 0 or not at_yakin():
		return
	atli = not atli
	if atli:
		cal("kisneme", 0, 0, -7)
	kalkan = false
	vt = 0
	h.hz = 0
	if atli:
		h.x = ordu.ax
		h.z = ordu.az
		h.a = ordu.aa
	else:
		h.yy = 0
		h.bel = 0
		h.x += cos(h.a) * 1.1
		h.z -= sin(h.a) * 1.1
		ordu.at_oyna("Idle_Loop")


# ekranın ortasındaki nokta; yakındaki düşmana hafif yardım
func nisan() -> Vector3:
	var p := cam.position
	var f := Vector3(sin(cy) * cos(cp), -sin(cp), cos(cy) * cos(cp))
	var en := 0.05
	var s := Vector3.ZERO
	for u in ordu.l:
		if not u.tak or u.olu > 0:
			continue
		var yy: float = dunya.yer(u.x, u.z) + (u.yy if u.sur else 0.0)
		var q := Vector3(u.x, yy + 1.25, u.z) - p
		var t := q.dot(f)
		if t < 2 or t > 60:
			continue
		var d := (q - f * t).length() / t
		if d < maxf(en, 0.45 / t):
			en = d
			var y := clampf((p + f * t).y, yy + 0.5, yy + 1.75)
			s = Vector3(u.x, y, u.z)
	if s != Vector3.ZERO:
		return s
	for i in 60:
		p += f
		if p.y < dunya.yer(p.x, p.z):
			break
	return p


func ok_birak() -> void:
	var g := clampf(ger, 0, 1)
	var n := nisan()
	var y: float = dunya.yer(h.x, h.z) + 1.5 + h.yy
	var a := Vector3(h.x, y, h.z)
	var d := Vector2(n.x - h.x, n.z - h.z).length()
	var hiz := 42.0 * (0.45 + 0.55 * g)
	var t := maxf(d / hiz, 0.03)
	var v := Vector3((n.x - a.x) / t, (n.y - y) / t + 4.9 * t, (n.z - a.z) / t)
	ordu.firlat(a + v.normalized() * 0.5, v, 0, (3.0 + 4.0 * g) * yG, true)
	okum -= 1
	vt = 0.42
	h.hiz = 1.0
	ordu.oyna(h, "At_Yay_At" if atli else "Yay_At")
	cal("yay", 0, 0, 3)


func vurus(ag := false) -> void:
	if h.can <= 0 or kac_t > 0:
		return
	if vt > 0.12:
		sira = 0.35
		return
	agir = ag
	var l := [["Sword_Regular_A", 1.2, 0.3], ["Sword_Regular_B", 1.2, 0.35], ["Sword_Regular_C", 2.6, 0.3], ["Sword_Attack", 2.4, 0.36]]
	if atli:
		l = [["At_Vur_A", 1.1, 0.3], ["At_Vur_B", 1.2, 0.35], ["At_Vur_C", 2.4, 0.36]]
	elif ag:
		l = [["Sword_Attack", 1.7, 0.36]]
	l = l.filter(func(q): return q[0] != son_vurus or ag)
	var a: Array = l[randi() % l.size()]
	son_vurus = a[0]
	kalkan = false
	h.hiz = a[1]
	ordu.oyna(h, a[0])
	vt = ordu.KL[a[0]][2] / a[1]
	vur_ok = false
	h.vur_an = ordu.KL[a[0]][2] * a[2]
	cal("savur", 0, 0, -1)
	if ag or randf() < 0.16:
		cal("nida", 0, 0, -2)


func siyril() -> void:
	if h.can <= 0 or kac_t > 0 or atli or surun or silah == "yok":
		return
	kalkan = false
	geriyor = false
	ger = 0
	h.hiz = 2.3
	ordu.oyna(h, "Roll")
	kac_t = ordu.KL["Roll"][2] / 2.3
	vt = 0
	sira = 0
	if git.length() > 0.2:
		h.a = yonu(git.x, git.y)


func yonu(x: float, y: float) -> float:
	var s := sin(cy)
	var c := cos(cy)
	return atan2(s * y - c * x, c * y + s * x)


func yaralan(g: float, x: float, z: float) -> void:
	if kac_t > 0.12 or h.can <= 0 or bitti:
		return
	if kalkan and vt <= 0 and absf(angle_difference(h.a + h.bel, atan2(x - h.x, z - h.z))) < 1.25:
		cal("kalkan", 0, 0, 3)
		cal("celik%d" % (randi() % 3), 0, 0, -4)
		sarsinti = 0.1
		h.yn = atan2(x - h.x, z - h.z)
		iz("kivilcim", h, 1.35)
		return
	h.can -= g * zG * [0.62, 1.0, 1.35][zor]
	h.yn = atan2(x - h.x, z - h.z)
	iz("kan", h, 1.3)
	cal("inilti", 0, 0, 0)
	son_yara = 0
	sarsinti = 0.22
	cal("darbe%d" % (randi() % 2), 0, 0, 3)
	if h.can <= 0:
		if atli:
			binis_dus()
		h.hiz = 1.0
		ordu.oyna(h, ordu.olum(h))
		bitir(false)


func at_birak() -> void:  # hikâyede attan inme
	binis_dus()
	ordu.at_oyna("Idle_Loop")


func binis_dus() -> void:
	atli = false
	h.yy = 0
	h.bel = 0
	h.x += cos(h.a) * 1.1
	h.z -= sin(h.a) * 1.1
	ordu.at_oyna("Run_Loop")


# ---------- her kare ----------
func _process(ham_dt: float) -> void:
	var dt := minf(0.05, duz_dt(ham_dt))
	if h == null:
		return
	if dur_t > 0:
		dur_t -= dt
		dt *= 0.12
	if hik.acik:
		hik.adim(dt)
	elif not basla and surun:
		cy += dt * 0.05
	if basla:
		kahraman(dt)
	ordu.adim(dt, basla and not hik.don)
	if dunya.yagmur.visible != yag.playing:
		yag.playing = dunya.yagmur.visible
	toz.emitting = atli and h.hz > 5
	toz_t = toz_t + dt if toz.emitting else 0.0
	toz.visible = toz_t > 0.15 or (toz.visible and not toz.emitting)
	toz.position = Vector3(ordu.ax, dunya.yer(ordu.ax, ordu.az) + 0.15, ordu.az)
	if atli:
		var gx: float = h.x
		var gz: float = h.z
		kamera(dt)
		binici()
		ordu.ciz(cam.position, kmt.y if kmt.acik else cy, dt)
		h.x = gx
		h.z = gz
	else:
		kamera(dt)
		ordu.ciz(cam.position, kmt.y if kmt.acik else cy, dt)
	if soguk:
		isit()
	serit_ciz()
	adim_sesi()
	agiz_adim(dt)
	cam.fov = lerpf(cam.fov, 50.0 + (clampf((h.hz - 6.0) * 2.4, 0, 11) if atli and not kmt.acik and kon_k == 0 else 0.0), 1 - exp(-dt * 3))
	dunya.adim(dt, h)
	canlar.queue_redraw()
	fare_adim()
	olc(ham_dt)


func kahraman(dt: float) -> void:
	if h.can <= 0:
		return
	if kilik == 3:  # tahtta oturur
		ordu.oyna(h, "At_Loop")
		return
	son_yara += dt
	if son_yara > 5 and h.can < 50:
		h.can = minf(50, h.can + dt * 4)
	var x := git.x + float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	var y := git.y + float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S))
	var l := minf(1, Vector2(x, y).length())
	if kmt.acik:
		x = 0
		y = 0
		l = 0
		savun()
	if Input.is_physical_key_pressed(KEY_SHIFT):
		l *= 0.5
	if kilik == 1:
		l = minf(l, 0.62)
	if hik.don or hik.kalkt > 0:
		l = 0
	if surun:
		h.hz = lerpf(h.hz, l * 1.25, 1 - exp(-dt * 5))
		if l > 0.1:
			h.a += angle_difference(h.a, yonu(x, y)) * (1 - exp(-dt * 3))
		ordu.oyna(h, "Surun_Loop")
		h.hiz = h.hz * 1.15
		h.x += sin(h.a) * h.hz * dt
		h.z += cos(h.a) * h.hz * dt
		duyuru_t -= dt
		dunya.carp(h)
		return
	if hik.kalkt > 0:
		return
	if bitti:
		l = 0
		geriyor = false
		kalkan = false
	if atli:  # yaya yürürken kamera kendiliğinden dönmez; atta yalnız belirgin çevirmede
		cy -= signf(git.x) * maxf(0, absf(git.x) - 0.35) * dt * 1.2
	duyuru_t -= dt
	if basili > 0:
		basili += dt
		if basili > 0.5 and silah == "kilic" and not atli and vt < 0.15:
			basili = 0
			vt = 0
			vurus(true)
	if geriyor:
		ger = minf(1.0, ger + dt / 0.75)
	var n_ok: int = ordu.topla_ok()
	if n_ok and okum < 20:
		n_ok = mini(n_ok, 20 - okum)
		okum += n_ok
		haber("+%d ok" % n_ok)
	if atli:
		ata(dt, x, y, l)
		return
	vt -= dt
	sira -= dt
	if kac_t > 0:
		kac_t -= dt
		h.hz = 6.2
	else:
		if vt <= 0 and sira > 0:
			vurus()
		var yav := 0.25 if vt > 0 else (0.4 if geriyor or kalkan else 1.0)
		h.hz = lerpf(h.hz, l * 4.8 * yav, 1 - exp(-dt * 9))
		var nis: bool = geriyor or kalkan or (vt > 0 and silah == "yay")
		if nis:  # gövde hedefe bakar, bacaklar gidilen yöne; geri çekilirken adım tersine
			if l > 0.1:
				yur_a = yonu(x, y)
				geri_adim = absf(angle_difference(cy, yur_a)) > (1.4 if geri_adim else 1.75)
			var ayak := yur_a + (PI if geri_adim else 0.0) if h.hz > 0.3 else cy
			h.a += angle_difference(h.a, ayak) * (1 - exp(-dt * 12))
		elif l > 0.1:
			h.a += angle_difference(h.a, yonu(x, y)) * (1 - exp(-dt * 10))
		if not nis:
			geri_adim = false
		var bh := clampf(angle_difference(h.a, cy), -1.75, 1.75) if nis else 0.0
		h.bel = lerpf(h.bel, bh, 1 - exp(-dt * 14))
		if absf(h.bel) < 0.02 and bh == 0:
			h.bel = 0
		if vt <= 0:
			h.hiz = 1.0
			if geriyor:
				if h.hz > 0.3 and ger > 0.5:
					ordu.oyna(h, "Yay_Yuru_Loop")
					h.hiz = clampf(h.hz, 0.5, 2.0) * (-1.0 if geri_adim else 1.0)
				elif h.kl != "Yay_Cek":
					ordu.oyna(h, "Yay_Cek")
					h.s = ger * 0.62
			elif kalkan:
				ordu.oyna(h, "Kalkan_Yuru_Loop" if h.hz > 0.3 else "Kalkan_Loop")
				if h.hz > 0.3:
					h.hiz = clampf(h.hz, 0.5, 2.0) * (-1.0 if geri_adim else 1.0)
			else:
				var egil: bool = hik.acik and l > 0.1 and h.hz <= 3.2 and hik.fark_var()
				if egil:
					ordu.oyna(h, "Crouch_Fwd_Loop")
					h.hiz = clampf(h.hz / 0.95, 0.5, 2.3)
				elif h.hz > 0.3:
					ordu.yurut(h, h.hz)
				else:
					ordu.oyna(h, "Idle_Shield_Loop" if silah == "kilic" else "Idle_Loop")
	# nişanda ve kalkan arkasında yana da yürünür
	var yn: float = yur_a if geriyor or kalkan or (vt > 0 and silah == "yay") else h.a
	h.x += sin(yn) * h.hz * dt
	h.z += cos(yn) * h.hz * dt
	dunya.carp(h)
	if vt > 0 and silah == "kilic" and not vur_ok and h.s >= h.vur_an:
		vur_ok = true
		var n: int = ordu.kahraman_vurdu()
		dusen += n


func ata(dt: float, x: float, y: float, l: float) -> void:
	h.hz = lerpf(h.hz, l * (8.0 if geriyor else 10.5), 1 - exp(-dt * (1.6 if l > 0.1 else 2.6)))
	if l > 0.1:
		var d := angle_difference(h.a, yonu(x, y))
		h.a += clampf(d * (1 - exp(-dt * 4)), -2.6 * dt, 2.6 * dt)
	h.x += sin(h.a) * h.hz * dt
	h.z += cos(h.a) * h.hz * dt
	dunya.carp(h)
	ordu.ax = h.x
	ordu.az = h.z
	ordu.aa = h.a
	if h.hz > 3.4:
		ordu.at_oyna("Run_Loop", clampf(h.hz / 6.1, 0.7, 1.75))
	elif h.hz > 0.4:
		ordu.at_oyna("Walk_Loop", clampf(h.hz / 1.1, 0.7, 2.2))
	else:
		ordu.at_oyna("Idle_Loop")
	nal -= dt * h.hz
	if nal < 0:
		nal = 3.1 if h.hz > 5 else 1.6
		cal("nal", 0, 0, -6)
	if h.hz > 6.5:
		dusen += ordu.ez(dt)
	vt -= dt
	sira -= dt
	if vt <= 0 and sira > 0 and silah == "kilic":
		vurus()
	var hb := clampf(angle_difference(h.a, cy), -2.4, 2.4) if geriyor or (silah == "yay" and vt > 0) else 0.0
	h.bel = lerpf(h.bel, hb, 1 - exp(-dt * 12))
	if absf(h.bel) < 0.02 and hb == 0:
		h.bel = 0
	if vt <= 0:
		h.hiz = 1.0
		if geriyor:
			if h.kl != "At_Yay_Cek":
				ordu.oyna(h, "At_Yay_Cek")
				h.s = ger * 0.62
		else:
			ordu.oyna(h, "At_Loop")
	if vt > 0 and silah == "kilic" and not vur_ok and h.s >= h.vur_an:
		vur_ok = true
		dusen += ordu.kahraman_vurdu()

var nal := 0.0


func binici() -> void:  # eyer nerede ise kahraman orada
	var e: Vector2 = ordu.eyer()
	h.yy = e.x - 0.47
	h.x = ordu.ax + sin(ordu.aa) * (e.y + 0.31)
	h.z = ordu.az + cos(ordu.aa) * (e.y + 0.31)


func savun() -> void:  # komuta ederken kahraman kendini korur
	if vt > 0 or h.can <= 0:
		return
	var m := 3.4 if atli else 2.5
	var g = null
	for u in ordu.l:
		if u.tak and u.olu == 0 and not u.kacti:
			var d := Vector2(u.x - h.x, u.z - h.z).length()
			if d < m:
				m = d
				g = u
	if g == null:
		return
	if silah != "kilic":
		silah = "kilic"
	if not atli:
		h.a = atan2(g.x - h.x, g.z - h.z)
	vurus()
	vt += 0.35


func kamera_koy(p: Vector3, f: Vector3, sag: Vector3) -> void:
	var ust := sag.cross(f).normalized()
	# telefon dik tutulursa kamera yan yatar, oyun yine yatay görünür
	cam.basis = Basis(ust, -sag, -f) if dik else Basis(sag, ust, -f)
	cam.position = p


func kamera(dt: float) -> void:
	if kmt.acik:
		kmt.kamera(dt)
		return
	sarsinti = maxf(0, sarsinti - dt)
	var s := sin(cy)
	var c := cos(cy)
	var f := Vector3(s * cos(cp), -sin(cp), c * cos(cp))
	var sag := Vector3(-c, 0, s)
	yak = lerpf(yak, 1.0 if geriyor else 0.0, 1 - exp(-dt * 8))
	var at := 1.0 if atli else 0.0
	uzak = lerpf(uzak, at, 1 - exp(-dt * 4))
	alcak = lerpf(alcak, 1.0 if surun else 0.0, 1 - exp(-dt * 2.5))
	var ic_ := 1.0 if dunya.harita == "magara" else 0.0
	var bas := Vector3(h.x, dunya.yer(h.x, h.z) + 1.5 - alcak * 0.75 + uzak * 0.95 + yak * 0.12, h.z) + sag * lerpf(0.55, 0.72, yak)
	var p: Vector3 = bas - f * lerpf((cd + uzak * 2.0 - alcak * 0.9) * lerpf(yakin, minf(yakin, 1.0), ic_) - ic_ * 1.5, 2.3 + uzak * 1.4, yak)
	p.y = maxf(p.y, dunya.yer(p.x, p.z) + 0.35)
	if ic_ == 0:
		p = dunya.kamera_engel(bas, p)
	if dunya.harita == "taht":
		p.y = minf(p.y, 5.6)
	if ic_ > 0:
		var g := Vector2(p.x, p.z).limit_length(6.6)
		p = Vector3(g.x, minf(p.y, 3.0), g.y)
	if sarsinti > 0:
		p += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * sarsinti * 0.3
	# konuşurken kamera konuşana döner
	var ks = konusan() if hik.acik and hik.kon.visible else null
	if ks:
		var y0: float = dunya.yer(ks.x, ks.z) + (0.85 if ks.atl else 0.0)
		var bs := Vector3(ks.x, y0 + 1.42 * ks.boy - (0.6 if ks.sabit == "Diz_Loop" else 0.0), ks.z)
		var hy := Vector3(sin(ks.a), 0, cos(ks.a))  # hep yüzünden
		var uz: float = (3.6 if ks.atl or kilik == 3 else 2.1) * (0.8 if ic_ > 0 else 1.0)
		if kon_u != ks or kon_k < 0.02:  # açık bir açı ara
			kon_a = 9.0
			for q in [0.5, -0.5, 0.9, -0.9, 1.4, -1.4, 0.1, 2.0, -2.0]:
				var d0: Vector3 = bs + hy.rotated(Vector3.UP, q) * uz + Vector3(0, 0.12, 0)
				if ic_ > 0 or dunya.gorunur(d0, bs):
					kon_a = q
					break
		var kp := bs + hy.rotated(Vector3.UP, kon_a) * uz + Vector3(0, 0.12, 0)
		kp.y = maxf(kp.y, dunya.yer(kp.x, kp.z) + 0.6)
		if kon_a > 5:
			kon_u = ks
			kon_k = 0.0
		elif kon_k < 0.02 or kon_u != ks or kon_p.distance_to(kp) > 1.5:  # sinemadaki gibi kesme
			kon_u = ks
			kon_p = kp
			kon_b = bs - Vector3(0, 0.22, 0)
			kon_k = 1.0
		kon_p = kon_p.lerp(kp, 1 - exp(-dt * 2))
	else:
		kon_k = 0.0
	if kon_k > 0:
		f = (kon_b - kon_p).normalized()
		sag = f.cross(Vector3.UP).normalized()
		p = kon_p
	kamera_koy(p, f, sag)


const KISILER := {"Ayça Nine": "nine", "Koca Demir": "demir", "Tilbe": "tilbe", "Yaralı okçu": "tilbe", "Yamaç": "yamac", "Elçin": "elcin", "Alagün": "alagun", "Bey": "bey", "Boran Han": "han", "Aybike Hatun": "aybike", "Zindancı": "kanca", "Sungur Bey": "sungur", "Yahşi Bey": "yahsi", "Toğrul": "togrul", "Evren Bey": "evren", "Vezir": "vezir", "Fırıncı kadın": "koyluK", "Kapı nöbetçisi": "dusmanM", "Kanca": "kanca", "Sen": "kahraman"}


const KISI_TUR := ["nine", "demir", "tilbe", "yamac", "elcin", "alagun", "bey", "han", "aybike", "kanca", "sungur", "yahsi", "togrul", "evren", "vezir"]


func konusan():
	var ad: String = hik.kon_ad.text
	if ad == "Sen":
		return h if not atli else null
	var en = null
	var m := 16.0
	for u in ordu.l:
		var q := Vector2(u.x - h.x, u.z - h.z).length()
		if q < m and u.olu == 0 and (u.t == KISILER.get(ad, "-") or u.ad == ad):
			m = q
			en = u
	return en


# ---------- isabet izleri ----------
func iz_kur() -> void:
	for k in ["kan", "kivilcim"]:
		izler[k] = []
		for i in 7:
			var c := CPUParticles3D.new()
			var q := QuadMesh.new()
			q.size = Vector2(0.05, 0.05) if k == "kan" else Vector2(0.03, 0.03)
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			m.albedo_color = Color("#5a0c0c") if k == "kan" else Color("#ffd890")
			q.material = m
			c.mesh = q
			c.one_shot = true
			c.emitting = false
			c.explosiveness = 1.0
			c.amount = 11 if k == "kan" else 9
			c.lifetime = 0.55 if k == "kan" else 0.28
			c.spread = 38 if k == "kan" else 70
			c.initial_velocity_min = 1.2 if k == "kan" else 2.0
			c.initial_velocity_max = 3.2 if k == "kan" else 5.0
			c.gravity = Vector3(0, -9, 0)
			c.scale_amount_min = 0.5
			c.scale_amount_max = 1.4
			c.local_coords = false
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(c)
			izler[k].append(c)
	var d := MeshInstance3D.new()
	d.mesh = serit_m
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	d.material_override = m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)


func iz(k: String, u: RefCounted, y: float) -> void:
	var p := Vector3(u.x, dunya.yer(u.x, u.z) + (u.yy if u != h else 0.0) + y + (0.9 if u.atl else 0.0), u.z)
	if izler.is_empty() or p.distance_to(cam.position) > 24:
		return
	iz_no += 1
	var c: CPUParticles3D = izler[k][iz_no % 7]
	var yon := Vector3(sin(u.yn), 0.35, cos(u.yn))
	c.position = p + yon * 0.22
	c.direction = yon if k == "kivilcim" else -yon + Vector3(0, 0.8, 0)
	c.restart()


func agiz_adim(dt: float) -> void:  # konuşanın ağzı metin boyunca oynar
	var km: ShaderMaterial = ordu.kumas_m
	var u = konusan() if hik.acik and hik.kon.visible else null
	if u == null:
		if agiz_m != "":
			agiz_m = ""
			km.set_shader_parameter("agiz", 0.0)
		return
	if hik.kon_m.text != agiz_m:
		agiz_m = hik.kon_m.text
		agiz_t = minf(6.5, agiz_m.length() * 0.058)
	agiz_t -= dt
	var t: float = Time.get_ticks_msec() * 0.001
	var a := 0.0
	if agiz_t > 0:
		a = clampf(absf(sin(t * 8.3) * sin(t * 5.1 + 0.7)) * 1.5 - 0.12, 0, 1)
	km.set_shader_parameter("konusan", Vector2(u.x, u.z))
	km.set_shader_parameter("agiz", a)


func serit_ciz() -> void:  # vururken kılıcın bıraktığı ışık
	serit_m.clear_surfaces()
	if vt > 0 and silah == "kilic" and not kmt.acik:
		serit.push_front(ordu.kilic_uc())
		if serit.size() > 7:
			serit.pop_back()
	elif serit.size():
		serit.pop_back()
	if serit.size() < 3:
		return
	serit_m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in serit.size():
		var a := 1.0 - float(i) / (serit.size() - 1)
		serit_m.surface_set_color(Color(1, 0.96, 0.88, a * 0.5))
		serit_m.surface_add_vertex(serit[i][1])
		serit_m.surface_set_color(Color(1, 0.96, 0.88, 0.0))
		serit_m.surface_add_vertex(serit[i][0])
	serit_m.surface_end()


func olc(dt: float) -> void:
	goster -= dt
	uzun = maxf(uzun, dt)
	if goster < 0:
		goster = 0.5
		bilgi.text = "%d kare/sn · %d ms" % [Engine.get_frames_per_second(), uzun * 1000] if basla else ""
		uzun = 0.0
	if not basla or bitti or dt > 0.5:
		return
	gecen += dt
	if gecen > 2.0:
		kare.append(dt)
	# cihaz zorlanıyorsa görüntü bir kademe hafifler. Değişimin kendisi takılma yapar:
	# küçük kaçaklarda yeni harita açılana kadar beklenir, seçilen kademe kaydedilir
	yavas = lerpf(yavas, dt, 0.03)
	kare_n += 1
	if dt > 0.023:
		yavas_n += 1
	if kare_n >= 300:
		if yavas_n > 40:
			kal_iste = mini(kalite + 1, 7)
		kare_n = 0
		yavas_n = 0
	if gecen > 5.0 and yavas > 1.0 / 36.0:
		yavas = 0.0
		gecen = -7.0
		kalite_kur(kalite + 1)


var kalite := 0
var kal_iste := 0


func kalite_kur(k: int) -> void:
	kalite = clampi(k, 0, 7)
	kal_iste = kalite
	var v := get_viewport()
	v.msaa_3d = Viewport.MSAA_2X if kalite == 0 else Viewport.MSAA_DISABLED
	v.scaling_3d_scale = olcek * pow(0.87, maxi(0, kalite - 1))
	golge = kalite < 7
	if dunya:
		dunya.gunes.shadow_enabled = golge
		dunya.kalite(kalite)
	hik.cfg.set_value("oyun", "kalite", kalite)


func yukleniyor(v: bool) -> void:  # noktalar sayfada döner; oyun donarken bile durmaz
	if OS.has_feature("web"):
		JavaScriptBridge.eval("yuk(%d)" % int(v))


# ekran kareleri düzgün gelir ama ölçülen süre 1-3 ms oynar; hareket buna uyunca titrer
var ort_dt := 0.0167
var hata_dt := 0.0


func duz_dt(d: float) -> float:
	if d > 0.05 or absf(d - ort_dt) > ort_dt * 0.4:
		if absf(d - ort_dt) > ort_dt * 0.4 and d < 0.05:
			ort_dt = lerpf(ort_dt, d, 0.1)
		hata_dt = 0.0
		return d
	ort_dt = lerpf(ort_dt, d, 0.04)
	hata_dt += d - ort_dt
	if absf(hata_dt) > ort_dt * 0.8:
		hata_dt = 0.0
		return d
	return ort_dt
