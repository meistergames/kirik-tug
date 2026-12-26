extends Node3D
# Kalabalık: bütün askerler MultiMesh ile topluca çizilir, hareketler dokudan okunur.

class Er:
	var t := ""
	var tak := 0
	var x := 0.0
	var z := 0.0
	var a := 0.0
	var can := 7.0
	var kl := "Idle_Shield_Loop"
	var don := true
	var s := 0.0
	var hiz := 1.0
	var es := 0.0
	var mix := 1.0
	var h: Er = null
	var rt := 0.0
	var cd := 0.0
	var olu := 0.0
	var hv := false
	var vr := false
	var mz := false
	var boy := 1.0
	var hz := 0.0
	var vur_an := 0.0
	var okcu := false
	var bel := 0.0
	var yy := 0.0
	var gor := -9.0
	var alindi := false
	var ezt := 0.0
	var enc := 8.0
	var b: Bolum = null
	var i := 0
	var atl := false
	var kacti := false
	var ak := "Idle_Loop"
	var as_ := 0.0
	var aes := 0.0
	var amix := 1.0
	var nobet := false
	var far := 0.0
	var gor_m := 13.0
	var tur: Array = []
	var ti := 0
	var boru := false
	var bor := 0.0
	var ad := ""
	var sabit := ""
	var sesiz := false
	var guc := 1.0
	var reis := false
	var ev := Vector2.ZERO
	var kj := -1
	var odul := false
	var avci := false
	var yn := 0.0  # son darbenin geldiği yön
	var itx := 0.0
	var itz := 0.0
	var yat := 0.0  # dönüşte yana yatma
	var ea := 0.0
	var gec := 0.0  # atlı: biçip geçerken kalan süre
	var gy := 0.0
	var sivil := false  # dövüşmez, yalnız peşten gelir
	var sur := false  # sur üstünde, yerinden oynamaz


class Bolum:
	var tak := 0
	var tip := 0  # 0 kılıç, 1 mızrak, 2 okçu, 3 atlı
	var u: Array = []
	var n := 0
	var sag := 0
	var x := 0.0
	var z := 0.0
	var fa := 0.0
	var hx := 0.0
	var hz := 0.0
	var emir := "tut"
	var hed: Bolum = null
	var kos := false
	var yor := 0.0
	var mor := 100.0
	var kac := false
	var bek := 0.0
	var no := 0
	var gider := false
	var temas := 0.0
	var diz := 0.0
	var ad := ""
	var ofs := Vector2(999, 0)
	var binek := false

	func sutun() -> int:
		return maxi(1, ceili(sqrt(sag * 2.2)))

	func ara() -> float:
		return 2.2 if tip == 3 or binek else 1.35

	func genis() -> float:
		return sutun() * ara()


class Ok:
	var p := Vector3.ZERO
	var v := Vector3.ZERO
	var tak := 0
	var g := 0.0
	var kah := false
	var t := 0.0
	var yerde := false

const TUR := ["kilicli", "mizrakli", "okcu", "dusman", "dusmanM", "dusmanO"]
const YC := 9.8
const EN := 110
const ORTA_Z := -37.0

var ana: Node
var KL := {}
var h: Er
var l: Array[Er] = []
var bl: Array[Bolum] = []
var kume_at: Array[MultiMesh] = []
var halka: MultiMesh
var ceset: Array[Er] = []
var hik := false
var at_var := true
var kume_s: MultiMesh
var kumas_m: ShaderMaterial
var kume_p: MultiMesh  # padişah kaftanı
var kume_d: MultiMesh  # düşman kaftanı
var kume_t: MultiMesh
var mavi := 0
var kizil := 0
var kume := {}  # tür -> [uzaklık basamağı] -> MultiMesh
var buf := {}
var izgara := {}
var kume_h: MultiMesh
var kume_y: MultiMesh
var kume_a: MultiMesh
var kume_ok: MultiMesh
var isaret: MultiMesh
var AT := {}
var EYER := []
var oklar: Array[Ok] = []
var zaman := 0.0
var saran := 0
# kahramanın atı
var ax := 0.0
var az := 0.0
var aa := 0.0
var a_kl := "Idle_Loop"
var a_s := 0.0
var a_es := 0.0
var a_mix := 1.0
var a_hiz := 1.0


func _ready() -> void:
	var hj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://model/hareket.json"))
	KL = hj.kisi
	AT = hj.at
	EYER = hj.eyer
	var tx: Texture2D = load("res://model/hareket.res")
	var m: Array[ShaderMaterial] = []
	for s in ["kumas", "celik"]:
		var q := ShaderMaterial.new()
		q.shader = load("res://%s.gdshader" % s)
		q.set_shader_parameter("hareket", tx)
		m.append(q)
	for t in TUR + ["tilbe", "borucu", "nine", "demir", "yamac", "elcin", "kanca", "alagun", "vezir", "sungur", "yahsi", "evren", "evK", "evM", "evO", "muhafiz", "aybike", "bey", "togrul", "han", "koylu", "koyluM", "koyluK"]:
		kume[t] = []
		for L in 3:
			kume[t].append(kur_kume(load("res://model/%s%d.res" % [t, L if ResourceLoader.exists("res://model/%s%d.res" % [t, L]) else 1]), m, EN, L < 2))
	kumas_m = m[0]
	kume_h = kur_kume(load("res://model/kahraman0.res"), m, 1, true)
	kume_s = kur_kume(load("res://model/kahramanS0.res"), m, 1, true)
	kume_d = kur_kume(load("res://model/kilik0.res"), m, 1, true)
	kume_p = kur_kume(load("res://model/padisah0.res"), m, 1, true)
	kume_t = kur_kume(load("res://model/tugS0.res"), m, 1, true)
	kume_y = kur_kume(load("res://model/kahramanY0.res"), m, 1, true)
	var am: ShaderMaterial = m[0].duplicate()
	am.set_shader_parameter("hareket", load("res://model/at_hareket.res"))
	am.set_shader_parameter("doku", 0.0)
	kume_a = kur_kume(load("res://model/at0.res"), [am], 1, true)
	for L in 3:
		kume_at.append(kur_kume(load("res://model/at%d.res" % maxi(L, 1)) if L < 2 else load("res://model/at2.res"), [am], 70, L < 2))
	kume_ok = duz_kume(ok_modeli(), 140, StandardMaterial3D.new())
	var im := StandardMaterial3D.new()
	im.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	im.cull_mode = BaseMaterial3D.CULL_DISABLED
	im.disable_fog = true
	isaret = duz_kume(QuadMesh.new(), 330, im)
	var hm := im.duplicate()
	hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var hi := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			hi.set_pixel(x, y, Color(1, 1, 1, clampf(1 - absf(d - 0.84) * 9, 0, 1) + (0.12 if d < 0.84 else 0.0)))
	hi.generate_mipmaps()
	hm.albedo_texture = ImageTexture.create_from_image(hi)
	halka = duz_kume(QuadMesh.new(), 70, hm)


var dugum := {}  # küme -> sahnedeki düğümü


func isit(p: Vector3) -> void:  # her kümeden bir tane çizdirip malzemeleri önceden hazırlar
	for mm: MultiMesh in dugum:
		if mm.visible_instance_count == 0:
			if buf.has(mm):
				yaz(buf[mm], 0, h)
				buf[mm][3] = p.x
				buf[mm][7] = p.y
				buf[mm][11] = p.z
				mm.buffer = buf[mm]
			else:
				mm.set_instance_transform(0, Transform3D(Basis(), p))
		else:
			mm.set_instance_transform(0, Transform3D(Basis(), p))
		mm.visible_instance_count = 1
		dugum[mm].visible = true


func duz_kume(me: Mesh, n: int, m: StandardMaterial3D) -> MultiMesh:
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = me
	mm.instance_count = n
	mm.visible_instance_count = 0
	var d := MultiMeshInstance3D.new()
	d.multimesh = mm
	d.material_override = m
	d.custom_aabb = AABB(Vector3(-120, -10, -120), Vector3(240, 40, 240))
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)
	dugum[mm] = d
	return mm


func ok_modeli() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ek := func(a: Vector3, b: Vector3, c: Vector3, r: Color):
		var n := (c - a).cross(b - a).normalized()
		for p in [a, b, c, a, c, b]:
			st.set_color(r)
			st.set_normal(n)
			st.add_vertex(p)
	for i in 4:
		var u := Vector3(cos(i * PI / 2), sin(i * PI / 2), 0) * 0.011
		var w := Vector3(cos((i + 1) * PI / 2), sin((i + 1) * PI / 2), 0) * 0.011
		var z := Vector3(0, 0, -0.78)
		ek.call(u, w, u + z, Color("#c09566"))
		ek.call(w, w + z, u + z, Color("#c09566"))
		ek.call(u * 1.9, w * 1.9, Vector3(0, 0, 0.09), Color("#d6dae4"))
		var k := u.normalized() * 0.045
		ek.call(z, z + k, z + Vector3(0, 0, 0.15), Color("#f0e6d6"))
	return st.commit()


func kur_kume(me: ArrayMesh, m: Array, n: int, golge: bool) -> MultiMesh:
	for i in me.get_surface_count():
		me.surface_set_material(i, m[i])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true  # beyaz; yoksa bu çizici özel veriyi renkle karıştırıyor
	mm.use_custom_data = true
	mm.mesh = me
	mm.instance_count = n
	mm.visible_instance_count = 0
	var d := MultiMeshInstance3D.new()
	d.multimesh = mm
	d.custom_aabb = AABB(Vector3(-120, -10, -120), Vector3(240, 40, 240))
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if golge else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)
	dugum[mm] = d
	var b := PackedFloat32Array()
	b.resize(n * 20)
	b.fill(1.0)
	buf[mm] = b
	return mm


func kur(n: int) -> void:
	l.clear()
	bl.clear()
	ceset.clear()
	oklar.clear()
	ax = 3.2
	az = ORTA_Z - 11.0
	aa = 0.25
	a_kl = "Idle_Loop"
	h = Er.new()
	h.t = "kahraman"
	h.can = 100
	h.z = ORTA_Z - 9.5
	mavi = 0
	kizil = 0
	var m: Array = {40: [8, 6, 6, 0], 60: [10, 8, 6, 6], 100: [16, 13, 11, 10]}[n]
	var m1: Array = {40: [10, 8, 7, 0], 60: [12, 10, 8, 7], 100: [19, 16, 13, 12]}[n]
	for tak in 2:
		var y := 1 if tak else -1
		if tak:
			m = m1
		for tip in 4:
			if m[tip] == 0:
				continue
			var g: float = m[0] * 0.55
			var k: Array = [[-g * 0.62, 12.5], [g * 0.62, 12.5], [0.0, 18.0], [g + 8.0, 15.0]][tip]
			bolum(tak, tip, m[tip], k[0] * -y, ORTA_Z + k[1] * y)


func temizle(x: float, z: float) -> void:
	l.clear()
	bl.clear()
	ceset.clear()
	oklar.clear()
	a_kl = "Idle_Loop"
	h = Er.new()
	h.t = "kahraman"
	h.can = 100
	h.x = x
	h.z = z


func kisi(tak: int, t: String, tip: int, x: float, z: float, a: float) -> Er:
	var b := bolum(tak, tip, 1, x, z)
	b.fa = a
	b.bek = 1e9
	var u: Er = b.u[0]
	u.t = t
	u.a = a
	u.x = x
	u.z = z
	return u


func grup(tak: int, x: float, z: float) -> Bolum:  # karışık küçük birlik
	var b := Bolum.new()
	b.tak = tak
	b.x = x
	b.z = z
	b.bek = 1e9
	b.no = bl.size()
	bl.append(b)
	return b


func ekle(b: Bolum, t: String, tip: int, x: float, z: float, o := {}) -> Er:
	var u := Er.new()
	u.tak = b.tak
	u.b = b
	u.t = t
	u.mz = tip == 1
	u.okcu = tip == 2
	u.atl = tip == 3
	u.x = x
	u.z = z
	u.a = b.fa
	u.can = o.get("can", 9.0)
	u.enc = u.can
	u.boy = o.get("boy", 0.96 + randf() * 0.08)
	u.guc = o.get("guc", 1.0)
	u.ad = o.get("ad", "")
	u.kl = "Idle_Loop"
	u.i = b.u.size()
	u.cd = randf()
	b.u.append(u)
	b.n += 1
	b.sag += 1
	l.append(u)
	return u


func bindir(u: Er, v: bool) -> void:
	if u.atl == v or u.sabit != "":
		return
	u.atl = v
	u.hv = false
	u.hz = 0
	oyna(u, "At_Loop" if v else "Idle_Loop")


func uyandir(u: Er) -> void:  # biri uyanınca yanındakiler de kuşkulanır
	u.nobet = false
	u.far = 1
	u.b.emir = "saldir"
	u.b.kos = true
	for q in l:
		if q.nobet and Vector2(q.x - u.x, q.z - u.z).length() < 11:
			q.far = maxf(q.far, 0.7)


func sil(u: Er) -> void:
	l.erase(u)
	u.b.u.erase(u)


func ev_carp(u: Er) -> void:  # askerler evin içinden geçmesin, yanından dolansın
	for e: Vector2 in ana.dunya.evler:
		var x := u.x - e.x
		var z := u.z - e.y
		var q := x * x + z * z
		if q < 21.0 and q > 0.01:
			var d := sqrt(q)
			var i := 4.6 / d
			u.x = e.x + x * i - z / d * 0.03 * signf(x * cos(u.a) - z * sin(u.a) + 0.001)
			u.z = e.y + z * i + x / d * 0.03 * signf(x * cos(u.a) - z * sin(u.a) + 0.001)


func ceset_koy(t: String, x: float, z: float, a: float, atli: bool) -> void:
	var u := Er.new()
	u.t = t
	u.x = x
	u.z = z
	u.a = a
	u.olu = 2
	u.kl = ["Death01", "Death02", "Death03"][randi() % 3]
	u.s = 99
	u.don = false
	if atli:
		u.atl = true
		u.ak = "Death"
		u.as_ = 99
	ceset.append(u)


# ---------- nöbetçiler ----------
func nobetci(u: Er, dt: float) -> void:
	var dx := h.x - u.x
	var dz := h.z - u.z
	var d := sqrt(dx * dx + dz * dz)
	var v: float = h.hz
	var fa := angle_difference(u.a, atan2(dx, dz))
	var kl: bool = ana.kilik == 1 and ana.vt <= 0 and not ana.kalkan  # kılıkta yalnız dibine sokulan tanınır
	var m := u.gor_m * (0.34 if kl else (0.62 if v < 3.3 else 1.0))
	var g := d < m and absf(fa) < 1.0
	var s := d < 1.1 if kl else d < (8.5 if v > 3.3 else (2.4 if v > 1 else 1.0))
	u.far = clampf(u.far + dt * (1.7 - d / m if g else (0.9 if s else -0.35)), 0, 1)
	if s and not g and u.far > 0.25:
		dur(u, u.a + fa * 0.5, dt * 0.3)
	elif u.tur.size():
		var q: Vector2 = u.tur[u.ti]
		if Vector2(u.x, u.z).distance_to(q) < 0.6:
			u.ti = 1 - u.ti
		git_yere(u, q.x, q.y, 1.4, dt * 0.999)
	else:
		dur(u, u.a, dt)
	if u.far >= 1:
		uyandir(u)
		ana.cal("celik0", u.x, u.z, 0)
		if u.boru:
			u.bor = 2.6
			u.hiz = 1.0
			ana.haber("Gördü! Boruyu çalmadan indir!")
		else:
			ana.haber("Seni gördü!")
		u.b.emir = "saldir"
		u.b.kos = true


func boru_cal(u: Er, dt: float) -> void:
	u.bor -= dt
	u.a += angle_difference(u.a, atan2(h.x - u.x, h.z - u.z)) * (1 - exp(-dt * 6))
	if u.kl != "Boru":
		oyna(u, "Boru")
	if u.bor <= 0:
		ana.cal("boru", 0, 0, 4)
		ana.haber("Boru çaldı! Takviye geliyor.")
		for i in 3:
			var k := kisi(1, "dusman", 0, u.x - 6 + i * 6, u.z + 14, PI)
			k.b.emir = "saldir"
			k.b.kos = true


func bolum(tak: int, tip: int, n: int, x: float, z: float) -> Bolum:
	var b := Bolum.new()
	b.tak = tak
	b.tip = tip
	b.n = n
	b.sag = n
	b.x = x
	b.z = z
	b.fa = PI if tak else 0.0
	b.no = bl.size()
	b.bek = [7.0, 6.0, 4.0, 13.0][tip]
	bl.append(b)
	for i in n:
		var u := Er.new()
		u.tak = tak
		u.b = b
		u.i = i
		u.mz = tip == 1
		u.okcu = tip == 2
		u.atl = tip == 3
		u.t = TUR[(0 if tip == 3 else tip) + 3 * tak]
		var s := slot(b, i)
		u.x = s.x + randf_range(-0.15, 0.15)
		u.z = s.y + randf_range(-0.15, 0.15)
		u.a = b.fa
		u.can = [9.0, 9.0, 6.5, 14.0][tip]
		if u.okcu:
			u.kl = "Idle_Loop"
		elif u.atl:
			u.kl = "At_Loop"
		u.enc = u.can
		u.s = randf() * 2
		u.as_ = randf() * 2
		u.rt = randf() * 0.4
		u.cd = randf() * 1.4
		u.boy = 0.95 + randf() * 0.1
		l.append(u)
		b.u.append(u)
	if tak:
		kizil += n
	else:
		mavi += n
	return b


func slot(b: Bolum, i: int) -> Vector2:
	var c := b.sutun()
	var sr := i / c
	var x := (i % c - (mini(c, b.sag - sr * c) - 1) / 2.0) * b.ara()
	var z := -sr * (2.8 if b.tip == 3 or b.binek else 1.45)
	return Vector2(b.x + cos(b.fa) * x + sin(b.fa) * z, b.z - sin(b.fa) * x + cos(b.fa) * z)


func emir(b: Bolum, e: String) -> void:
	b.emir = e
	b.hed = null
	b.kos = false
	if e == "tut":
		var o := orta(b)
		b.x = o.x
		b.z = o.y
	elif e == "yuru":
		var o := orta(b)
		b.x = o.x
		b.z = o.y


func orta(b: Bolum) -> Vector2:
	var o := Vector2.ZERO
	var n := 0
	for u: Er in b.u:
		if u.olu == 0:
			o += Vector2(u.x, u.z)
			n += 1
	return o / n if n else Vector2(b.x, b.z)


func bolum_adim(b: Bolum, dt: float) -> void:
	b.diz -= dt
	b.temas -= dt
	if b.diz < 0:
		b.diz = 0.5
		b.u = b.u.filter(func(u): return u.olu == 0)
		b.sag = b.u.size()
		for i in b.sag:
			b.u[i].i = i
	if b.sag == 0 or b.kac:
		return
	if b.tak:
		b.bek -= dt
		if b.diz == 0.5 and b.emir == "tut":  # yaklaşan olursa beklemez
			var o := orta(b)
			for q in bl:
				if q.tak == 0 and q.sag and o.distance_to(orta(q)) < 15:
					b.bek = -1
		if b.bek < 0 and b.emir == "tut":
			b.emir = "saldir"
	b.gider = false
	var hiz := (6.4 if b.binek else (5.0 if b.tip == 3 else 2.9)) * (1.75 if b.kos and b.yor < 88 else 1.0) * (1 - b.yor * 0.003)
	if b.emir == "saldir":
		if b.hed == null or b.hed.sag == 0 or b.hed.kac:
			b.hed = null
			var m := 1e9
			var o := orta(b)
			for q in bl:
				if q.tak == b.tak or q.sag == 0 or q.kac:
					continue
				var d := o.distance_to(orta(q))
				if b.tip == 3:  # atlı okçuyu arar, mızraktan kaçınır
					d += [0.0, 14.0, -12.0, 0.0][q.tip]
				if d < m:
					m = d
					b.hed = q
		if b.kos or b.tip == 3:
			b.gider = b.temas < 0
	else:
		var gx := b.hx
		var gz := b.hz
		if b.emir == "izle":
			var k := b.no % 4
			var ge: float = [-3.5, -3.5, -7.0, -5.0][k]
			var ya: float = [-3.8, 3.8, 0.0, 9.5][k]
			if b.ofs.x < 900:
				ya = -b.ofs.x * (1.5 if b.binek else 1.0)
				ge = b.ofs.y * (1.5 if b.binek else 1.0)
			b.fa = lerp_angle(b.fa, h.a, 1 - exp(-dt * 1.5))
			gx = h.x + cos(b.fa) * ya + sin(b.fa) * ge
			gz = h.z - sin(b.fa) * ya + cos(b.fa) * ge
		if b.emir != "tut":
			var v := Vector2(gx - b.x, gz - b.z)
			var d := v.length()
			if b.emir == "izle":
				b.kos = d > 7
			if d > 0.3:
				var a := minf(d, hiz * dt)
				b.x += v.x / d * a
				b.z += v.y / d * a
				b.gider = true
			elif b.emir == "yuru":
				b.emir = "tut"
				b.kos = false
	var kosar := b.gider and (b.kos or b.tip == 3 and b.emir == "saldir")
	b.yor = clampf(b.yor + dt * ((4.0 if b.tip == 3 else 6.0) if kosar else (1.1 if b.temas > 0 else (0.6 if b.gider else -4.0))), 0, 100)
	b.mor = minf(100, b.mor + dt * (0.0 if b.temas > 0 else 2.0))
	if b.mor < 20 and b.n > 1 and not hik:
		boz(b)


func boz(b: Bolum) -> void:
	b.kac = true
	for u: Er in b.u:
		if u.olu == 0:
			u.kacti = true
			u.hv = false
			if u.tak:
				kizil -= 1
			else:
				mavi -= 1
	for q in bl:
		if q.tak == b.tak and not q.kac:
			q.mor -= 9
	var ad: String = ["kılıçlıları", "mızraklıları", "okçuları", "atlıları"][b.tip]
	ana.haber("%s %s kaçıyor!" % ["Kızılova" if b.tak else "Aldağ", ad])
	bitti_mi()


func bitti_mi() -> void:
	if hik:
		return
	if kizil <= 0:
		ana.bitir(true)
	elif mavi <= 0:
		ana.bitir(false)


func satir(u: Er) -> float:
	var c: Array = KL[u.kl]
	var s := fposmod(u.s, c[2]) if u.don else minf(u.s, c[2] * 0.99)
	return c[0] + minf(c[1] - 1, floorf(s * c[3]))


func oyna(u: Er, k: String) -> void:
	if u.kl == k and u.don:
		return
	u.es = satir(u)
	u.mix = 0
	var f: float = fposmod(u.s, KL[u.kl][2]) / KL[u.kl][2] if ADIM.has(k) and ADIM.has(u.kl) else 0.0  # adım kaldığı yerden sürer
	u.kl = k
	u.s = f * KL[k][2]
	u.don = k.ends_with("Loop")


const ADIM := {Walk_Loop = 0.99, Tempo_Loop = 3.56, Jog_Fwd_Loop = 5.55}  # ayağın yerde kaymadığı hız (arac/ayak.gd ölçer)


func yurut(u: Er, v: float) -> void:  # hıza uyan adım, hıza uyan tempo
	var k := "Walk_Loop" if v < (1.95 if u.kl == "Walk_Loop" else 1.7) else ("Tempo_Loop" if v < (4.6 if u.kl == "Tempo_Loop" else 4.2) else "Jog_Fwd_Loop")
	oyna(u, k)
	u.hiz = clampf(v / ADIM[k] / u.boy, 0.45, 1.9)


func olum(u: Er) -> String:
	var on := absf(angle_difference(u.a, u.yn)) < 1.6
	return ["Death03", "Death01", "Death02"][randi() % 3] if on else ["Death02", "Death01"][randi() % 2]


func oldur(u: Er) -> void:
	if u.tak == 0 and u.ad != "":  # yoldaş ölmez, yere çöker
		u.can = 1
		u.sabit = "Diz_Loop"
		ana.haber("%s yere çöktü!" % u.ad)
		return
	u.olu = 0.01
	u.hv = false
	u.hiz = randf_range(0.95, 1.3)
	oyna(u, olum(u))
	ana.iz("kan", u, 1.2)
	if u.atl:
		at_kl(u, "Death")
	ana.cal("darbe%d" % (randi() % 2), u.x, u.z)
	ana.cal("dusme", u.x, u.z, -2)
	ana.cal("kisneme" if u.atl and randf() < 0.5 else "inilti", u.x, u.z, -3)
	if u.kacti:
		return
	u.b.mor -= 105.0 / u.b.n
	if u.tak:
		kizil -= 1
	else:
		mavi -= 1
	bitti_mi()


func kahraman_vurdu() -> int:
	var n := 0
	var tuttu := false
	var vurulan := 0
	for u in l:
		if not u.tak or u.olu > 0 or vurulan >= 3:
			continue
		var x := u.x - h.x
		var z := u.z - h.z
		var d := sqrt(x * x + z * z)
		var on := (x * sin(h.a) + z * cos(h.a)) / maxf(d, 0.01)
		if d < (3.3 if ana.atli else (2.8 if ana.agir else 2.5)) and (d < 0.6 or on > (-0.35 if ana.atli else 0.25)):
			var g: float = ana.kG * (3.4 if not ana.atli else 3.2 + h.hz * 0.3) * (2.0 if ana.agir else 1.0)
			if u.nobet:  # habersiz yakalanan tek vuruşta düşer
				g = 99
				u.sesiz = true
			u.can -= g
			u.gor = zaman
			u.yn = atan2(-x, -z)
			ana.iz("kan", u, 1.25)
			ana.iz("kivilcim", u, 1.25)
			vurulan += 1
			tuttu = true
			if u.can <= 0:
				oldur(u)
				n += 1
			else:
				if not u.reis or ana.agir:
					u.hv = false
					u.hiz = 1.0
				if not u.atl and (not u.reis or ana.agir) and u.kl != "Hit_Knockback":
					oyna(u, "Hit_Knockback" if ana.agir and not u.reis and randf() < 0.65 else ["Hit_Chest", "Hit_Head"][randi() % 2])
					var it := 4.5 if ana.agir else 1.8
					u.itx = x / maxf(d, 0.1) * it
					u.itz = z / maxf(d, 0.1) * it
	if tuttu:
		ana.cal("celik%d" % (randi() % 3), 0, 0, 3)
		ana.sarsinti = 0.12
		ana.dur_t = 0.07 if ana.agir or n else 0.035
	return n


func hedef(u: Er) -> void:
	var m := 1e9
	u.h = null
	for q in l:
		if q.tak == u.tak or q.olu > 0 or q.kacti or q.sabit != "" or q.nobet or q.sur and not u.okcu:
			continue
		var d := (q.x - u.x) * (q.x - u.x) + (q.z - u.z) * (q.z - u.z)
		if d > 20 and u.b.emir == "saldir" and u.b.hed and q.b != u.b.hed:
			d += 260  # uzaktayken emredilen birliğe gider
		if d < m:
			m = d
			u.h = q
	if u.tak and h.can > 0:
		var d := (h.x - u.x) * (h.x - u.x) + (h.z - u.z) * (h.z - u.z)
		if d < m and saran < 4:
			saran += 1
			u.h = h


func adim(dt: float, savas: bool) -> void:
	h.s += dt * h.hiz
	h.mix = minf(1, h.mix + dt * 9)
	zaman += dt
	a_s += dt * a_hiz
	a_mix = minf(1, a_mix + dt * 5)
	ok_adim(dt)
	saran = 0
	izgara.clear()
	for u in l:
		if u.olu > 0:
			continue
		if u.h == h:
			saran += 1
		var k := Vector2i(floori(u.x), floori(u.z))
		if izgara.has(k):
			izgara[k].append(u)
		else:
			izgara[k] = [u]
	if savas:
		for b in bl:
			bolum_adim(b, dt)
	for u in l:
		u.s += dt * u.hiz
		u.mix = minf(1, u.mix + dt * 7)
		if u.atl:
			u.as_ += dt * (clampf(u.hz / 6.1, 0.7, 1.75) if u.ak == "Run_Loop" else (clampf(u.hz / 1.1, 0.7, 2.4) if u.ak == "Walk_Loop" else 1.0))
			u.amix = minf(1, u.amix + dt * 5)
		if u.olu > 0:
			u.olu += dt
			continue
		if savas:
			er_adim(u, dt)
			if ana.dunya.evler.size() and u.sabit == "" and u.hz > 0.3:
				ev_carp(u)
			if ana.dunya.kutular.size() and not u.sur and u.sabit == "":
				ana.dunya.kutu_carp(u, 0.8 if u.atl else 0.45)
			if ana.dunya.harita == "kizilova" and not u.sur and u.sabit == "":
				ana.dunya.gecit_carp(u)
		elif u.sabit == "":
			sakin(u, dt)
		elif u.sabit != "":
			var p: String = u.sabit
			if p in ["Walk_Loop", "Zafer_Loop"] or p == "Idle_Talking_Loop" and ana.kon_k > 0 and ana.konusan() != u:
				p = "Idle_Loop"  # söz birindeyken ötekiler durup dinler
			if u.kl != p:
				oyna(u, p)
	if savas:
		ayir()
	# yerde çok kalan düşer, sahne hafif kalır
	for i in range(l.size() - 1, -1, -1):
		if l[i].olu > 20 or (l[i].kacti and (absf(l[i].z - ORTA_Z) > 48 or absf(l[i].x) > 60)):
			l.remove_at(i)


func sakin(u: Er, dt: float) -> void:  # konuşurken herkes olduğu yerde durur
	u.itx = 0
	u.itz = 0
	u.gec = 0
	if u.kl.ends_with("Loop") or u.s >= KL[u.kl][2] * 0.95:  # başlamış vuruş biter, sonra durur
		u.hv = false
		dur(u, u.a, dt)
		u.hz = 0
	if u.atl and u.ak != "Idle_Loop":
		at_kl(u, "Idle_Loop")


func er_adim(u: Er, dt: float) -> void:
	var b := u.b
	if u.sabit != "":
		u.hiz = 1.0
		if u.kl != u.sabit:
			oyna(u, u.sabit)
		return
	if u.nobet:
		u.hiz = 1.0
		nobetci(u, dt)
		return
	if u.bor > 0:
		boru_cal(u, dt)
		return
	if u.kacti:
		u.hiz = 1.0
		git_yere(u, u.x * 1.02, ORTA_Z + (90 if u.tak else -90), 8.0 if u.atl else 4.6, dt)
		return
	u.cd -= dt
	u.rt -= dt
	u.ezt -= dt
	if u.rt < 0 or (u.h and (u.h.olu > 0 or u.h.can <= 0 or u.h.kacti)):
		u.rt = 0.4 + randf() * 0.3
		hedef(u)
	var g: Er = null if u.sivil else u.h
	if u.sur:
		u.hiz = 1.0
		if g and Vector2(g.x - u.x, g.z - u.z).length() < 34:
			okcu_adim(u, g, dt)
		else:
			dur(u, u.b.fa, dt)
		return
	if u.hv:
		if u.okcu:
			okcu_adim(u, g, dt)
			return
		var t: float = KL[u.kl][2]
		b.temas = 1.5
		if u.atl:
			u.hz = lerpf(u.hz, 7.5 if u.gec > 0 else 1.5, 1 - exp(-dt * 3))
			u.x += sin(u.a) * u.hz * dt
			u.z += cos(u.a) * u.hz * dt
		if not u.vr and u.s > t * 0.4:
			u.vr = true
			if g and Vector2(g.x - u.x, g.z - u.z).length() < (3.9 if u.gec > 0 else (3.2 if u.atl or g.atl or (g == h and ana.atli) else 2.7)):
				vur(u, g)
		if u.s > t * 0.97:
			u.hv = false
			u.hiz = 1.0
			oyna(u, "At_Loop" if u.atl else "Idle_Shield_Loop")
		return
	if absf(u.itx) + absf(u.itz) > 0.05:  # darbenin itmesi
		u.x += u.itx * dt
		u.z += u.itz * dt
		u.itx *= exp(-dt * 6)
		u.itz *= exp(-dt * 6)
	if u.kl in ["Hit_Chest", "Hit_Head", "Hit_Knockback", "Savus"] and u.s < KL[u.kl][2] * 0.95:
		return
	u.hiz = 1.0
	var d := 1e9
	if g:
		d = Vector2(g.x - u.x, g.z - u.z).length()
	# emre göre: ne kadar uzaktaki düşmanla ilgilenir
	var ilgi := 1e9
	if b.emir != "saldir":
		if u.okcu:
			ilgi = 0.0 if b.gider else 25.0
		else:
			ilgi = 1.9 if b.gider and b.emir == "yuru" else (7.0 if u.atl else 4.5)
	if g == null and b.emir == "saldir":
		dur(u, u.a, dt)
		return
	if g == null or d > ilgi:
		var s := slot(b, u.i)
		var m := Vector2(s.x - u.x, s.y - u.z).length()
		if m > (0.9 if u.atl else 0.35):
			var v := (10.6 if b.kos else 5.4) if u.atl else (5.0 if b.kos or m > 7 else 3.1)
			git_yere(u, s.x, s.y, v * (1 - b.yor * 0.003) * clampf(m / 1.2, 0.35, 1), dt)
		else:
			dur(u, b.fa, dt)
		return
	if u.okcu:
		okcu_adim(u, g, dt)
		return
	var men := (2.1 if u.mz else 1.5) + (0.7 if u.atl or g.atl or (g == h and ana.atli) else 0.0)
	if u.atl:
		atli_adim(u, g, d, men, dt)
	elif d > men:
		var v := 5.2 if d > 9 and (b.kos or u.tak) and b.yor < 88 else 3.5
		git_yere(u, g.x, g.z, v * (1 - b.yor * 0.003), dt)
	else:
		b.temas = 1.5
		dur(u, atan2(g.x - u.x, g.z - u.z), dt)
		if u.cd < 0:
			saldir(u)


func saldir(u: Er) -> void:
	u.cd = (0.55 if u.reis else 1.0) * (1.6 + randf() * 2.2) * (1 + u.b.yor * 0.005)
	u.hv = true
	u.vr = false
	var a: String = "Sword_Attack" if u.mz else ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C"][randi() % 3]
	if u.atl:
		a = ["At_Vur_A", "At_Vur_B", "At_Vur_C"][randi() % 3]
	u.hiz = clampf(KL[a][2] / 0.8, 0.8, 9.0)
	oyna(u, a)


func git_yere(u: Er, x: float, z: float, v: float, dt: float) -> void:
	if ana.dunya.harita == "ulukaya":  # surun öbür yanına kapıdan geçilir
		var q: Vector2 = ana.dunya.kapi_yol(u.x, u.z, x, z)
		x = q.x
		z = q.y
	u.a += clampf(angle_difference(u.a, atan2(x - u.x, z - u.z)) * (1 - exp(-dt * 8)), -9 * dt if not u.atl else -2.8 * dt, 9 * dt if not u.atl else 2.8 * dt)
	u.hz = lerpf(u.hz, v, 1 - exp(-dt * (1.8 if u.atl else 8.0)))
	u.x += sin(u.a) * u.hz * dt
	u.z += cos(u.a) * u.hz * dt
	if u.atl:
		at_kl(u, "Run_Loop" if u.hz > 3.4 else "Walk_Loop")
		oyna(u, "At_Loop")
	else:
		yurut(u, u.hz)


func dur(u: Er, a: float, dt: float) -> void:
	u.a += angle_difference(u.a, a) * (1 - exp(-dt * (4 if u.atl else 8)))
	u.hz = lerpf(u.hz, 0, 1 - exp(-dt * 6))
	if u.atl:
		at_kl(u, "Idle_Loop" if u.hz < 0.5 else "Walk_Loop")
		oyna(u, "At_Loop")
	else:
		oyna(u, "Idle_Loop" if u.okcu or u.b.emir == "izle" else "Idle_Shield_Loop")


func atli_adim(u: Er, g: Er, d: float, men: float, dt: float) -> void:
	if u.hz > 5.5 and u.ezt < 0:  # atla biçme: hızla giren ilk düşmanı devirir
		for ix in range(-1, 2):
			for iz in range(-1, 2):
				for q: Er in izgara.get(Vector2i(floori(u.x + sin(u.a)) + ix, floori(u.z + cos(u.a)) + iz), []):
					if q.tak == u.tak or q.olu > 0 or u.ezt > 0:
						continue
					if Vector2(q.x - u.x - sin(u.a) * 0.9, q.z - u.z - cos(u.a) * 0.9).length() < 1.2:
						u.ezt = 0.7
						u.b.temas = 1.5
						ana.cal("darbe0", u.x, u.z)
						if q.mz and absf(angle_difference(q.a, u.a + PI)) < 1.0:
							yarala(u, 5.0)  # mızrak duvarı
							u.hz *= 0.3
						else:
							u.hz *= 0.72
						if not q.atl:
							yarala(q, 4.5 if q.okcu else 3.0)
	if u.olu > 0:
		return
	if u.gec > 0:  # durmadan geçer, açılır, döner
		u.gec -= dt
		git_yere(u, u.x + sin(u.gy) * 12, u.z + cos(u.gy) * 12, 9.6 * (1 - u.b.yor * 0.004), dt)
		return
	if u.hz > 5.5 and d < 5.2 and u.cd < 0:
		saldir(u)
		u.gy = atan2(g.x - u.x, g.z - u.z) + randf_range(-0.25, 0.25)
		u.gec = randf_range(1.3, 2.0)
		return
	if d > men:
		git_yere(u, g.x, g.z, (9.5 if d > 6 else 5.0) * (1 - u.b.yor * 0.004), dt)
	else:
		u.b.temas = 1.5
		dur(u, atan2(g.x - u.x, g.z - u.z), dt)
		if u.cd < 0:
			saldir(u)


func yarala(g: Er, m: float) -> void:
	g.can -= m
	if g.can <= 0:
		oldur(g)
	elif not g.hv and not g.atl and not g.reis and g.kl != "Hit_Knockback":
		g.hiz = 1.0
		oyna(g, ["Hit_Chest", "Hit_Head"][randi() % 2])
		if m > 0:
			ana.iz("kan", g, 1.2)
			if randf() < 0.3:
				ana.cal("inilti", g.x, g.z, -6)


func at_kl(u: Er, k: String) -> void:
	if u.ak == k:
		return
	u.aes = at_sat(u.ak, u.as_)
	u.ak = k
	u.as_ = 0
	u.amix = 0


func at_sat(k: String, s: float) -> float:
	var c: Array = AT[k]
	return c[0] + minf(c[1] - 1, floorf((fmod(s, c[2]) if k.ends_with("Loop") else minf(s, c[2] * 0.99)) * c[3]))


func vur(u: Er, g: Er) -> void:
	if g == h:
		ana.yaralan(u.guc * (7.0 if u.mz or u.atl else 5.0) * (1.7 if u.mz and ana.atli else 1.0), u.x, u.z)
		return
	if g.olu > 0:
		return
	ana.cal("celik%d" % (randi() % 3), u.x, u.z, -3)
	g.yn = atan2(u.x - g.x, u.z - g.z)
	if randf() < (0.38 if u.tak == 0 else [0.55, 0.38, 0.3][ana.zor]):
		if not g.hv and not g.atl and not g.okcu and g.kl != "Hit_Knockback":
			oyna(g, "Savus")
		ana.iz("kivilcim", g, 1.25)
		return  # savuşturdu
	var m := 1.0
	if u.mz and g.atl:
		m = 2.8
	elif u.atl:
		m = 1.5
	# yandan ve arkadan vuruş hem acıtır hem moral bozar
	if absf(angle_difference(g.a, atan2(u.x - g.x, u.z - g.z))) > 1.8:
		m *= 1.6
		g.b.mor -= 0.7
	g.gor = zaman if u.tak == 0 and g.gor > 0 else g.gor
	yarala(g, m * u.guc * (1 - u.b.yor * 0.0035))


func ayir() -> void:
	for k: Vector2i in izgara:
		var b: Array = izgara[k]
		for n in 5:
			var o: Vector2i = k + [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)][n]
			if n and not izgara.has(o):
				continue
			var c: Array = izgara[o]
			for i in b.size():
				var p: Er = b[i]
				for j in range(i + 1 if n == 0 else 0, c.size()):
					var q: Er = c[j]
					var x := q.x - p.x
					var z := q.z - p.z
					var d := x * x + z * z
					var m := (0.85 if p.atl else 0.425) + (0.85 if q.atl else 0.425)
					if d < m * m and d > 1e-5:
						var s := sqrt(d)
						var f := (m - s) / s * 0.4
						p.x -= x * f
						p.z -= z * f
						q.x += x * f
						q.z += z * f
		for p: Er in b:
			var x := p.x - h.x
			var z := p.z - h.z
			var d := x * x + z * z
			if d < 0.72 and d > 1e-5 and h.can > 0:
				var s := sqrt(d)
				p.x = h.x + x / s * 0.85
				p.z = h.z + z / s * 0.85


func yaz(b: PackedFloat32Array, i: int, u: Er) -> void:
	var c := cos(u.a) * u.boy
	var s := sin(u.a) * u.boy
	var o := i * 20
	b[o] = c
	b[o + 1] = 0
	b[o + 2] = s
	b[o + 3] = u.x
	b[o + 4] = 0
	b[o + 5] = u.boy
	b[o + 6] = 0
	b[o + 7] = ana.dunya.yer(u.x, u.z) - maxf(0, u.olu - 18.5) * 0.4 + u.yy
	b[o + 8] = -s
	b[o + 9] = 0
	b[o + 10] = c
	b[o + 11] = u.z
	if u.olu == 0:
		var da := angle_difference(u.ea, u.a)
		u.ea = u.a
		u.yat = lerpf(u.yat, clampf(da / maxf(kare_dt, 0.005) * u.hz * 0.012, -0.24, 0.24), 0.12)
		if absf(u.yat) > 0.015 or u.hz > 3.5:
			egik(b, o, u.a, u.boy, u.yat, clampf((u.hz - 3.0) * 0.03, 0, 0.09) if not u.atl else 0.0)
	b[o + 16] = satir(u)
	b[o + 17] = u.es
	b[o + 18] = u.mix
	b[o + 19] = u.bel
	if u.atl:
		var i0 := int(at_sat(u.ak, u.as_)) * 2
		var i1 := int(u.aes) * 2
		var e := Vector2(EYER[i1], EYER[i1 + 1]).lerp(Vector2(EYER[i0], EYER[i0 + 1]), u.amix)
		var y0: float = ana.dunya.yer(u.x, u.z)
		if u.olu > 0:  # eyerden yana düşer
			var t := minf(1, u.olu * 1.8)
			b[o + 3] += cos(u.a) * 1.3 * t
			b[o + 11] -= sin(u.a) * 1.3 * t
			b[o + 7] = y0 + lerpf(1.1, 0, t * t) - maxf(0, u.olu - 18.5) * 0.4
		else:
			b[o + 3] += sin(u.a) * (e.y + 0.31)
			b[o + 11] += cos(u.a) * (e.y + 0.31)
			b[o + 7] = y0 + e.x - 0.47


var kare_dt := 0.016
var hareket_im: Image
var el_kemik := -1
var kilic_a := Vector3.ZERO
var kilic_b := Vector3.ZERO


func kilic_uc() -> Array:  # kılıcın dibi ve ucu, dünyada
	if hareket_im == null:
		hareket_im = load("res://model/hareket.res").get_image()
		var me: Mesh = load("res://model/kahraman0.res")
		var G := {}
		for s in me.get_surface_count():
			var A := me.surface_get_arrays(s)
			var V: PackedVector3Array = A[0]
			for i in V.size():
				var k0 = A[Mesh.ARRAY_CUSTOM0]
				var b: int = k0[i * 4] if k0 is PackedByteArray else int(round(k0[i * 4] * 255))
				if not G.has(b):
					G[b] = []
				G[b].append(V[i])
		el_kemik = 34  # hand_r
		var or_ := Vector3.ZERO
		for v in G[el_kemik]:
			or_ += v / G[el_kemik].size()
		var m := 0.0
		for v in G[el_kemik]:
			if v.distance_to(or_) > m:
				m = v.distance_to(or_)
				kilic_b = v
		kilic_a = or_.lerp(kilic_b, 0.25)
	var r := int(satir(h))
	var p := hareket_im.get_pixel(el_kemik * 3, r)
	var q := hareket_im.get_pixel(el_kemik * 3 + 1, r)
	var s := hareket_im.get_pixel(el_kemik * 3 + 2, r)
	var y := []
	var T := Transform3D(Basis(Vector3.UP, h.a), Vector3(h.x, ana.dunya.yer(h.x, h.z) + h.yy, h.z))
	for v in [kilic_a, kilic_b]:
		y.append(T * Vector3(p.r * v.x + p.g * v.y + p.b * v.z + p.a, q.r * v.x + q.g * v.y + q.b * v.z + q.a, s.r * v.x + s.g * v.y + s.b * v.z + s.a))
	return y


func egik(b: PackedFloat32Array, o: int, a: float, boy: float, yat: float, on: float) -> void:
	var m := Basis(Vector3.UP, a) * Basis(Vector3.BACK, -yat) * Basis(Vector3.RIGHT, on)
	for r in 3:
		b[o + r * 4] = m.x[r] * boy
		b[o + r * 4 + 1] = m.y[r] * boy
		b[o + r * 4 + 2] = m.z[r] * boy


func yaz_at(b: PackedFloat32Array, i: int, u: Er) -> void:
	yaz_yer(b, i * 20, u)
	if absf(u.yat) > 0.015:
		egik(b, i * 20, u.a, 1.0, u.yat, 0)
	b[i * 20 + 16] = at_sat(u.ak, u.as_)
	b[i * 20 + 17] = u.aes
	b[i * 20 + 18] = u.amix
	b[i * 20 + 19] = 0


func yaz_yer(b: PackedFloat32Array, o: int, u: Er) -> void:
	var c := cos(u.a)
	var s := sin(u.a)
	b[o] = c
	b[o + 1] = 0
	b[o + 2] = s
	b[o + 3] = u.x
	b[o + 4] = 0
	b[o + 5] = 1
	b[o + 6] = 0
	b[o + 7] = ana.dunya.yer(u.x, u.z) - maxf(0, u.olu - 18.5) * 0.4
	b[o + 8] = -s
	b[o + 9] = 0
	b[o + 10] = c
	b[o + 11] = u.z


func ciz(k: Vector3, cy: float, _dt: float) -> void:
	kare_dt = _dt
	var say := {}
	var kn: bool = ana.kon_k > 0  # konuşma kamerası: konuşan görünür, araya giren gizlenir
	if kn:
		cy = atan2(ana.kon_b.x - k.x, ana.kon_b.z - k.z)
	var yk := Vector2(ana.kon_b.x - k.x, ana.kon_b.z - k.z).length() - 0.5
	var s := sin(cy)
	var c := cos(cy)
	var kz: bool = ana.hik.acik and ana.hik.kon.visible
	var kim = ana.konusan() if kz else null
	for u: Er in l + ceset:
		var x := u.x - k.x
		var z := u.z - k.z
		var d := sqrt(x * x + z * z)
		if kz and u != kim and u.olu == 0:  # konuşmada kalabalık kadrajdan çıkar
			if d < (yk + 1.0 if kn else 4.0) or u.sabit == "" and d < 11 and not u.t in ana.KISI_TUR:
				continue
		if d < (yk if kn else (3.2 if u.atl else 2.6)) and u.olu == 0 and not ana.kmt.acik:
			continue  # kameranın önünü kapatmasın
		if d > 5 and (x * s + z * c) / d < (0.0 if ana.kmt.acik else 0.25):
			continue
		var L := 0 if d < 6 else (1 if d < 16 else 2)
		if u.atl:
			var ma: MultiMesh = kume_at[L]
			var j: int = say.get(ma, 0)
			if j < 70:
				say[ma] = j + 1
				yaz_at(buf[ma], j, u)
		var mm: MultiMesh = kume[u.t][L]
		var i: int = say.get(mm, 0)
		say[mm] = i + 1
		yaz(buf[mm], i, u)
	for t in kume:
		for mm: MultiMesh in kume[t]:
			var n: int = say.get(mm, 0)
			mm.visible_instance_count = n
			if n:
				mm.buffer = buf[mm]
	for mm in kume_at:
		mm.visible_instance_count = say.get(mm, 0)
		if say.has(mm):
			mm.buffer = buf[mm]
	var kh := kume_y if ana.silah == "yay" else kume_h
	kume_h.visible_instance_count = 0
	kume_y.visible_instance_count = 0
	kume_s.visible_instance_count = 0
	kume_d.visible_instance_count = 0
	kume_p.visible_instance_count = 0
	kume_t.visible_instance_count = 0
	if ana.silah == "yok":
		kh = kume_s
	if ana.kilik:
		kh = kume_d if ana.kilik < 3 else kume_p
	if ana.tug:
		yaz(buf[kume_t], 0, h)
		kume_t.buffer = buf[kume_t]
		kume_t.visible_instance_count = 1
	yaz(buf[kh], 0, h)
	kh.buffer = buf[kh]
	var gor: bool = not kn or kim == h or Vector2(h.x - k.x, h.z - k.z).length() > yk + 0.6
	kh.visible_instance_count = 1 if gor else 0
	if not gor:
		kume_t.visible_instance_count = 0
	at_ciz()
	ok_ciz()
	isaret_ciz()
	if kz:
		isaret.visible_instance_count = 0
	for mm: MultiMesh in dugum:  # boş küme çizim sırasına hiç girmesin
		dugum[mm].visible = mm.visible_instance_count > 0


# ---------- okçular ve oklar ----------
func okcu_adim(u: Er, g: Er, dt: float) -> void:
	if g == null:
		oyna(u, "At_Loop" if u.atl else "Idle_Loop")
		return
	var dx := g.x - u.x
	var dz := g.z - u.z
	var d := sqrt(dx * dx + dz * dz)
	u.a += angle_difference(u.a, atan2(dx, dz)) * (1 - exp(-dt * 7))
	if u.atl:
		u.hz = lerpf(u.hz, 0, 1 - exp(-dt * 4))
		at_kl(u, "Idle_Loop" if u.hz < 0.5 else "Walk_Loop")
	if u.hv:
		if not u.vr and u.s > 0.9:
			u.vr = true
			ok_at(u, g)
			oyna(u, "At_Yay_At" if u.atl else "Yay_At")
		elif u.vr and u.s > 0.48:
			u.hv = false
			oyna(u, "At_Loop" if u.atl else "Idle_Loop")
		return
	if u.kl == "Hit_Chest" and u.s < 0.3:
		return
	if d > 25 and not u.sur:
		git_yere(u, g.x, g.z, 7.0 if u.atl else 3.4, dt)
		return
	elif u.cd < 0:
		u.cd = (2.9 + randf() * 1.6) * (1 + u.b.yor * 0.004)
		u.hv = true
		u.vr = false
		u.hiz = 1.0
		oyna(u, "At_Yay_Cek" if u.atl else "Yay_Cek")
	else:
		oyna(u, "At_Loop" if u.atl else "Idle_Loop")


func ok_at(u: Er, g: Er) -> void:
	var d := Vector2(g.x - u.x, g.z - u.z).length()
	var e := d * 0.03
	var t := d / 26.0
	var y0: float = ana.dunya.yer(u.x, u.z) + 1.5 + (u.yy if u.sur else (1.0 if u.atl else 0.0))
	var hx := g.x + randfn(0, e)
	var hz := g.z + randfn(0, e)
	if g == h:
		hx += sin(h.a) * h.hz * t * 0.6
		hz += cos(h.a) * h.hz * t * 0.6
	var y1: float = ana.dunya.yer(hx, hz) + 1.15 + g.yy * 0.8
	firlat(Vector3(u.x + sin(u.a) * 0.5, y0, u.z + cos(u.a) * 0.5), Vector3((hx - u.x) / maxf(t, 0.05), (y1 - y0) / maxf(t, 0.05) + YC * t / 2, (hz - u.z) / maxf(t, 0.05)), u.tak, 2.6, false)
	ana.cal("yay", u.x, u.z, -5)


func firlat(p: Vector3, v: Vector3, tak: int, g: float, kah: bool) -> void:
	if oklar.size() >= 138:
		oklar.pop_front()
	var o := Ok.new()
	o.p = p
	o.v = v
	o.tak = tak
	o.g = g
	o.kah = kah
	oklar.append(o)


func ok_adim(dt: float) -> void:
	for i in range(oklar.size() - 1, -1, -1):
		var o := oklar[i]
		o.t += dt
		if o.yerde:
			if o.t > 9:
				oklar.remove_at(i)
			continue
		var bitti := false
		# hızlı ok askerin içinden atlamasın diye adım ikiye bölünür
		for k in 2:
			o.p += o.v * dt * 0.5
			var x := floori(o.p.x)
			var z := floori(o.p.z)
			var y: float = o.p.y - ana.dunya.yer(o.p.x, o.p.z)
			if y < 9.0:
				for ix in range(x - 1, x + 2):
					for iz in range(z - 1, z + 2):
						for u: Er in izgara.get(Vector2i(ix, iz), []):
							if bitti or u.tak == o.tak or u.olu > 0:
								continue
							if (u.x - o.p.x) * (u.x - o.p.x) + (u.z - o.p.z) * (u.z - o.p.z) < (0.5 if u.atl else 0.2) and y > u.yy * float(u.sur) - 0.1 and y < (2.9 if u.atl else 2.05) + u.yy * float(u.sur):
								bitti = true
								ok_degdi(o, u, y)
			if not bitti and o.tak and h.can > 0 and y > h.yy * 0.5 and y < 1.95 + h.yy and Vector2(h.x - o.p.x, h.z - o.p.z).length() < (0.6 if ana.atli else 0.42):
				bitti = true
				ana.yaralan(5.0, h.x - o.v.x, h.z - o.v.z)
			if not bitti and ana.dunya.kutular.size() and ana.dunya.duvarda(o.p):
				o.yerde = true
				o.t = 5
				bitti = false
				break
			if bitti:
				break
		if bitti:
			oklar.remove_at(i)
			continue
		if o.yerde:
			continue
		o.v.y -= YC * dt
		if o.p.y < ana.dunya.yer(o.p.x, o.p.z) + 0.05:
			o.yerde = true
			o.t = 0


func ok_degdi(o: Ok, u: Er, y: float) -> void:
	var g := o.g
	if o.kah and u.nobet:
		g = 99
		u.sesiz = true
	if o.kah:
		if y - u.yy * float(u.sur) > 1.5 and not u.atl:
			g *= 1.7
			ana.haber("Tam kafadan!")
		u.gor = zaman
		ana.cal("ok_sap", u.x, u.z, 4)
		u.yn = atan2(h.x - u.x, h.z - u.z)
	elif not u.okcu and not u.mz and randf() < 0.45:
		ana.cal("celik%d" % (randi() % 3), u.x, u.z, -6)
		return  # kalkana geldi
	u.can -= g
	if u.can <= 0:
		if o.kah:
			ana.dusen += 1
		oldur(u)
	elif not u.hv and not u.atl:
		u.hiz = 1.0
		if u.kl != "Hit_Knockback":
			oyna(u, "Hit_Head" if y > 1.5 else "Hit_Chest")
	ana.iz("kan", u, 1.3)


# ---------- at ----------
func at_oyna(k: String, hiz := 1.0) -> void:
	a_hiz = hiz
	if a_kl == k:
		return
	a_es = at_satir()
	a_kl = k
	a_s = 0
	a_mix = 0


func at_satir() -> float:
	var c: Array = AT[a_kl]
	return c[0] + minf(c[1] - 1, floorf(fmod(a_s, c[2]) * c[3]))


func eyer() -> Vector2:  # sırtın o anki yüksekliği ve önü arkası
	var a := int(at_satir()) * 2
	var b := int(a_es) * 2
	return Vector2(EYER[b], EYER[b + 1]).lerp(Vector2(EYER[a], EYER[a + 1]), a_mix)


func at_ciz() -> void:
	var b: PackedFloat32Array = buf[kume_a]
	var c := cos(aa)
	var s := sin(aa)
	var d := [c, 0, s, ax, 0, 1, 0, ana.dunya.yer(ax, az), -s, 0, c, az]
	for i in 12:
		b[i] = d[i]
	if ana.atli and absf(h.yat) > 0.015:
		egik(b, 0, aa, 1.0, h.yat, 0)
	b[16] = at_satir()
	b[17] = a_es
	b[18] = a_mix
	b[19] = 0
	kume_a.buffer = b
	kume_a.visible_instance_count = 1 if at_var else 0


func ez(dt: float) -> int:  # dörtnala giden at önündekini devirir
	var n := 0
	for u in l:
		u.ezt -= dt
		if not u.tak or u.olu > 0 or u.ezt > 0:
			continue
		if Vector2(u.x - h.x - sin(h.a) * 0.8, u.z - h.z - cos(h.a) * 0.8).length() < 1.25:
			u.ezt = 0.9
			u.can -= 3.5
			u.gor = zaman
			u.x += sin(h.a) * 0.6
			u.z += cos(h.a) * 0.6
			ana.sarsinti = 0.1
			ana.cal("darbe0", u.x, u.z, 2)
			if u.can <= 0:
				oldur(u)
				n += 1
			else:
				u.hv = false
				if not u.atl:
					u.hiz = 1.1
					oyna(u, "Hit_Knockback")
					u.itx = sin(h.a) * 6
					u.itz = cos(h.a) * 6
	return n


func topla_ok() -> int:
	var n := 0
	for u in l:
		if u.tak and u.olu > 1.0 and not u.alindi and Vector2(u.x - h.x, u.z - h.z).length() < 1.3:
			u.alindi = true
			n += 4 if u.okcu else 2
	return n


func ok_ciz() -> void:
	var n := oklar.size()
	for i in n:
		var o := oklar[i]
		var y := Vector3.UP if absf(o.v.normalized().y) < 0.98 else Vector3.RIGHT
		kume_ok.set_instance_transform(i, Transform3D(Basis.looking_at(-o.v, y), o.p))
		kume_ok.set_instance_color(i, Color.WHITE)
	kume_ok.visible_instance_count = n


func isaret_ciz() -> void:
	var b: Basis = ana.cam.basis
	if ana.dik:
		b = Basis(-b.y, b.x, b.z)
	var e := b * Basis(Vector3.BACK, PI / 4)
	var n := 0
	var k: Vector3 = ana.cam.position
	if ana.basla and not ana.bitti:
		for u in l:
			if u.olu > 0 or u.kacti:
				continue
			var p := Vector3(u.x, ana.dunya.yer(u.x, u.z) + (3.35 if u.atl else 2.35 * u.boy) + u.yy * float(u.sur), u.z)
			var d := p.distance_to(k)
			if d < 4 or d > (90 if ana.kmt.acik else 45) or n > 325:
				continue
			if u.ad == "köylü":
				continue
			if u.ad == "gönüllü":
				isaret.set_instance_transform(n, Transform3D(e * Basis.from_scale(Vector3.ONE * (0.16 + d * 0.006)), p + Vector3.UP * 0.2))
				isaret.set_instance_color(n, Color("#6fc0ff"))
				n += 1
				continue
			if (u.tak and zaman - u.gor < 4) or (hik and u.ad != "" and u.sabit == "" and u.can < u.enc * 0.98):
				var w := 0.8
				isaret.set_instance_transform(n, Transform3D(b * Basis.from_scale(Vector3(w + 0.06, 0.13, 1)), p))
				isaret.set_instance_color(n, Color(0.08, 0.04, 0.05))
				var f := clampf(u.can / u.enc, 0.02, 1)
				isaret.set_instance_transform(n + 1, Transform3D(b * Basis.from_scale(Vector3(w * f, 0.07, 1)), p - b.x * w * (1 - f) / 2 + b.z * 0.02))
				isaret.set_instance_color(n + 1, Color("#e0463a") if u.tak else Color("#7fb8e8"))
				n += 2
			elif u.tak or (d < 12 and not ana.kmt.acik and u.ad == ""):
				var q := (0.1 if u.tak else 0.065) + d * 0.0022
				isaret.set_instance_transform(n, Transform3D(e * Basis.from_scale(Vector3(q, q, 1)), p))
				isaret.set_instance_color(n, Color("#e0463a") if u.tak else Color("#6fa8dc"))
				n += 1
	isaret.visible_instance_count = n
	n = 0
	if ana.kmt.acik and ana.basla:
		var duz := Basis(Vector3.RIGHT, -PI / 2)
		for q in ana.kmt.secili():
			for u: Er in q.u:
				if u.olu > 0 or n > 66:
					continue
				var r := 2.3 if u.atl else 1.25
				halka.set_instance_transform(n, Transform3D(duz * Basis.from_scale(Vector3(r, r, 1)), Vector3(u.x, ana.dunya.yer(u.x, u.z) + 0.06, u.z)))
				halka.set_instance_color(n, Color(0.95, 0.76, 0.4, 0.8))
				n += 1
		if ana.kmt.imlec > 0:
			var r: float = 1.2 + 1.6 * ana.kmt.imlec
			halka.set_instance_transform(n, Transform3D(duz * Basis.from_scale(Vector3(r, r, 1)), Vector3(ana.kmt.ix, ana.dunya.yer(ana.kmt.ix, ana.kmt.iz) + 0.08, ana.kmt.iz)))
			halka.set_instance_color(n, Color(1, 1, 1, minf(1, ana.kmt.imlec)))
			n += 1
	halka.visible_instance_count = n
