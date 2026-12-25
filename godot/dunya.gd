extends Node3D
# Kavakaltı: zemin, evler, ağaçlar, ışık ve gök.

var gunes := DirectionalLight3D.new()
var ates := OmniLight3D.new()
var env := Environment.new()
var gokm := ShaderMaterial.new()
var gece := false
var harita := "kavakalti"
var izg := PackedFloat32Array()  # büyük haritada yükseklik ızgarası (1 m)
var agac := {}  # 4 m kareler: gövdeye çarpma
var ortam_ad := ""
var taban_isik := 1.0
var yagmur: MultiMeshInstance3D
var flas := 0.0
var sim_t := 1e9
var renk_m: StandardMaterial3D
var alevler: Array = []
const ORT := {
	aksam = {a = "#e9a77c", b = "#5a6a9c", g = "#ffb265", d = Vector3(-0.6, 0.5, 0.5), gr = "#ffd0a4", ge = 1.5, ar = "#c6cce6", ae = 1.25, sr = "#d59a78", s0 = 28, s1 = 150, at = 2.0},
	gece = {a = "#26345a", b = "#080d1e", g = "#6f88c8", d = Vector3(-0.5, 0.62, 0.5), gr = "#a9c0ff", ge = 1.0, ar = "#6f8ad0", ae = 1.0, sr = "#1c2740", s0 = 14, s1 = 95, at = 5.0},
	firtina = {a = "#2c3850", b = "#0d1322", g = "#3c4c74", d = Vector3(-0.45, 0.66, 0.4), gr = "#9db4ea", ge = 0.8, ar = "#7088c0", ae = 0.95, sr = "#222d44", s0 = 9, s1 = 78, at = 7.0},
	gun = {a = "#cfd6d8", b = "#5c80ac", g = "#ffe6b8", d = Vector3(-0.45, 0.72, 0.4), gr = "#ffecce", ge = 1.4, ar = "#a9b8d2", ae = 0.98, sr = "#bcc3c4", s0 = 34, s1 = 165, at = 1.5},
	kuru = {a = "#2a3a60", b = "#0a1024", g = "#7088c0", d = Vector3(-0.5, 0.6, 0.45), gr = "#a4bcf4", ge = 0.95, ar = "#6c84c0", ae = 0.95, sr = "#1e2a44", s0 = 14, s1 = 92, at = 7.0},
	safak = {a = "#e0a08c", b = "#5a6690", g = "#ffa878", d = Vector3(0.7, 0.3, 0.45), gr = "#ffc09a", ge = 1.35, ar = "#aab0d0", ae = 1.1, sr = "#b9949a", s0 = 20, s1 = 115, at = 1.0},
	magara = {a = "#0b0b12", b = "#07070c", g = "#000000", d = Vector3(0, 1, 0), gr = "#000000", ge = 0.0, ar = "#5a6488", ae = 0.5, sr = "#0a0a10", s0 = 8, s1 = 30, at = 7.5},
}
var yon := Vector3.UP
var P := {}  # parça adı -> [[Mesh, Transform3D]]
var koyulan := {}  # parça adı -> [Transform3D]
var evler: Array[Vector2] = []
var zar := RandomNumberGenerator.new()
var t := 0.0
var taban := 1.0


func yol(x: float, z: float) -> float:
	if harita == "magara":
		return 0.6
	if harita == "meydan":
		var q := Vector2(x, z)
		var m := clampf(1.25 - Vector2(x * 0.9, z + 24).length() / 24.0 + 0.5 * sin(x * 0.5 + sin(z * 0.4) * 1.5) * sin(z * 0.45), 0, 0.9)
		for i in YL.size() - 1:
			var y := Geometry2D.get_closest_point_to_segment(q, YL[i], YL[i + 1])
			m = maxf(m, clampf(1.7 - y.distance_to(q) * 0.55, 0, 1))
		return m
	if harita == "aldag":
		var q := Vector2(x, z)
		var m := maxf(clampf(1.7 - Vector2(x, z - 1).length() / 5.2, 0, 1), clampf(1.5 - q.distance_to(Vector2(3, -20)) / 7.0, 0, 0.9))
		for l in YOLLAR:
			m = maxf(m, clampf(1.55 - uzak_yol(q, l) * 0.6, 0, 1))
		for k in 3:
			m = maxf(m, clampf(1.5 - q.distance_to(Vector2(KOR[k][0], KOR[k][1])) / 7.0, 0, 0.95))
		return maxf(m, clampf(1.3 - DERE_D(q) * 0.4, 0, 0.8))
	if harita == "kamp":
		return clampf(maxf(1.5 - Vector2(x * 0.8, z - 6).length() / 9.0, (1.5 - absf(x - sin(z * 0.2) * 1.4) * 0.6) * float(z < 4)) + 0.25 * sin(x * 0.8) * sin(z * 0.7), 0, 0.95)
	var a := absf(x - sin(z * 0.12) * 1.6)
	var b := Vector2(x, z - 1).length()
	return maxf(clampf(1.6 - a * 0.55, 0, 1), clampf(1.7 - b / 5.2, 0, 1))

const YL := [Vector2(-9, 45), Vector2(20, 72), Vector2(66, 50), Vector2(86, -4), Vector2(54, -68), Vector2(-26, -84)]
const YO := [Vector2(-3, 36), Vector2(-44, 52), Vector2(-76, 22), Vector2(-82, -32), Vector2(-30, -83)]


func yer(x: float, z: float) -> float:
	if izg.size():
		var fx := clampf(x + 120, 0, 238.9)
		var fz := clampf(z + 120, 0, 238.9)
		var i := int(fx)
		var j := int(fz)
		fx -= i
		fz -= j
		var o := j * 240 + i
		return lerpf(lerpf(izg[o], izg[o + 1], fx), lerpf(izg[o + 240], izg[o + 241], fx), fz)
	if harita == "magara":
		return 0.0
	if harita == "aldag":
		var dd := DERE_D(Vector2(x, z))
		return aldag_ham(x, z) - (1.15 * exp(-dd * dd / 6.0) if dd < 7 else 0.0)
	var r := sqrt(x * x + z * z)
	if harita == "kamp":
		return clampf((r - 16) / 26, 0, 1) * (0.9 * sin(x * 0.08 + 1) * cos(z * 0.07) + 0.3 * sin(x * 0.2 + z * 0.14)) + maxf(0, r - 58) * 0.3
	if harita == "meydan":
		var y := 0.45 * sin(x * 0.07 + 1) * cos(z * 0.06) + 0.16 * sin(x * 0.31 + z * 0.2) + 2.8 * exp(-((x - 4) * (x - 4) + (z - 43) * (z - 43)) / 190.0)
		return y + maxf(0, r - 100) * 0.55
	return clampf((r - 20) / 30, 0, 1) * (1.4 * sin(x * 0.07 + 1) * cos(z * 0.06) + 0.5 * sin(x * 0.15 + z * 0.1)) + maxf(0, r - 45) * 0.12


func _ready() -> void:
	zar.seed = 11
	var we := WorldEnvironment.new()
	var gok := Sky.new()
	gokm.shader = load("res://gok.gdshader")
	gok.sky_material = gokm
	gok.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = gok
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.88
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0
	env.fog_sky_affect = 0.0
	we.environment = env
	add_child(we)
	gunes.shadow_enabled = true
	gunes.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	gunes.directional_shadow_max_distance = 34
	gunes.shadow_bias = 0.06
	gunes.shadow_normal_bias = 1.2
	add_child(gunes)
	ates.light_color = Color("#ff8a3c")
	ates.omni_range = 15
	add_child(ates)
	if harita == "aldag":
		var q := PackedFloat32Array()
		q.resize(240 * 240)
		for j in 240:
			for i in 240:
				q[j * 240 + i] = yer(i - 120, j - 120)
		izg = q
	zemin()
	oku()
	kur()
	yerlestir()
	if harita == "kavakalti":
		ates_koy(4.2, 3, 1.0)
	elif harita == "aldag":
		ates_koy(4.2, 3, 1.0)
		for q in [[-50, 28], [52, -22], [-66, -78]]:
			ates_koy(q[0], q[1], 1.1, 0.0, true)
	elif harita == "kamp":
		ates_koy(-1, 5, 1.15)
		ates_koy(5.6, 11.2, 0.4, 1.5)
	elif harita == "meydan":
		ates_koy(3, 4, 1.0)
		ates_koy(5.6, 40.6, 0.45, 1.5)
	else:
		ates_koy(-1.7, 2.4, 0.9)
	yagmur_kur()
	isik(false)


func isik(g: bool) -> void:
	ortam("gece" if g else "aksam")


func ortam(k: String) -> void:
	ortam_ad = k
	var o: Dictionary = ORT[k]
	gece = k == "gece"
	yon = o.d.normalized()
	for q in ["a", "b", "g"]:
		gokm.set_shader_parameter(q, Color(o[q]))
	gokm.set_shader_parameter("d", yon)
	gunes.visible = o.ge > 0
	gunes.look_at_from_position(Vector3.ZERO, -yon, Vector3.UP if absf(yon.y) < 0.99 else Vector3.RIGHT)
	gunes.light_color = Color(o.gr)
	gunes.light_energy = o.ge
	env.ambient_light_color = Color(o.ar)
	env.ambient_light_energy = o.ae
	taban_isik = o.ae
	env.fog_light_color = Color(o.sr)
	env.fog_depth_begin = o.s0
	env.fog_depth_end = o.s1
	taban = o.at
	yagmur.visible = k == "firtina"
	sim_t = 7.0 if k == "firtina" else 1e9


func ortam_ara(x: String, y: String, k: float) -> void:  # iki ortam arası yumuşak geçiş
	var p: Dictionary = ORT[x]
	var q: Dictionary = ORT[y]
	var r := func(n: String) -> Color: return Color(p[n]).lerp(Color(q[n]), k)
	ortam_ad = x
	gece = x == "kuru"
	yon = p.d.normalized().slerp(q.d.normalized(), k)
	for n in ["a", "b", "g"]:
		gokm.set_shader_parameter(n, r.call(n))
	gokm.set_shader_parameter("d", yon)
	gunes.visible = true
	gunes.look_at_from_position(Vector3.ZERO, -yon)
	gunes.light_color = r.call("gr")
	gunes.light_energy = lerpf(p.ge, q.ge, k)
	env.ambient_light_color = r.call("ar")
	taban_isik = lerpf(p.ae, q.ae, k)
	env.ambient_light_energy = taban_isik
	env.fog_light_color = r.call("sr")
	if not get_parent().kmt.acik:
		env.fog_depth_begin = lerpf(p.s0, q.s0, k)
		env.fog_depth_end = lerpf(p.s1, q.s1, k)
	taban = lerpf(p.at, q.at, k)


func simsek() -> void:
	flas = 1.0
	get_parent().cal("gok", 0, 0, 2)


func renkli() -> StandardMaterial3D:
	if renk_m == null:
		renk_m = StandardMaterial3D.new()
		renk_m.vertex_color_use_as_albedo = true
		renk_m.vertex_color_is_srgb = true
		renk_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		renk_m.roughness = 0.65
	return renk_m


func ates_koy(x: float, z: float, b: float, yk := 0.0, yerel := false) -> void:
	var y := yer(x, z)
	if b > 0.6 and not yerel:
		ates.position = Vector3(x, y + 1.1, z)
	else:
		var i := OmniLight3D.new()
		i.light_color = Color("#ff8a3c")
		i.omni_range = 13 if yerel else 8
		i.light_energy = 4.0 if yerel else 2.5
		i.position = Vector3(x, y + yk + (1.1 if yerel else 0.3), z)
		add_child(i)
	var od := StandardMaterial3D.new()
	od.albedo_color = Color("#2c1c15")
	od.roughness = 1
	for i in 5 if yk == 0 else 1:
		var c := CylinderMesh.new()
		c.top_radius = 0.06
		c.bottom_radius = 0.075
		c.height = 0.95 if yk == 0 else yk + 0.1
		c.radial_segments = 7
		var d := MeshInstance3D.new()
		d.mesh = c
		d.material_override = od
		d.transform = Transform3D(Basis(Vector3.UP, i * 1.26) * Basis(Vector3.BACK, 1.25), Vector3(x, y + 0.13, z)) if yk == 0 else Transform3D(Basis.IDENTITY, Vector3(x, y + yk / 2, z))
		add_child(d)
	if yk == 0 and P.has("Rock_Medium_1"):
		for i in 9:
			koy_tek("Rock_Medium_1", Transform3D(Basis(Vector3.UP, i * 2.1).scaled(Vector3.ONE * 0.13), Vector3(x + sin(i * 0.7) * 0.62, y - 0.02, z + cos(i * 0.7) * 0.62)))
	var am := ShaderMaterial.new()
	am.shader = load("res://alev.gdshader")
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 1.7) * b
	q.center_offset = Vector3(0, 0.72 * b, 0)
	var a := MeshInstance3D.new()
	a.mesh = q
	a.material_override = am
	a.position = Vector3(x, y + yk + 0.05, z)
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(a)
	alevler.append(a)
	var k := CPUParticles3D.new()
	var km := QuadMesh.new()
	km.size = Vector2(0.03, 0.03)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = Color("#ffb050")
	km.material = m
	k.mesh = km
	k.amount = 14
	k.lifetime = 1.8
	k.direction = Vector3.UP
	k.spread = 22
	k.gravity = Vector3(0.3, 0.6, 0)
	k.initial_velocity_min = 0.6 * b
	k.initial_velocity_max = 1.6 * b
	k.position = a.position + Vector3(0, 0.4 * b, 0)
	add_child(k)


func koy_tek(n: String, x: Transform3D) -> void:
	for q in P[n]:
		var d := MeshInstance3D.new()
		d.mesh = q[0]
		d.transform = x * q[1]
		add_child(d)


func yagmur_kur() -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := ShaderMaterial.new()
	m.shader = load("res://yagmur.gdshader")
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 700
	for i in 700:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	yagmur = MultiMeshInstance3D.new()
	yagmur.multimesh = mm
	yagmur.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
	yagmur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	yagmur.visible = false
	add_child(yagmur)


func yer_oklari(n: int, r: RandomNumberGenerator) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = get_parent().ordu.kume_ok.mesh
	mm.instance_count = n
	for i in n:
		var x := r.randf_range(-18, 18)
		var z := -44 + r.randf() * 44
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(0.7, 1.4)), Vector3(x, yer(x, z) + 0.08, z)))
	var d := MultiMeshInstance3D.new()
	d.multimesh = mm
	d.material_override = renkli()
	add_child(d)


func uzak_bak(v: bool) -> void:  # komutan yukarıdan bakarken sis çekilir
	var o: Dictionary = ORT[ortam_ad]
	env.fog_depth_begin = o.s0 + (45.0 if v else 0.0)
	env.fog_depth_end = o.s1 + (90.0 if v else 0.0)
	gunes.directional_shadow_max_distance = 85.0 if v else 34.0


func zemin() -> void:
	var n := 150
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var md := harita == "meydan"
	var o1 := Color("#434a34" if md else "#50563a").srgb_to_linear()
	var o2 := Color("#5f5b42" if md else "#77704c").srgb_to_linear()
	var to := Color("#4f3d31" if md else ("#5a4a40" if harita == "magara" else "#7a5a42")).srgb_to_linear()
	for j in n + 1:
		for i in n + 1:
			var x := (float(i) / n - 0.5) * 240
			var z := (float(j) / n - 0.5) * 240
			V.append(Vector3(x, yer(x, z), z))
			N.append(Vector3(yer(x - 0.5, z) - yer(x + 0.5, z), 1, yer(x, z - 0.5) - yer(x, z + 0.5)).normalized())
			C.append(o1.lerp(o2, 0.5 + 0.5 * sin(x * 0.21 + sin(z * 0.17) * 2)).lerp(to, yol(x, z) * 0.92).linear_to_srgb())
			U.append(Vector2(i, j) * 70.0 / n)
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var A := []
	A.resize(Mesh.ARRAY_MAX)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_NORMAL] = N
	A[Mesh.ARRAY_COLOR] = C
	A[Mesh.ARRAY_TEX_UV] = U
	A[Mesh.ARRAY_INDEX] = I
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var im := Image.create(256, 256, false, Image.FORMAT_RGB8)
	for y in 256:
		for x in 256:
			var v := 0.8 + zar.randf() * 0.2
			im.set_pixel(x, y, Color(v, v, v))
	for i in 260:
		var p := Vector2i(zar.randi() % 246, zar.randi() % 250)
		var c := Color(0.68, 0.68, 0.68) if zar.randf() < 0.5 else Color(0.95, 0.95, 0.95)
		im.fill_rect(Rect2i(p, Vector2i(2 + zar.randi() % 8, 1 + zar.randi() % 4)), c)
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.roughness = 1
	m.metallic_specular = 0.2
	var d := MeshInstance3D.new()
	d.mesh = me
	d.material_override = m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)


func oku() -> void:
	var g := Node3D.new()
	for f in ["dunya", "ek"]:
		g.add_child(load("res://model/%s.glb" % f).instantiate())
	for k in g.find_children("P_*", "", true, false):
		if not k is Node3D:
			continue
		var y := []
		topla(k, Transform3D.IDENTITY, y, true)
		if y.size():
			P[str(k.name).substr(2)] = y
	g.free()
	var renk := {"Leaves_TwistedTree": "#5f7a3a", "Grass": "#b9b070", "Leaves_Pine": "#8f9c78"}
	for k in P:
		for q in P[k]:
			var me: Mesh = q[0]
			for i in me.get_surface_count():
				var m := me.surface_get_material(i) as BaseMaterial3D
				if m == null:
					continue
				var ad := m.resource_name
				if ad.begins_with("Rocks"):
					m.albedo_color = Color("#9c948c")
					m.roughness = 0.95
				if ad.begins_with("Leaves") or ad.begins_with("Grass") or ad.begins_with("Flowers"):
					m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					m.alpha_scissor_threshold = 0.45
					m.cull_mode = BaseMaterial3D.CULL_DISABLED
					m.roughness = 1
					m.metallic = 0
					if renk.has(ad):
						m.albedo_color = Color(renk[ad])


func topla(n: Node, x: Transform3D, y: Array, ilk := false) -> void:
	var q: Transform3D = x if ilk else x * (n as Node3D).transform
	if n is MeshInstance3D:
		y.append([n.mesh, q])
	for c in n.get_children():
		if c is Node3D:
			topla(c, q, y)


func koy(n: String, x: float, y: float, z: float, r := 0.0, s := 1.0, g := Transform3D.IDENTITY) -> void:
	if not koyulan.has(n):
		koyulan[n] = []
	if n.contains("Tree") or n.begins_with("Pine"):
		var a := Vector2i(floori(x / 4), floori(z / 4))
		if not agac.has(a):
			agac[a] = []
		agac[a].append(Vector2(x, z))
	koyulan[n].append(g * Transform3D(Basis(Vector3.UP, r).scaled(Vector3(s, s, s)), Vector3(x, y, z)))


func ev(x: float, z: float, r: float, kat := 1, tas := true) -> void:
	var g := Transform3D(Basis(Vector3.UP, r), Vector3(x, yer(x, z), z))
	evler.append(Vector2(x, z))
	var d := 4
	for k in kat:
		var y := k * 3.0
		var a := tas and k == 0
		var b := "Wall_UnevenBrick_" if a else "Wall_Plaster_"
		var du := b + "Straight"
		var pe := b + ("Window_Wide_Round" if a else "Window_Wide_Flat")
		var ka := b + "Door_Flat"
		for i in 3:
			var px := (i - 1) * 2.0
			var on := ka if k == 0 and i == 1 else (pe if k or i != 1 else du)
			koy(on, px, y, d, 0, 1, g)
			koy(pe if i == 1 and k else (du if a else "Wall_Plaster_WoodGrid"), px, y, -d, PI, 1, g)
			if on == pe and pe.ends_with("Flat"):
				koy("Window_Wide_Flat1", px, y, d, 0, 1, g)
				koy("WindowShutters_Wide_Flat_Open", px, y, d, 0, 1, g)
			if on == ka:
				koy("Door_1_Flat", px - 0.52, y, d, 0, 1, g)
		for i in d:
			var pz := (i - (d - 1) / 2.0) * 2
			var n := (du if a else "Wall_Plaster_WoodGrid") if i % 2 else pe
			for q in [1, -1]:
				koy(n, q * 3, y, pz, q * PI / 2, 1, g)
				if n == pe and pe.ends_with("Flat"):
					koy("Window_Wide_Flat1", q * 3, y, pz, q * PI / 2, 1, g)
		for u in [-3, 3]:
			for w in [-d, d]:
				koy("Corner_Exterior_Wood", u, y, w, 0, 1.02, g)
	var c := kat * 3.0
	koy("Roof_RoundTiles_6x8", 0, c, 0, 0, 1, g)
	koy("Roof_Front_Brick6", 0, c, d, 0, 1, g)
	koy("Roof_Front_Brick6", 0, c, -d, PI, 1, g)
	koy("Prop_Chimney", 1.6, c + 1.2, -1.4, 0, 1, g)


func uz(n: String, kac: int, a: float, b: float, s0: float, s1: float) -> void:
	var k := 0
	for i in kac * 20:
		var y := zar.randf() * TAU
		var r := a + zar.randf() * (b - a)
		var x := sin(y) * r
		var z := cos(y) * r
		if yol(x, z) > 0.25 or evler.any(func(e): return e.distance_to(Vector2(x, z)) < 6) or (b > 45 and not n.begins_with("Grass") and (Vector2(x, z + 37).length() < 22 or absf(x) < 17 and z > 20)):
			continue
		koy(n, x, yer(x, z) - 0.05, z, zar.randf() * 6, s0 + zar.randf() * (s1 - s0))
		k += 1
		if k >= kac:
			return


func kur() -> void:
	if harita == "meydan":
		meydan()
		return
	if harita == "magara":
		magara()
		return
	if harita == "kamp":
		kamp()
		return
	if harita == "aldag":
		aldag()
		return
	ev(-11, 4, PI / 2)
	ev(-10, 16, PI * 0.62, 2)
	ev(11, 2, -PI / 2, 2)
	ev(12, 15, -PI * 0.6, 1, false)
	ev(18, 27, -PI * 0.8)
	ev(-12, -9, PI * 0.42, 1, false)
	ev(13, -11, -PI * 0.45)
	koy("Prop_Wagon", 5.6, 0, -3.4, 0.7)
	for i in 5:
		koy("Prop_WoodenFence_Single", -7.2 + i * 0.12, 0, -3 - i * 2, PI / 2 + 0.05)
		koy("Prop_WoodenFence_Single", 8 + i * 0.1, yer(8, -16 - i * 2), -17 - i * 2, PI / 2)
	uz("Pine_1", 30, 33, 85, 0.9, 1.7)
	uz("Pine_3", 26, 30, 85, 0.9, 1.7)
	uz("CommonTree_1", 7, 21, 40, 0.8, 1.15)
	uz("Grass_Common_Short", 620, 14, 62, 0.28, 0.5)
	uz("Grass_Common_Tall", 240, 14, 62, 0.28, 0.48)
	uz("Rock_Medium_1", 12, 28, 60, 0.3, 1)
	uz("Rock_Medium_2", 10, 26, 60, 0.3, 1)
	uz("Fern_1", 20, 18, 45, 0.3, 0.6)


func uzak_yol(q: Vector2, l: Array) -> float:
	var m := 1e9
	for i in l.size() - 1:
		m = minf(m, Geometry2D.get_closest_point_to_segment(q, l[i], l[i + 1]).distance_to(q))
	return m


func serp(n: Array, kac: int, uygun: Callable, s0: float, s1: float, batir := 0.05) -> void:
	var k := 0
	for i in kac * 14:
		var q := Vector2(zar.randf_range(-112, 112), zar.randf_range(-112, 112))
		if q.length() > 113 or not uygun.call(q):
			continue
		koy(n[k % n.size()], q.x, yer(q.x, q.y) - batir, q.y, zar.randf() * 6, zar.randf_range(s0, s1))
		k += 1
		if k >= kac:
			return


func meydan() -> void:
	var mg := Vector2(-30, -92)
	var bos := func(q: Vector2) -> bool: return Vector2(q.x, q.y + 20).length() > 27 and uzak_yol(q, YL) > 4.5 and uzak_yol(q, YO) > 2.8 and q.distance_to(Vector2(4, 41)) > 13 and q.distance_to(mg) > 15 and q.distance_to(Vector2(-3, 8)) > 14 and not (q.x > -34 and q.x < -10 and q.y < -52)
	# batı ve kuzeybatı sık orman, gerisi seyrek
	serp(["Pine_1", "Pine_3"], 150, func(q): return bos.call(q) and q.x < -24 + 8 * sin(q.y * 0.1) and [[-62, 40], [-54, 30], [-86, -4], [-74, 4], [-66, -58], [-58, -50]].all(func(a): return q.distance_to(Vector2(a[0], a[1])) > 3), 0.9, 1.7)
	serp(["Pine_1", "Pine_3", "DeadTree_1"], 60, func(q): return bos.call(q) and q.x > -20 and q.length() > 50, 0.9, 1.6)
	serp(["Pine_3", "Pine_1"], 60, func(q): return q.length() > 98 and q.distance_to(mg) > 16, 1.2, 1.9)
	for a in [[-13, -34, 0.9, 1.0], [14, -20, 1.05, 2.4], [-15, -6, 0.8, 4.0], [17, 6, 1.0, 0.4], [-14, 24, 0.95, 3.0], [18, 30, 0.9, 5.0]]:
		koy(["DeadTree_1", "DeadTree_3", "DeadTree_5"][int(a[3]) % 3], a[0], yer(a[0], a[1]) - 0.1, a[1], a[3], a[2])
	serp(["Grass_Common_Short", "Grass_Common_Tall", "Grass_Common_Short"], 900, func(q): return yol(q.x, q.y) < 0.35 and q.length() < 100, 0.28, 0.55)
	serp(["Fern_1", "Bush_Common"], 90, func(q): return bos.call(q) and q.x < -20, 0.35, 0.8)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 46, func(q): return bos.call(q), 0.3, 1.3)
	koy("Prop_Wagon", -7, yer(-7, 13) + 0.7, 13, 0.5, 1.0, Transform3D(Basis(Vector3(0, 0, 1), 0.0), Vector3.ZERO))
	for q in [[-5.4, 14.6, 0.4], [-5.0, 15.7, 1.2], [-8.6, 15.4, 2.0]]:
		koy("Prop_Crate", q[0], yer(q[0], q[1]), q[1], q[2], 0.7)
	# mağara ağzı: kaya yığını
	for q in [[-7.6, 0.2, -3.4, 4.4, 0.3], [7.8, 0.2, -3.6, 4.6, 1.9], [0.2, 5.4, -5.0, 5.2, 3.0], [-3.8, 0, -7.5, 6.0, 4.1], [4.4, 0.5, -8.0, 6.2, 5.0], [0, 4.0, -9.5, 6.4, 0.9], [-9.8, 0, -6.5, 5.0, 2.2], [10, 0, -6.0, 5.2, 0.6], [-4.3, -0.2, 0.6, 1.6, 1.0], [4.5, -0.2, 0.9, 1.4, 2.0]]:
		koy(["Rock_Medium_1", "Rock_Medium_2"][int(q[4]) % 2], mg.x + q[0], yer(mg.x, mg.y) + q[1] - 0.4, mg.y + q[2], q[4], q[3])
	var d := MeshInstance3D.new()
	var c := SphereMesh.new()
	c.radius = 3.6
	c.height = 7.4
	d.mesh = c
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#07060a")
	d.material_override = m
	d.position = Vector3(mg.x, yer(mg.x, mg.y) + 0.6, mg.y - 4.6)
	add_child(d)
	var i := OmniLight3D.new()
	i.light_color = Color("#ff8a3c")
	i.light_energy = 1.6
	i.omni_range = 7
	i.position = Vector3(mg.x, yer(mg.x, mg.y) + 1.4, mg.y + 0.4)
	add_child(i)


func bos_yer(q: Vector2) -> bool:
	if DERE_D(q) < 5 or evler.any(func(e): return e.distance_to(q) < 7):
		return false
	var c := Vector2i(floori(q.x / 4), floori(q.y / 4))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for a: Vector2 in agac.get(c + Vector2i(i, j), []):
				if a.distance_to(q) < 2:
					return false
	return true


const DERE := [Vector2(-118, 66), Vector2(-86, 52), Vector2(-62, 44), Vector2(-39, 38), Vector2(-33, 14), Vector2(-42, -12), Vector2(-36, -40), Vector2(-44, -64), Vector2(-40, -92), Vector2(-50, -120)]
const YOLLAR := [[Vector2(0, -26), Vector2(0, -8), Vector2(0, 14), Vector2(3, 34), Vector2(-2, 62), Vector2(-4, 104)], [Vector2(-3, 8), Vector2(-20, 19), Vector2(-36, 26), Vector2(-50, 28)], [Vector2(2, -14), Vector2(24, -16), Vector2(52, -22)], [Vector2(0, -26), Vector2(-16, -44), Vector2(-40, -60), Vector2(-66, -78)], [Vector2(4, 6), Vector2(30, 24), Vector2(56, 36)]]
const KOR := [[-50, 28, 13.0], [52, -22, 14.0], [-66, -78, 15.0], [78, 44, 8.0], [-88, -14, 8.0], [18, 90, 8.0]]


func DERE_D(q: Vector2) -> float:
	return uzak_yol(q, DERE)


func aldag_ham(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
	var y := clampf((r - 22) / 26, 0, 1) * (1.7 * sin(x * 0.045 + 1) * cos(z * 0.04) + 0.7 * sin(x * 0.11 + z * 0.07) + 0.2 * sin(x * 0.3) * cos(z * 0.27))
	y += 4.5 * exp(-((x - 14) * (x - 14) + (z - 74) * (z - 74)) / 260.0) + 3.2 * exp(-((x - 70) * (x - 70) + (z - 14) * (z - 14)) / 500.0)
	return y + maxf(0, r - 104) * 0.7


func aldag() -> void:
	ev(-11, 4, PI / 2)
	ev(-10, 16, PI * 0.62, 2)
	ev(11, 2, -PI / 2, 2)
	ev(12, 15, -PI * 0.6, 1, false)
	ev(18, 27, -PI * 0.8)
	ev(-12, -9, PI * 0.42, 1, false)
	ev(13, -11, -PI * 0.45)
	koy("Prop_Wagon", 5.6, 0, -4.6, 0.7)
	for i in 5:
		koy("Prop_WoodenFence_Single", -7.2 + i * 0.12, 0, -3 - i * 2, PI / 2 + 0.05)
	for i in 6:
		koy("Prop_WoodenFence_Single", 1.9 + i * 2.0, yer(1.9 + i * 2, -28.5), -28.5, 0)
	var acik := func(q: Vector2, y: float) -> bool: return q.length() > 27 and DERE_D(q) > 4 and YOLLAR.all(func(l): return uzak_yol(q, l) > y) and KOR.all(func(k): return q.distance_to(Vector2(k[0], k[1])) > k[2])
	var gur := FastNoiseLite.new()
	gur.seed = 9
	gur.frequency = 0.022
	serp(["Pine_1", "Pine_3", "Pine_1", "CommonTree_1"], 250, func(q): return acik.call(q, 4.0) and gur.get_noise_2d(q.x, q.y) > 0.05 and q.length() < 106, 0.85, 1.7)
	serp(["CommonTree_1", "CommonTree_3", "Pine_3"], 46, func(q): return acik.call(q, 5.0) and gur.get_noise_2d(q.x, q.y) < 0.0 and q.length() < 100, 0.7, 1.15)
	serp(["Pine_3", "Pine_1"], 70, func(q): return q.length() > 104 and absf(q.x + 4) > 6, 1.2, 1.9)
	serp(["Bush_Common", "Fern_1", "Bush_Common"], 130, func(q): return acik.call(q, 2.5), 0.4, 0.95)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 70, func(q): return acik.call(q, 3.0), 0.3, 1.5)
	serp(["Grass_Common_Short", "Grass_Common_Tall", "Grass_Common_Short"], 1500, func(q): return yol(q.x, q.y) < 0.3 and DERE_D(q) > 1.5 and q.length() > 16 and q.length() < 104, 0.28, 0.55)
	# derenin kıyı taşları
	for i in 70:
		var t := zar.randf() * (DERE.size() - 1.001)
		var p: Vector2 = DERE[int(t)].lerp(DERE[int(t) + 1], fmod(t, 1.0))
		var a := zar.randf() * TAU
		p += Vector2(sin(a), cos(a)) * zar.randf_range(1.6, 3.2)
		koy(["Rock_Medium_1", "Rock_Medium_2"][i % 2], p.x, yer(p.x, p.y) - 0.1, p.y, a, zar.randf_range(0.12, 0.4))
	# kamplar: çadır, sandık, bayrak
	for q in [[-50, 28, 3], [52, -22, 3], [-66, -78, 5]]:
		for i in q[2]:
			var a: float = 0.5 + float(i) / q[2] * TAU
			duz("e_cadir", Vector2(q[0] + sin(a) * 8.4, q[1] + cos(a) * 8.4), a + PI)
		duz("e_sancak", Vector2(q[0] - 2.6, q[1] + 2.8), 0.6)
		for i in 3:
			koy("Prop_Crate", q[0] + 3.4 + i * 0.9, yer(q[0] + 3.4, q[1] - 3.2), q[1] - 3.2 + i % 2 * 0.5, i, 0.7)
	# hazineler: dikili taş çemberi
	for q in [[78, 44], [-88, -14], [18, 90]]:
		for i in 7:
			var a := i / 7.0 * TAU + 0.2
			duz("e_tas", Vector2(q[0] + sin(a) * 3.6, q[1] + cos(a) * 3.6), a, 0.75 + (i * 5 % 4) * 0.13)
	su()


func duz(ad: String, p: Vector2, a: float, s := 1.0) -> void:
	var d := MeshInstance3D.new()
	d.mesh = load("res://model/%s0.res" % ad)
	d.material_override = renkli()
	d.transform = Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * s), Vector3(p.x, yer(p.x, p.y), p.y))
	d.visibility_range_end = 130
	add_child(d)


func su() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	var on := Vector2.ZERO
	for i in DERE.size() - 1:
		var k := int(DERE[i].distance_to(DERE[i + 1]) / 2)
		for j in k:
			var p: Vector2 = DERE[i].lerp(DERE[i + 1], float(j) / k)
			var y: Vector2 = (DERE[i + 1] - DERE[i]).normalized()
			if i and j < 3:
				y = y.lerp((DERE[i] - DERE[i - 1]).normalized(), 0.5 - j * 0.16).normalized()
			var s := y.orthogonal() * 3.4
			var h := aldag_ham(p.x, p.y) - 0.42
			for e in [1, -1]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(e, n * 0.5))
				st.add_vertex(Vector3(p.x + s.x * e, h, p.y + s.y * e))
			if n:
				for t in [n * 2 - 2, n * 2, n * 2 - 1, n * 2 - 1, n * 2, n * 2 + 1]:
					st.add_index(t)
			n += 1
			on = p
	var m := ShaderMaterial.new()
	m.shader = load("res://su.gdshader")
	var d := MeshInstance3D.new()
	d.mesh = st.commit()
	d.material_override = m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)


func kamp() -> void:
	var bos := func(q: Vector2) -> bool: return Vector2(q.x * 0.8, q.y - 5).length() > 19 and not (absf(q.x) < 5 and q.y < 0 and q.y > -50)
	serp(["Pine_1", "Pine_3", "Pine_1", "CommonTree_1"], 130, func(q): return bos.call(q) and q.length() < 75, 0.9, 1.6)
	serp(["Pine_3", "Pine_1"], 50, func(q): return q.length() > 72, 1.1, 1.8)
	serp(["Bush_Common", "Fern_1"], 60, func(q): return bos.call(q) and q.length() < 60, 0.5, 1.0)
	serp(["Grass_Common_Short", "Grass_Common_Tall"], 420, func(q): return q.length() < 62 and yol(q.x, q.y) < 0.4, 0.28, 0.5)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 26, func(q): return bos.call(q) and q.length() < 65, 0.4, 1.4)
	# siper olarak kullanılan çalı ve sandıklar
	for q in [[-4.5, -14.0], [4.8, -19.0], [-3.8, -26.0], [9.5, -11.0], [-10.5, -6.0]]:
		koy("Bush_Common", q[0], yer(q[0], q[1]), q[1], q[0], 1.1)
	koy("Prop_Wagon", -13.5, yer(-13.5, 15) + 0.7, 17, 1.2)
	for q in [[3.6, 9.2, 0.3, 0.0], [4.6, 9.6, 1.1, 0.0], [4.0, 9.3, 0.7, 0.72], [-5.4, 4.8, 0.2, 0.0], [10.8, 5.6, 0.9, 0.0]]:
		koy("Prop_Crate", q[0], yer(q[0], q[1]) + q[3], q[1], q[2], 0.72)
	for i in 7:
		koy("Prop_WoodenFence_Single", 14.5, yer(14.5, i * 2.0), i * 2.0, PI / 2)


func magara() -> void:
	var s := SphereMesh.new()
	s.radius = 8.6
	s.height = 17.2
	s.radial_segments = 64
	s.rings = 32
	var A := s.surface_get_arrays(0)
	var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var gur := FastNoiseLite.new()
	gur.seed = 5
	gur.frequency = 0.16
	gur.fractal_octaves = 4
	for i in V.size():
		var q := V[i].normalized()
		var k := gur.get_noise_3dv(q * 9.0) * 2.4 + absf(gur.get_noise_3dv(q * 21.0)) * 1.1
		q = q * (8.6 + k)
		V[i] = Vector3(q.x, maxf(-0.4, q.y * 0.6), q.z)
	A[Mesh.ARRAY_VERTEX] = V
	A[Mesh.ARRAY_NORMAL] = null
	A[Mesh.ARRAY_TANGENT] = null
	var st := SurfaceTool.new()
	st.create_from_arrays(A)
	# yüzler içeri baksın
	var I: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	for i in range(0, I.size(), 3):
		var t0 := I[i]
		I[i] = I[i + 1]
		I[i + 1] = t0
	A[Mesh.ARRAY_INDEX] = I
	st = SurfaceTool.new()
	st.create_from_arrays(A)
	st.generate_normals()
	var m := StandardMaterial3D.new()
	var km := (P["Rock_Medium_1"][0][0] as Mesh).surface_get_material(0) as BaseMaterial3D
	m.albedo_texture = km.albedo_texture
	m.albedo_color = Color("#8a7f86")
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.3, 0.3, 0.3)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var d := MeshInstance3D.new()
	d.mesh = st.commit()
	d.material_override = m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)
	for i in 26:
		var a := i * 0.2417 * TAU
		var r := 6.9 + zar.randf() * 1.4
		if absf(angle_difference(a, PI)) < 0.35:
			continue
		koy(["Rock_Medium_1", "Rock_Medium_2"][i % 2], sin(a) * r, -0.15, cos(a) * r, zar.randf() * 6, zar.randf_range(0.5, 1.5))
	var g := SpotLight3D.new()  # ağızdan giren ay ışığı
	g.light_color = Color("#8fa8e8")
	g.light_energy = 5.0
	g.spot_range = 14
	g.spot_angle = 34
	g.look_at_from_position(Vector3(0, 3.6, -8.5), Vector3(0, 0, 0))
	add_child(g)


# aynı parçadan hepsi tek seferde çizilir; büyük haritada 40 m'lik parçalara bölünür
func yerlestir() -> void:
	for n in koyulan:
		if not P.has(n):
			push_warning("parça yok: " + n)
			continue
		var kucuk: bool = n.begins_with("Grass") or n.begins_with("Fern")
		var bol := {}
		for x: Transform3D in koyulan[n]:
			var k := Vector2i(floori(x.origin.x / 40), floori(x.origin.z / 40))
			if not bol.has(k):
				bol[k] = []
			bol[k].append(x)
		for k in bol:
			for q in P[n]:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = q[0]
				mm.instance_count = bol[k].size()
				var o := Vector3(k.x * 40 + 20, 0, k.y * 40 + 20)
				for i in bol[k].size():
					var x: Transform3D = bol[k][i]
					mm.set_instance_transform(i, Transform3D(x.basis, x.origin - o) * q[1])
				var d := MultiMeshInstance3D.new()
				d.multimesh = mm
				d.position = o
				if kucuk:
					d.visibility_range_end = 62
				elif harita == "meydan":
					d.visibility_range_end = 125
				d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if kucuk else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				add_child(d)


func carp(h: RefCounted) -> void:
	for e in evler:
		var q := Vector2(h.x, h.z).distance_to(e)
		if q < 4.9 and q > 0.01:
			h.x = e.x + (h.x - e.x) / q * 4.9
			h.z = e.y + (h.z - e.y) / q * 4.9
	var c := Vector2i(floori(h.x / 4), floori(h.z / 4))
	for i in range(-1, 2):
		for j in range(-1, 2):
			for a: Vector2 in agac.get(c + Vector2i(i, j), []):
				var q := Vector2(h.x, h.z).distance_to(a)
				if q < 0.8 and q > 0.01:
					h.x = a.x + (h.x - a.x) / q * 0.8
					h.z = a.y + (h.z - a.y) / q * 0.8
	var s: float = {aldag = 107.0, kamp = 66.0, kavakalti = 75.0, meydan = 112.0, magara = 6.2}[harita]
	var r := Vector2(h.x, h.z).length()
	if r > s:
		h.x *= s / r
		h.z *= s / r


func adim(dt: float, _h: RefCounted) -> void:
	t += dt
	ates.light_energy = taban * (1 + 0.14 * sin(t * 13) + 0.1 * sin(t * 23))
	sim_t -= dt
	if sim_t < 0:
		sim_t = 9 + randf() * 11
		simsek()
	if flas > 0:
		flas = maxf(0, flas - dt * 2.4)
		var f := flas * (0.4 if randf() < 0.25 else 1.0)
		env.ambient_light_energy = taban_isik * (1 + 3.2 * f)
