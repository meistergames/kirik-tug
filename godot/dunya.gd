extends Node3D
# Kavakaltı: zemin, evler, ağaçlar, ışık ve gök.

var gunes := DirectionalLight3D.new()
var ates := OmniLight3D.new()
var env := Environment.new()
var gokm := ShaderMaterial.new()
var gece := false
var yon := Vector3.UP
var P := {}  # parça adı -> [[Mesh, Transform3D]]
var koyulan := {}  # parça adı -> [Transform3D]
var evler: Array[Vector2] = []
var zar := RandomNumberGenerator.new()
var t := 0.0
var taban := 1.0


static func yol(x: float, z: float) -> float:
	var a := absf(x - sin(z * 0.12) * 1.6)
	var b := Vector2(x, z - 1).length()
	return maxf(clampf(1.6 - a * 0.55, 0, 1), clampf(1.7 - b / 5.2, 0, 1))


func yer(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z)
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
	ates.position = Vector3(4.2, 1.1, 3)
	ates.light_color = Color("#ff8a3c")
	ates.omni_range = 14
	add_child(ates)
	zemin()
	oku()
	kur()
	yerlestir()
	isik(false)


func isik(g: bool) -> void:
	gece = g
	var a := ["#26345a", "#080d1e", "#6f88c8"] if g else ["#e9a77c", "#5a6a9c", "#ffb265"]
	yon = (Vector3(-0.5, 0.62, 0.5) if g else Vector3(-0.6, 0.5, 0.5)).normalized()
	gokm.set_shader_parameter("a", Color(a[0]))
	gokm.set_shader_parameter("b", Color(a[1]))
	gokm.set_shader_parameter("g", Color(a[2]))
	gokm.set_shader_parameter("d", yon)
	gunes.look_at_from_position(Vector3.ZERO, -yon)
	gunes.light_color = Color("#a9c0ff" if g else "#ffd0a4")
	gunes.light_energy = 1.0 if g else 1.5
	env.ambient_light_color = Color("#6f8ad0" if g else "#c6cce6")
	env.ambient_light_energy = 1.0 if g else 1.25
	env.fog_light_color = Color("#1c2740" if g else "#d59a78")
	env.fog_depth_begin = 14 if g else 28
	env.fog_depth_end = 95 if g else 150
	taban = 5.0 if g else 2.0


func uzak_bak(v: bool) -> void:  # komutan yukarıdan bakarken sis çekilir
	env.fog_depth_begin = (14.0 if gece else 28.0) + (45.0 if v else 0.0)
	env.fog_depth_end = (95.0 if gece else 150.0) + (90.0 if v else 0.0)
	gunes.directional_shadow_max_distance = 85.0 if v else 34.0


func zemin() -> void:
	var n := 150
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var o1 := Color("#50563a").srgb_to_linear()
	var o2 := Color("#77704c").srgb_to_linear()
	var to := Color("#7a5a42").srgb_to_linear()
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
	var g: Node = load("res://model/dunya.glb").instantiate()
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
		if yol(x, z) > 0.25 or evler.any(func(e): return e.distance_to(Vector2(x, z)) < 6) or (b > 45 and not n.begins_with("Grass") and Vector2(x, z + 37).length() < 22):
			continue
		koy(n, x, yer(x, z) - 0.05, z, zar.randf() * 6, s0 + zar.randf() * (s1 - s0))
		k += 1
		if k >= kac:
			return


func kur() -> void:
	ev(-11, 4, PI / 2)
	ev(-10, 16, PI * 0.62, 2)
	ev(11, 2, -PI / 2, 2)
	ev(12, 15, -PI * 0.6, 1, false)
	ev(2, 25, PI)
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


# aynı parçadan hepsi tek seferde çizilir
func yerlestir() -> void:
	for n in koyulan:
		if not P.has(n):
			push_warning("parça yok: " + n)
			continue
		var kucuk: bool = n.begins_with("Grass") or n.begins_with("Fern")
		for q in P[n]:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = q[0]
			mm.instance_count = koyulan[n].size()
			for i in koyulan[n].size():
				mm.set_instance_transform(i, koyulan[n][i] * q[1])
			var d := MultiMeshInstance3D.new()
			d.multimesh = mm
			d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if kucuk else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(d)


func carp(h: RefCounted) -> void:
	for e in evler:
		var q := Vector2(h.x, h.z).distance_to(e)
		if q < 4.9 and q > 0.01:
			h.x = e.x + (h.x - e.x) / q * 4.9
			h.z = e.y + (h.z - e.y) / q * 4.9
	var r := Vector2(h.x, h.z).length()
	if r > 75:
		h.x *= 75 / r
		h.z *= 75 / r


func adim(dt: float, _h: RefCounted) -> void:
	t += dt
	ates.light_energy = taban * (1 + 0.14 * sin(t * 13) + 0.1 * sin(t * 23))
