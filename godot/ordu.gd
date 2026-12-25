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

const TUR := ["kilicli", "mizrakli", "dusman", "dusmanM"]
const FPS := 60.0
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


func _ready() -> void:
	KL = JSON.parse_string(FileAccess.get_file_as_string("res://model/hareket.json"))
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


func kur_kume(me: ArrayMesh, m: Array[ShaderMaterial], n: int, golge: bool) -> MultiMesh:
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
		u.mz = sr == 1
		u.t = ("dusmanM" if u.mz else "dusman") if u.tak else ("mizrakli" if u.mz else "kilicli")
		u.x = (k % en - (en - 1) / 2.0) * 1.35 + randf_range(-0.2, 0.2)
		u.z = ORTA_Z + (1 if u.tak else -1) * (10.0 + sr * 1.5 + randf() * 0.3)
		if not u.tak and absf(u.x) < 1.2 and sr == 1:
			u.x += 1.6 * signf(u.x + 0.01)
		u.a = PI if u.tak else 0.0
		u.can = 10.0 if u.tak else 8.0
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
	return c[0] + minf(c[1] - 1, floorf(s * FPS))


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
		if d < 2.5 and (d < 0.6 or (x * sin(h.a) + z * cos(h.a)) / d > 0.25):
			u.can -= 3.4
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
		if u.hv:
			var d: float = KL[u.kl][2]
			if not u.vr and u.s > d * 0.4:
				u.vr = true
				if g and Vector2(g.x - u.x, g.z - u.z).length() < 2.7:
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
		if d > (2.1 if u.mz else 1.5):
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
		if l[i].olu > 14:
			l.remove_at(i)


func vur(u: Er, g: Er) -> void:
	if g == h:
		ana.yaralan(7.0 if u.mz else 5.0)
		return
	if g.olu > 0:
		return
	ana.cal("celik%d" % (randi() % 3), u.x, u.z, -3)
	if randf() < 0.4:
		return  # savuşturdu
	g.can -= 1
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
	b[o + 7] = ana.dunya.yer(u.x, u.z) - maxf(0, u.olu - 12.5) * 0.4
	b[o + 8] = -s
	b[o + 9] = 0
	b[o + 10] = c
	b[o + 11] = u.z
	b[o + 16] = satir(u)
	b[o + 17] = u.es
	b[o + 18] = u.mix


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
	yaz(buf[kume_h], 0, h)
	kume_h.buffer = buf[kume_h]
	kume_h.visible_instance_count = 1
