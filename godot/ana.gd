extends Node3D
# Kırık Tuğ — Godot savaş denemesi. Giriş, kamera, kahraman ve arayüz burada;
# askerler ordu.gd, köy ve ışık dunya.gd içinde.

const ORDU := preload("res://ordu.gd")
const DUNYA := preload("res://dunya.gd")
const YER := Vector2(0, -37)  # savaş alanının ortası

var dunya: Node3D
var ordu: Node3D
var cam := Camera3D.new()
var h: RefCounted  # kahraman
var cy := 0.0
var cp := 0.16
var cd := 4.4
var git := Vector2.ZERO
var parmak := {}
var basla := false
var bitti := false
var vk := 0
var sira := 0.0
var vt := 0.0
var vur_ok := false
var kac_t := 0.0
var son_yara := 9.0
var dusen := 0
var sarsinti := 0.0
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
	dunya = DUNYA.new()
	add_child(dunya)
	ordu = ORDU.new()
	ordu.ana = self
	add_child(ordu)
	cam.fov = 50
	cam.near = 0.1
	cam.far = 420
	add_child(cam)
	for a in ["celik0", "celik1", "celik2", "darbe0", "darbe1", "savur"]:
		ses[a] = load("res://ses/%s.wav" % a)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sesler.append(p)
	arayuz()
	get_viewport().size_changed.connect(boyut)
	boyut()
	ordu.kur(60)
	h = ordu.h
	menu()


func cal(ad: String, x := 0.0, z := 0.0, guc := 0.0) -> void:
	var u := Vector2(x - h.x, z - h.z).length() if x != 0.0 or z != 0.0 else 0.0
	if u > 22.0:
		return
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
	olcek = clampf(1.5 / k, 0.4, 1.0)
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
	bilgi.position = Vector2(16, 40)
	bilgi.add_theme_font_size_override("font_size", 13)
	bilgi.add_theme_constant_override("outline_size", 4)
	bilgi.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	kok.add_child(bilgi)
	canlar = Control.new()
	canlar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canlar.set_anchors_preset(Control.PRESET_FULL_RECT)
	canlar.draw.connect(ciz_canlar)
	kok.add_child(canlar)


func vur_yer() -> Vector2:
	return Vector2(kok.size.x - 84, kok.size.y - 80)


func kac_yer() -> Vector2:
	return Vector2(kok.size.x - 180, kok.size.y - 52)


func ciz_canlar() -> void:
	if h == null or not basla:
		return
	var f := tema.default_font
	canlar.draw_rect(Rect2(16, 16, 190, 12), Color(0, 0, 0, 0.5))
	canlar.draw_rect(Rect2(18, 18, 186 * clampf(h.can / 100.0, 0, 1), 8), Color("#c23a3a"))
	# iki ordunun kalan gücü
	var o := kok.size.x / 2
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
	if bitti:
		return
	for d in [[vur_yer(), 46.0, "Vur", Color(0.68, 0.15, 0.17, 0.85)], [kac_yer(), 34.0, "Sıyrıl", Color(0.2, 0.14, 0.16, 0.7)]]:
		canlar.draw_circle(d[0], d[1], d[3])
		canlar.draw_arc(d[0], d[1], 0, TAU, 40, Color(1, 1, 1, 0.35), 2, true)
		canlar.draw_string(f, d[0] + Vector2(-50, 6), d[2], HORIZONTAL_ALIGNMENT_CENTER, 100, 17 if d[1] > 40 else 14)
	for q in parmak.values():
		if q.r == "j":
			canlar.draw_arc(q.b, 46, 0, TAU, 40, Color(1, 1, 1, 0.4), 2, true)
			canlar.draw_circle(q.b + git * Vector2(44, -44), 20, Color(1, 1, 1, 0.35))
	if h.can < 35 and h.can > 0:
		canlar.draw_rect(Rect2(Vector2.ZERO, kok.size), Color(0.5, 0, 0, 0.16 * (1.0 - h.can / 35.0) + 0.04))


func kart_ac() -> VBoxContainer:
	if kart:
		kart.queue_free()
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
	v.custom_minimum_size.x = 380
	kart.add_child(v)
	return v


func menu() -> void:
	var v := kart_ac()
	v.add_child(yazi("Kavakaltı önünde savaş", 28, true))
	var a := yazi("Solda sürükle: yürü. Sağda sürükle: bak.\nVur ve Sıyrıl düğmeleri sağ altta.", 14)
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


func savas() -> void:
	kart.queue_free()
	kart = null
	ordu.kur(secilen)
	h = ordu.h
	cy = 0
	cp = 0.16
	basla = true
	bitti = false
	dusen = 0
	gecen = 0
	vt = 0
	kac_t = 0
	son_yara = 9
	kare.clear()
	git = Vector2.ZERO
	parmak.clear()


func bitir(kazandi: bool) -> void:
	if bitti:
		return
	bitti = true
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
	v.add_child(dugme("Yeniden savaş", menu, Color("#b3202a")))


# ---------- giriş ----------
func _input(e: InputEvent) -> void:
	if not basla or bitti:
		return
	if e is InputEventScreenTouch:
		var p := ic(e.position)
		if e.pressed:
			if p.distance_to(vur_yer()) < 56:
				vurus()
			elif p.distance_to(kac_yer()) < 44:
				siyril()
			elif p.x < kok.size.x * 0.45 and not parmak.values().any(func(q): return q.r == "j"):
				parmak[e.index] = {r = "j", b = p, s = p}
			else:
				parmak[e.index] = {r = "b", b = p, s = p}
		else:
			if parmak.has(e.index) and parmak[e.index].r == "j":
				git = Vector2.ZERO
			parmak.erase(e.index)
	elif e is InputEventScreenDrag and parmak.has(e.index):
		var p := ic(e.position)
		var q: Dictionary = parmak[e.index]
		if q.r == "j":
			git = ((p - q.b) / 44.0).limit_length(1.0) * Vector2(1, -1)
		else:
			cy -= (p.x - q.s.x) * 0.0052
			cp = clampf(cp + (p.y - q.s.y) * 0.0045, -0.2, 0.8)
		q.s = p
	elif e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e is InputEventMouseMotion:
			cy -= e.relative.x * 0.003 / kok.scale.x
			cp = clampf(cp + e.relative.y * 0.003 / kok.scale.x, -0.2, 0.8)
		elif e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			vurus()
		elif e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			siyril()
	elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		siyril()


func vurus() -> void:
	if h.can <= 0 or kac_t > 0:
		return
	if vt > 0.12:
		sira = 0.35
		return
	var a: Array = [["Sword_Regular_A", 1.2, 0.3], ["Sword_Regular_B", 1.2, 0.35], ["Sword_Regular_C", 2.6, 0.3], ["Sword_Attack", 2.1, 0.36]][vk % 4]
	vk += 1
	h.hiz = a[1]
	ordu.oyna(h, a[0])
	vt = ordu.KL[a[0]][2] / a[1]
	vur_ok = false
	h.vur_an = ordu.KL[a[0]][2] * a[2]
	cal("savur", 0, 0, -4)


func siyril() -> void:
	if h.can <= 0 or kac_t > 0:
		return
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


func yaralan(g: float) -> void:
	if kac_t > 0.12 or h.can <= 0 or bitti:
		return
	h.can -= g
	son_yara = 0
	sarsinti = 0.22
	cal("darbe%d" % (randi() % 2), 0, 0, 3)
	if h.can <= 0:
		h.hiz = 1.0
		ordu.oyna(h, "Death01")
		bitir(false)


# ---------- her kare ----------
func _process(ham_dt: float) -> void:
	var dt := minf(0.05, ham_dt)
	if h == null:
		return
	if basla:
		kahraman(dt)
	ordu.adim(dt, basla)
	kamera(dt)
	ordu.ciz(cam.position, cy, dt)
	dunya.adim(dt, h)
	canlar.queue_redraw()
	olc(ham_dt)


func kahraman(dt: float) -> void:
	if h.can <= 0:
		return
	son_yara += dt
	if son_yara > 5 and h.can < 50:
		h.can = minf(50, h.can + dt * 4)
	var x := git.x + float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	var y := git.y + float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S))
	var l := minf(1, Vector2(x, y).length())
	if bitti:
		l = 0
	cy -= git.x * dt * 0.7
	vt -= dt
	sira -= dt
	if kac_t > 0:
		kac_t -= dt
		h.hz = 6.2
	else:
		if vt <= 0 and sira > 0:
			vurus()
		h.hz = lerpf(h.hz, l * 4.8 * (0.25 if vt > 0 else 1.0), 1 - exp(-dt * 9))
		if l > 0.1:
			h.a += angle_difference(h.a, yonu(x, y)) * (1 - exp(-dt * 10))
		if vt <= 0:
			h.hiz = 1.0
			ordu.oyna(h, "Jog_Fwd_Loop" if h.hz > 3.2 else ("Walk_Loop" if h.hz > 0.3 else "Idle_Shield_Loop"))
	h.x += sin(h.a) * h.hz * dt
	h.z += cos(h.a) * h.hz * dt
	dunya.carp(h)
	if vt > 0 and not vur_ok and h.s >= h.vur_an:
		vur_ok = true
		var n: int = ordu.kahraman_vurdu()
		dusen += n


func kamera(dt: float) -> void:
	sarsinti = maxf(0, sarsinti - dt)
	var s := sin(cy)
	var c := cos(cy)
	var f := Vector3(s * cos(cp), -sin(cp), c * cos(cp))
	var sag := Vector3(-c, 0, s)
	var bas := Vector3(h.x, dunya.yer(h.x, h.z) + 1.5, h.z) + sag * 0.55
	var p: Vector3 = bas - f * cd
	p.y = maxf(p.y, dunya.yer(p.x, p.z) + 0.35)
	if sarsinti > 0:
		p += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * sarsinti * 0.3
	var ust := sag.cross(f).normalized()
	var z := -f
	# telefon dik tutulursa kamera yan yatar, oyun yine yatay görünür
	cam.basis = Basis(ust, -sag, z) if dik else Basis(sag, ust, z)
	cam.position = p


func olc(dt: float) -> void:
	goster -= dt
	if goster < 0:
		goster = 0.5
		bilgi.text = "%d kare/sn" % Engine.get_frames_per_second() if basla else ""
	if not basla or bitti or dt > 0.5:
		return
	gecen += dt
	if gecen > 2.0:
		kare.append(dt)
	# telefon zorlanırsa önce keskinlik, sonra gölge düşer
	yavas = lerpf(yavas, dt, 0.03)
	if gecen > 4.0 and yavas > 1.0 / 38.0:
		yavas = 0.0
		var o := get_viewport().scaling_3d_scale
		if o > olcek * 0.7:
			get_viewport().scaling_3d_scale = o * 0.86
		elif golge:
			golge = false
			dunya.gunes.shadow_enabled = false
