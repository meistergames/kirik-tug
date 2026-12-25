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


class Ok:
	var p := Vector3.ZERO
	var v := Vector3.ZERO
	var tak := 0
	var g := 0.0
	var kah := false
	var t := 0.0
	var yerde := false

const TUR := ["kilicli", "mizrakli", "okcu", "dusman", "dusmanM", "dusmanO"]
const SIRA := [0, 1, 2, 0, 1]
const YC := 9.8
const EN := 110
const ORTA_Z := -37.0

var ana: Node
var KL := {}
var h: Er
var l: Array[Er] = []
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
	for t in TUR:
		kume[t] = []
		for L in 3:
			kume[t].append(kur_kume(load("res://model/%s%d.res" % [t, L]), m, EN, L < 2))
	kume_h = kur_kume(load("res://model/kahraman0.res"), m, 1, true)
	kume_y = kur_kume(load("res://model/kahramanY0.res"), m, 1, true)
	var am: ShaderMaterial = m[0].duplicate()
	am.set_shader_parameter("hareket", load("res://model/at_hareket.res"))
	am.set_shader_parameter("doku", 0.0)
	kume_a = kur_kume(load("res://model/at0.res"), [am], 1, true)
	kume_ok = duz_kume(ok_modeli(), 140, StandardMaterial3D.new())
	var im := StandardMaterial3D.new()
	im.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	im.cull_mode = BaseMaterial3D.CULL_DISABLED
	im.disable_fog = true
	isaret = duz_kume(QuadMesh.new(), 330, im)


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
	var b := PackedFloat32Array()
	b.resize(n * 20)
	b.fill(1.0)
	buf[mm] = b
	return mm


func kur(n: int) -> void:
	l.clear()
	oklar.clear()
	ax = 3.2
	az = ORTA_Z - 9.0
	aa = 0.25
	a_kl = "Idle_Loop"
	h = Er.new()
	h.t = "kahraman"
	h.can = 100
	h.z = ORTA_Z - 7.5
	for i in n:
		var u := Er.new()
		u.tak = i % 2
		var k := i / 2
		var en := 10 if n > 60 else 8
		var sr := k / en
		var tr: int = SIRA[sr % 5]
		u.mz = tr == 1
		u.okcu = tr == 2
		u.t = TUR[tr + 3 * u.tak]
		u.x = (k % en - (en - 1) / 2.0) * 1.35 + randf_range(-0.2, 0.2)
		u.z = ORTA_Z + (1 if u.tak else -1) * (10.0 + sr * 1.5 + randf() * 0.3)
		if not u.tak and absf(u.x) < 1.2 and sr == 1:
			u.x += 1.6 * signf(u.x + 0.01)
		u.a = PI if u.tak else 0.0
		u.can = 10.0 if u.tak else 8.0
		if u.okcu:
			u.can -= 2
			u.kl = "Idle_Loop"
		u.enc = u.can
		u.s = randf() * 2
		u.rt = randf() * 0.4
		u.cd = randf() * 1.4
		u.boy = 0.95 + randf() * 0.1
		l.append(u)
	mavi = (n + 1) / 2
	kizil = n / 2


func satir(u: Er) -> float:
	var c: Array = KL[u.kl]
	var s := fmod(u.s, c[2]) if u.don else minf(u.s, c[2] * 0.99)
	return c[0] + minf(c[1] - 1, floorf(s * c[3]))


func oyna(u: Er, k: String) -> void:
	if u.kl == k and u.don:
		return
	u.es = satir(u)
	u.mix = 0
	u.kl = k
	u.s = 0
	u.don = k.ends_with("Loop")


func oldur(u: Er) -> void:
	u.olu = 0.01
	u.hv = false
	u.hiz = 1.1
	oyna(u, "Death01")
	ana.cal("darbe%d" % (randi() % 2), u.x, u.z)
	if u.tak:
		kizil -= 1
	else:
		mavi -= 1
	if kizil <= 0:
		ana.bitir(true)
	elif mavi <= 0:
		ana.bitir(false)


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
			var g := (3.4 if not ana.atli else 4.4) * (2.0 if ana.agir else 1.0)
			u.can -= g
			u.gor = zaman
			vurulan += 1
			tuttu = true
			if u.can <= 0:
				oldur(u)
				n += 1
			else:
				u.hv = false
				u.hiz = 1.0
				oyna(u, "Hit_Chest")
	if tuttu:
		ana.cal("celik%d" % (randi() % 3), 0, 0, 3)
		ana.sarsinti = 0.12
	return n


func hedef(u: Er) -> void:
	var m := 1e9
	u.h = null
	for q in l:
		if q.tak == u.tak or q.olu > 0:
			continue
		var d := (q.x - u.x) * (q.x - u.x) + (q.z - u.z) * (q.z - u.z)
		if d < m:
			m = d
			u.h = q
	if u.tak and h.can > 0:
		var d := (h.x - u.x) * (h.x - u.x) + (h.z - u.z) * (h.z - u.z)
		if d < m and saran < 4:
			saran += 1
			u.h = h

var saran := 0


func adim(dt: float, savas: bool) -> void:
	h.s += dt * h.hiz
	h.mix = minf(1, h.mix + dt * 9)
	zaman += dt
	a_s += dt * a_hiz
	a_mix = minf(1, a_mix + dt * 5)
	ok_adim(dt)
	saran = 0
	for u in l:
		if u.h == h and u.olu == 0:
			saran += 1
	izgara.clear()
	for u in l:
		u.s += dt * u.hiz
		u.mix = minf(1, u.mix + dt * 7)
		if u.olu > 0:
			u.olu += dt
			continue
		var k := Vector2i(floori(u.x), floori(u.z))
		if izgara.has(k):
			izgara[k].append(u)
		else:
			izgara[k] = [u]
		if not savas:
			continue
		u.cd -= dt
		u.rt -= dt
		if u.rt < 0 or (u.h and (u.h.olu > 0 or u.h.can <= 0)):
			u.rt = 0.4 + randf() * 0.3
			hedef(u)
		var g := u.h
		if u.okcu:
			okcu_adim(u, g, dt)
			continue
		if u.hv:
			var d: float = KL[u.kl][2]
			if not u.vr and u.s > d * 0.4:
				u.vr = true
				if g and Vector2(g.x - u.x, g.z - u.z).length() < (3.1 if ana.atli else 2.7):
					vur(u, g)
			if u.s > d * 0.97:
				u.hv = false
				u.hiz = 1.0
				oyna(u, "Idle_Shield_Loop")
			continue
		if u.kl == "Hit_Chest" and u.s < KL["Hit_Chest"][2] * 0.95:
			continue
		if g == null:
			u.hiz = 1.0
			oyna(u, "Idle_Shield_Loop")
			continue
		var dx := g.x - u.x
		var dz := g.z - u.z
		var d := sqrt(dx * dx + dz * dz)
		u.a += angle_difference(u.a, atan2(dx, dz)) * (1 - exp(-dt * 8))
		if d > (2.1 if u.mz else 1.5) + (0.5 if g == h and ana.atli else 0.0):
			var v := 5.2 if d > 9 else 3.6
			u.x += sin(u.a) * v * dt
			u.z += cos(u.a) * v * dt
			oyna(u, "Sprint_Loop" if d > 9 else "Jog_Fwd_Loop")
		elif u.cd < 0:
			u.cd = 1.6 + randf() * 2.2
			u.hv = true
			u.vr = false
			var a: String = "Sword_Attack" if u.mz else ["Sword_Regular_A", "Sword_Regular_B", "Sword_Regular_C"][randi() % 3]
			u.hiz = maxf(1.0, KL[a][2] / 0.8) if a != "Sword_Regular_A" else 0.8
			oyna(u, a)
		else:
			oyna(u, "Idle_Shield_Loop")
	ayir()
	# yerde çok kalan düşer, sahne hafif kalır
	for i in range(l.size() - 1, -1, -1):
		if l[i].olu > 20:
			l.remove_at(i)


func vur(u: Er, g: Er) -> void:
	if g == h:
		ana.yaralan((7.0 if u.mz else 5.0) * (1.7 if u.mz and ana.atli else 1.0), u.x, u.z)
		return
	if g.olu > 0:
		return
	ana.cal("celik%d" % (randi() % 3), u.x, u.z, -3)
	if randf() < 0.4:
		return  # savuşturdu
	g.can -= 1
	g.gor = zaman if u.tak == 0 and g.gor > 0 else g.gor
	if g.can <= 0:
		oldur(g)
	elif not g.hv and randf() < 0.5:
		oyna(g, "Hit_Chest")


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
					if d < 0.72 and d > 1e-5:
						var s := sqrt(d)
						var f := (0.85 - s) / s * 0.4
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
	b[o + 16] = satir(u)
	b[o + 17] = u.es
	b[o + 18] = u.mix
	b[o + 19] = u.bel


func ciz(k: Vector3, cy: float, _dt: float) -> void:
	var say := {}
	var s := sin(cy)
	var c := cos(cy)
	for u in l:
		var x := u.x - k.x
		var z := u.z - k.z
		var d := sqrt(x * x + z * z)
		if d < 2.6 and u.olu == 0:
			continue  # kameranın önünü kapatmasın
		if d > 5 and (x * s + z * c) / d < 0.25:
			continue
		var mm: MultiMesh = kume[u.t][0 if d < 7 else (1 if d < 17 else 2)]
		var i: int = say.get(mm, 0)
		say[mm] = i + 1
		yaz(buf[mm], i, u)
	for t in kume:
		for mm: MultiMesh in kume[t]:
			var n: int = say.get(mm, 0)
			mm.visible_instance_count = n
			if n:
				mm.buffer = buf[mm]
	var kh := kume_y if ana.silah == "yay" else kume_h
	kume_h.visible_instance_count = 0
	kume_y.visible_instance_count = 0
	yaz(buf[kh], 0, h)
	kh.buffer = buf[kh]
	kh.visible_instance_count = 1
	at_ciz()
	ok_ciz()
	isaret_ciz()


# ---------- okçular ve oklar ----------
func okcu_adim(u: Er, g: Er, dt: float) -> void:
	if g == null:
		oyna(u, "Idle_Loop")
		return
	var dx := g.x - u.x
	var dz := g.z - u.z
	var d := sqrt(dx * dx + dz * dz)
	u.a += angle_difference(u.a, atan2(dx, dz)) * (1 - exp(-dt * 7))
	if u.hv:
		if not u.vr and u.s > 0.9:
			u.vr = true
			ok_at(u, g)
			oyna(u, "Yay_At")
		elif u.vr and u.s > 0.48:
			u.hv = false
			oyna(u, "Idle_Loop")
		return
	if u.kl == "Hit_Chest" and u.s < 0.3:
		return
	if d > 25:
		u.x += sin(u.a) * 3.4 * dt
		u.z += cos(u.a) * 3.4 * dt
		oyna(u, "Jog_Fwd_Loop")
	elif u.cd < 0:
		u.cd = 2.9 + randf() * 1.6
		u.hv = true
		u.vr = false
		u.hiz = 1.0
		oyna(u, "Yay_Cek")
	else:
		oyna(u, "Idle_Loop")


func ok_at(u: Er, g: Er) -> void:
	var d := Vector2(g.x - u.x, g.z - u.z).length()
	var e := d * 0.03
	var t := d / 26.0
	var y0: float = ana.dunya.yer(u.x, u.z) + 1.5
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
			if y < 2.1:
				for ix in range(x - 1, x + 2):
					for iz in range(z - 1, z + 2):
						for u: Er in izgara.get(Vector2i(ix, iz), []):
							if bitti or u.tak == o.tak or u.olu > 0:
								continue
							if (u.x - o.p.x) * (u.x - o.p.x) + (u.z - o.p.z) * (u.z - o.p.z) < 0.2:
								bitti = true
								ok_degdi(o, u, y)
			if not bitti and o.tak and h.can > 0 and y > h.yy * 0.5 and y < 1.95 + h.yy and Vector2(h.x - o.p.x, h.z - o.p.z).length() < (0.6 if ana.atli else 0.42):
				bitti = true
				ana.yaralan(5.0, h.x - o.v.x, h.z - o.v.z)
			if bitti:
				break
		if bitti:
			oklar.remove_at(i)
			continue
		o.v.y -= YC * dt
		if o.p.y < ana.dunya.yer(o.p.x, o.p.z) + 0.05:
			o.yerde = true
			o.t = 0


func ok_degdi(o: Ok, u: Er, y: float) -> void:
	var g := o.g
	if o.kah:
		if y > 1.5:
			g *= 1.7
			ana.haber("Tam kafadan!")
		u.gor = zaman
		ana.cal("darbe%d" % (randi() % 2), u.x, u.z, 3)
	elif not u.okcu and not u.mz and randf() < 0.45:
		ana.cal("celik%d" % (randi() % 3), u.x, u.z, -6)
		return  # kalkana geldi
	u.can -= g
	if u.can <= 0:
		if o.kah:
			ana.dusen += 1
		oldur(u)
	elif not u.hv:
		u.hiz = 1.0
		oyna(u, "Hit_Chest")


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
	b[16] = at_satir()
	b[17] = a_es
	b[18] = a_mix
	b[19] = 0
	kume_a.buffer = b
	kume_a.visible_instance_count = 1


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
				u.hiz = 0.6
				oyna(u, "Hit_Chest")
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
			if u.olu > 0:
				continue
			var p := Vector3(u.x, ana.dunya.yer(u.x, u.z) + 2.35 * u.boy, u.z)
			var d := p.distance_to(k)
			if d < 4 or d > 45 or n > 325:
				continue
			if u.tak and zaman - u.gor < 4:
				var w := 0.8
				isaret.set_instance_transform(n, Transform3D(b * Basis.from_scale(Vector3(w + 0.06, 0.13, 1)), p))
				isaret.set_instance_color(n, Color(0.08, 0.04, 0.05))
				var f := clampf(u.can / u.enc, 0.02, 1)
				isaret.set_instance_transform(n + 1, Transform3D(b * Basis.from_scale(Vector3(w * f, 0.07, 1)), p - b.x * w * (1 - f) / 2 + b.z * 0.02))
				isaret.set_instance_color(n + 1, Color("#e0463a"))
				n += 2
			elif u.tak or d < 12:
				var q := (0.1 if u.tak else 0.065) + d * 0.0022
				isaret.set_instance_transform(n, Transform3D(e * Basis.from_scale(Vector3(q, q, 1)), p))
				isaret.set_instance_color(n, Color("#e0463a") if u.tak else Color("#6fa8dc"))
				n += 1
	isaret.visible_instance_count = n
