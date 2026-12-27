extends Node3D
# Kavakaltı: zemin, evler, ağaçlar, ışık ve gök.

var gunes := DirectionalLight3D.new()
var ates := OmniLight3D.new()
var env := Environment.new()
var gokm := ShaderMaterial.new()
var gece := false
var harita := "kavakalti"
var hal := {}
var kar: CPUParticles3D
var kar_me := {}
var izg := PackedFloat32Array()  # büyük haritada yükseklik ızgarası (1 m)
var kutular: Array = []  # duvarlar: [x0, x1, z0, z1, yükseklik]
var kapi: Node3D
var acik := true
var dag_m: ShaderMaterial
var agac := {}  # 4 m kareler: gövdeye çarpma
var ortam_ad := ""
var taban_isik := 1.0
var yagmur: MultiMeshInstance3D
var flas := 0.0
var sim_t := 1e9
var renk_m: StandardMaterial3D
var alevler: Array = []
const ORT := {
	aksam = {a = "#e9a77c", b = "#5a6a9c", g = "#ffb265", d = Vector3(-0.6, 0.5, 0.5), gr = "#ffd0a4", ge = 1.5, ar = "#c6cce6", ae = 1.25, sr = "#d3a288", s0 = 34, s1 = 175, at = 2.0},
	gece = {a = "#26345a", b = "#080d1e", g = "#6f88c8", d = Vector3(-0.5, 0.62, 0.5), gr = "#a9c0ff", ge = 1.25, ar = "#7890d0", ae = 1.45, sr = "#1c2740", s0 = 14, s1 = 95, at = 5.0},
	firtina = {a = "#2c3850", b = "#0d1322", g = "#3c4c74", d = Vector3(-0.45, 0.66, 0.4), gr = "#9db4ea", ge = 1.25, ar = "#7f96cc", ae = 2.3, sr = "#263350", s0 = 12, s1 = 88, at = 7.0},
	gun = {a = "#cfd6d8", b = "#5c80ac", g = "#ffe6b8", d = Vector3(-0.45, 0.72, 0.4), gr = "#ffecce", ge = 1.4, ar = "#a9b8d2", ae = 0.98, sr = "#bcc3c4", s0 = 34, s1 = 165, at = 1.5},
	kuru = {a = "#2a3a60", b = "#0a1024", g = "#7088c0", d = Vector3(-0.5, 0.6, 0.45), gr = "#a4bcf4", ge = 1.25, ar = "#7890cc", ae = 1.45, sr = "#1e2a44", s0 = 14, s1 = 92, at = 7.0},
	safak = {a = "#e0a08c", b = "#5a6690", g = "#ffa878", d = Vector3(0.7, 0.3, 0.45), gr = "#ffc09a", ge = 1.45, ar = "#b2b6d2", ae = 1.4, sr = "#b99ca4", s0 = 24, s1 = 140, at = 1.0},
	kizil = {a = "#edbd92", b = "#7a7090", g = "#ffcf90", d = Vector3(0.55, 0.55, 0.3), gr = "#ffdcb0", ge = 1.5, ar = "#c4b4c4", ae = 1.05, sr = "#d8a27c", s0 = 40, s1 = 175, at = 1.0},
	taht = {a = "#1a1418", b = "#100c10", g = "#000000", d = Vector3(0.5, 0.7, -0.3), gr = "#ffcf9a", ge = 0.0, ar = "#9a96b4", ae = 1.25, sr = "#1a1216", s0 = 24, s1 = 70, at = 1.2},
	culus = {a = "#d8c8b0", b = "#8a90a8", g = "#ffe6b8", d = Vector3(0.6, 0.55, -0.5), gr = "#ffe0b0", ge = 0.5, ar = "#ccc8cc", ae = 1.5, sr = "#c8b49a", s0 = 30, s1 = 90, at = 0.8},
	magara = {a = "#0b0b12", b = "#07070c", g = "#000000", d = Vector3(0, 1, 0), gr = "#000000", ge = 0.0, ar = "#6a7498", ae = 0.9, sr = "#0a0a10", s0 = 8, s1 = 30, at = 7.5},
}
# gök ve renk havası: kapalılık, bulutun aydınlık ve karanlık yüzü, yıldız, yer sisi, güneş saçılması, kontrast, doygunluk
const HAVA := {
	aksam = [0.42, "#ffd2a0", "#7d6480", 0.0, 0.26, 0.12, 1.05, 1.04],
	gece = [0.35, "#5c74ac", "#141c34", 0.9, 0.40, 0.0, 1.0, 0.92],
	firtina = [0.96, "#7488b0", "#1a2236", 0.0, 0.50, 0.0, 1.0, 0.90],
	gun = [0.40, "#ffffff", "#8b9ab4", 0.0, 0.16, 0.10, 1.06, 1.06],
	kuru = [0.30, "#5a72a8", "#121a30", 1.0, 0.40, 0.0, 1.0, 0.92],
	safak = [0.52, "#ffcdb4", "#79708e", 0.05, 0.55, 0.16, 1.03, 1.04],
	kizil = [0.50, "#ffdca4", "#8c6474", 0.0, 0.20, 0.16, 1.10, 1.05],
	taht = [0.4, "#ffffff", "#808080", 0.0, 0.0, 0.0, 1.06, 1.0],
	culus = [0.4, "#ffffff", "#909090", 0.0, 0.0, 0.0, 1.05, 1.02],
	magara = [0.4, "#404040", "#101010", 0.0, 0.0, 0.0, 1.0, 0.95],
}
var kub_m := ShaderMaterial.new()
var gk: MeshInstance3D
var pus_m := ShaderMaterial.new()
var cim: MultiMeshInstance3D
var cim_m: ShaderMaterial
var yansi := ""  # yansıması hesaplanmış ortam
var yon := Vector3.UP
var P := {}  # parça adı -> [[Mesh, Transform3D]]
var koyulan := {}  # parça adı -> [Transform3D]
var evler: Array[Vector2] = []
var engel: Array = []  # kameranın giremeyeceği yerler: Vector3(x, z, yarıçap)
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
	if harita == "payitaht":
		if z > -3:
			return 1.0 if absf(x) < 9 or z > 58 else 0.75
		return maxf(clampf(1.7 - absf(x - sin(z * 0.09) * 1.5) * 0.42, 0, 1), clampf(1.2 - Vector2(x * 0.6, z + 66).length() / 16.0, 0, 0.8))
	if harita == "taht":
		return 1.0
	if harita == "kizilova":
		var m := clampf(1.6 - absf(x - (gecit_x(z) if z < -30 else 3.0 * sin(z * 0.05) * clampf((42 - z) / 20, 0, 1))) * 0.4, 0, 1)
		return maxf(m * float(z < 88), clampf(1.25 - Vector2(x * 0.75, z - 64).length() / 26.0 + 0.2 * sin(x) * sin(z * 0.7), 0, 0.85))
	if harita == "ulukaya":
		var m := clampf(1.7 - absf(x - sin(z * 0.1) * 0.8) * 0.42, 0, 1) * float(z < 72)
		if absf(x) < 27 and z > 34 and z < 80:
			m = maxf(m, 0.85 + 0.15 * sin(x) * sin(z * 0.8))
		return maxf(m, clampf(1.2 - Vector2(x * 0.7, z + 36).length() / 14.0, 0, 0.9))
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
	if harita == "taht":
		return 0.45 * smoothstep(11.6, 12.0, z)
	if harita == "payitaht":
		var r1 := sqrt(x * x + z * z)
		return 0.35 * sin(x * 0.06 + 1) * cos(z * 0.07) * smoothstep(-8.0, -22.0, z) + maxf(0, r1 - 98) * 0.4 * float(z < 0)
	if harita == "kizilova":
		var r0 := sqrt(x * x + z * z)
		var dz := 0.55 * sin(x * 0.06 + 1) * cos(z * 0.055) * smoothstep(8.0, 26.0, absf(z - 66) - 10 + absf(x) * 0.4)
		var ka := 0.9 * sin(x * 0.45 + z * 0.3) + 0.7 * sin(z * 0.62 - x * 0.2)
		var ge := smoothstep(0.4, 5.5, absf(x - gecit_x(z)) - gecit_g(z) + ka * 0.5) * smoothstep(-26.0, -40.0, z) * (13.5 + ka * 1.6)
		var ku := smoothstep(89.6, 94.0, z + ka * 0.5) * (12 + ka * 1.4)
		return dz + maxf(maxf(ge, ku), smoothstep(98.0, 112.0, r0) * 9 * float(z > -40))
	if harita == "ulukaya":
		var rr := sqrt(x * x + (z - 20) * (z - 20))
		var ic := maxf(absf(x) - 27, absf(z - 56) - 22)  # kale düzlüğü
		var k := smoothstep(2.0, 20.0, ic)
		var ham := 0.6 * sin(x * 0.07 + 1) * cos(z * 0.06) + 0.25 * sin(x * 0.21 + z * 0.15)
		return lerpf(2.2, ham * clampf((absf(x) - 6) / 14, 0.25, 1), k) + maxf(0, rr - 82) * 0.55 + maxf(0, z - 84) * 0.8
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
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.sky = gok
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.0
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0
	env.fog_sky_affect = 0.0
	we.environment = env
	add_child(we)
	gunes.shadow_enabled = true
	gunes.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	gunes.directional_shadow_max_distance = 42
	gunes.shadow_bias = 0.06
	gunes.shadow_normal_bias = 1.2
	add_child(gunes)
	ates.light_color = Color("#ff8a3c")
	ates.omni_range = 15
	add_child(ates)
	if harita in ["aldag", "ulukaya", "kizilova", "payitaht"]:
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
	elif harita == "ulukaya":
		ates_koy(-9, 52, 1.0)
		for q in [[-4.2, 30.6], [4.2, 30.6], [-5, 66.6], [5, 66.6]]:
			ates_koy(q[0], q[1], 0.42, 1.6)
	elif harita == "taht":
		ates.position = Vector3(0, 5.2, 7)
		ates.light_color = Color("#ffd8ac")
		for q in [[-6.4, -9], [6.4, -9], [-6.4, 0], [6.4, 0], [-3.2, 14.6], [3.2, 14.6]]:
			ates_koy(q[0], q[1], 0.42, 1.7, true)
	elif harita == "payitaht":
		ates_koy(-3, -80, 1.0)
		for q in [[-22, -56], [24, -51], [-4.8, -3.2], [4.8, -3.2], [-6.6, 20], [6.6, 36], [-6.6, 52], [5, 69]]:
			ates_koy(q[0], q[1], 0.45 if q[1] > -10 else 0.8, 1.6 if q[1] > -10 else 0.0, q[1] < -10 or q[1] in [20, 52])
	elif harita == "kizilova":
		ates_koy(0, 62.5, 1.1)
		for q in [[-5.6, 43.2], [5.6, 43.2], [-2.6, 87.6], [2.6, 87.6]]:
			ates_koy(q[0], q[1], 0.42, 1.6)
		for q in [[-19, 80], [22, 66], [gecit_x(-55) + 4, -55]]:
			ates_koy(q[0], q[1], 0.8, 0.0, true)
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
	if harita not in ["magara", "taht"]:
		daglar()
		kubbe_kur()
		cim_kur()
		pus_kur()
	if hal.get("kis", false):
		kar_kur()
	isik(false)


func isik(g: bool) -> void:
	ortam("gece" if g else "aksam")


func ortam(k: String) -> void:
	ortam_ad = k
	var o: Dictionary = ORT[k]
	gece = k == "gece"
	yon = o.d.normalized()
	gok_kur(k, k, 0)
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
	dag_renk(Color(o.sr), Color(o.a))
	yagmur.visible = k == "firtina"
	RenderingServer.global_shader_parameter_set("islak", 1.0 if k == "firtina" else (0.42 if harita == "meydan" and k == "safak" else 0.0))
	sim_t = 7.0 if k == "firtina" else 1e9


func ortam_ara(x: String, y: String, k: float) -> void:  # iki ortam arası yumuşak geçiş
	var p: Dictionary = ORT[x]
	var q: Dictionary = ORT[y]
	var r := func(n: String) -> Color: return Color(p[n]).lerp(Color(q[n]), k)
	ortam_ad = x
	gece = x == "kuru"
	yon = p.d.normalized().slerp(q.d.normalized(), k)
	gok_kur(x, y, k)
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
	dag_renk(r.call("sr"), r.call("a"))


func gok_kur(x: String, y: String, k: float) -> void:
	var p: Dictionary = ORT[x]
	var q: Dictionary = ORT[y]
	var hp: Array = HAVA[x]
	var hq: Array = HAVA[y]
	for n in ["a", "b", "g"]:
		kub_m.set_shader_parameter(n, Color(p[n]).lerp(Color(q[n]), k))
	kub_m.set_shader_parameter("d", yon)
	kub_m.set_shader_parameter("ort", lerpf(hp[0], hq[0], k))
	kub_m.set_shader_parameter("ac", Color(hp[1]).lerp(Color(hq[1]), k))
	kub_m.set_shader_parameter("ko", Color(hp[2]).lerp(Color(hq[2]), k))
	kub_m.set_shader_parameter("yil", lerpf(hp[3], hq[3], k))
	pus_m.set_shader_parameter("bol", lerpf(hp[4], hq[4], k))
	pus_m.set_shader_parameter("renk", Color(p.sr).lerp(Color(q.sr), k).lightened(0.12))
	env.fog_sun_scatter = lerpf(hp[5], hq[5], k)
	env.adjustment_contrast = lerpf(hp[6], hq[6], k)
	env.adjustment_saturation = lerpf(hp[7], hq[7], k)
	if yansi != x:  # yansıma haritası pahalı: yalnız ortam değişince
		yansi = x
		for n in ["a", "b", "g"]:
			gokm.set_shader_parameter(n, Color(p[n]))
		gokm.set_shader_parameter("d", p.d.normalized())


func dok(ad: String) -> ImageTexture:
	var im: Image = load("res://%s.png" % ad).get_image()
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func kubbe_kur() -> void:
	var s := SphereMesh.new()
	s.radius = 380
	s.height = 760
	s.radial_segments = 48
	s.rings = 24
	kub_m.shader = load("res://kubbe.gdshader")
	kub_m.set_shader_parameter("bulut", dok("bulut"))
	gk = MeshInstance3D.new()
	gk.mesh = s
	gk.material_override = kub_m
	gk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gk.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800)
	add_child(gk)


var h_im: Image
var o_im: Image


func cim_kur() -> void:  # beş yapraklı ot öbeği, kahramanın çevresinde
	var kis: bool = hal.get("kis", false)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in 6:
		var a := i * TAU / 6 + r.randf() * 0.6
		var y := Vector3(sin(a), 0, cos(a))
		var w := Vector3(y.z, 0, -y.x) * r.randf_range(0.011, 0.018)
		var b := y * r.randf_range(0.02, 0.13)
		var u := r.randf_range(0.20, 0.36)
		var e := y * r.randf_range(0.05, 0.17)
		var o := b + Vector3(0, u * 0.55, 0) + e * 0.35
		var t0 := b + Vector3(0, u, 0) + e
		for q in [[b - w, 0.0], [b + w, 0.0], [o + w * 0.8, 0.55], [b - w, 0.0], [o + w * 0.8, 0.55], [o - w * 0.8, 0.55], [o - w * 0.8, 0.55], [o + w * 0.8, 0.55], [t0, 1.0]]:
			st.set_uv(Vector2(0, q[1]))
			st.set_normal(Vector3.UP)
			st.add_vertex(q[0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = st.commit()
	var n := 1100 if kis else 5200
	mm.instance_count = n
	var b_ := PackedFloat32Array()
	b_.resize(n * 20)
	for i in n:
		var o := i * 20
		b_[o] = 1
		b_[o + 5] = 1
		b_[o + 10] = 1
		for k in 4:
			b_[o + 12 + k] = 1
			b_[o + 16 + k] = r.randf()
	mm.buffer = b_
	cim_m = ShaderMaterial.new()
	cim_m.shader = load("res://cim.gdshader")
	cim_m.set_shader_parameter("yuk", ImageTexture.create_from_image(h_im))
	cim_m.set_shader_parameter("ort", ImageTexture.create_from_image(o_im))
	cim_m.set_shader_parameter("kar", 1.0 if kis else 0.0)
	cim_m.set_shader_parameter("boy", {kizilova = 0.85, payitaht = 0.8}.get(harita, 1.0) * (1.25 if hal.get("bahar", false) else 1.0))
	cim = MultiMeshInstance3D.new()
	cim.multimesh = mm
	cim.material_override = cim_m
	cim.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
	cim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cim)


func pus_kur() -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = 34
	for i in 34:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_custom_data(i, Color(zar.randf(), zar.randf(), zar.randf(), zar.randf()))
	pus_m.shader = load("res://pus.gdshader")
	pus_m.set_shader_parameter("bulut", kub_m.get_shader_parameter("bulut"))
	pus_m.set_shader_parameter("yuk", cim_m.get_shader_parameter("yuk"))
	pus_m.render_priority = 1
	var d := MultiMeshInstance3D.new()
	d.multimesh = mm
	d.material_override = pus_m
	d.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(d)


func kalite(k: int) -> void:  # cihaz zorlanınca ot seyrelir
	if cim:
		cim.multimesh.visible_instance_count = int(cim.multimesh.instance_count * [1.0, 1.0, 0.75, 0.6, 0.45, 0.35, 0.25, 0.2][k])


func dag_renk(sis: Color, ufuk: Color) -> void:
	if dag_m:
		dag_m.set_shader_parameter("sis", sis)
		dag_m.set_shader_parameter("ufuk", ufuk)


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
		i.light_energy = 1.5 if harita == "taht" else (4.0 if yerel else 2.5)
		if harita == "taht":
			i.light_color = Color("#ffc890")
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
	gunes.directional_shadow_max_distance = 85.0 if v else 42.0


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
	var kis: bool = hal.get("kis", false)
	if kis:
		o1 = Color("#858d9a").srgb_to_linear()
		o2 = Color("#99a1ad").srgb_to_linear()
		to = Color("#6c6462").srgb_to_linear()
	elif hal.get("bahar", false):
		o1 = Color("#4f6636").srgb_to_linear()
		o2 = Color("#7c8a44").srgb_to_linear()
		to = Color("#6e5640").srgb_to_linear()
	if harita == "payitaht":
		o1 = Color("#55643c").srgb_to_linear()
		o2 = Color("#84864a").srgb_to_linear()
		to = Color("#8a7c68").srgb_to_linear()
	var kz := harita == "kizilova"
	if kz:
		o1 = Color("#7d5236").srgb_to_linear()
		o2 = Color("#a87a4a").srgb_to_linear()
		to = Color("#8c5236").srgb_to_linear()
	h_im = Image.create(n + 1, n + 1, false, Image.FORMAT_RH)
	o_im = Image.create(n + 1, n + 1, false, Image.FORMAT_RGBA8)
	for j in n + 1:
		for i in n + 1:
			var x := (float(i) / n - 0.5) * 240
			var z := (float(j) / n - 0.5) * 240
			V.append(Vector3(x, yer(x, z), z))
			N.append(Vector3(yer(x - 0.5, z) - yer(x + 0.5, z), 1, yer(x, z - 0.5) - yer(x, z + 0.5)).normalized())
			C.append(o1.lerp(o2, 0.5 + 0.5 * sin(x * 0.21 + sin(z * 0.17) * 2)).lerp(to, yol(x, z) * 0.55).linear_to_srgb())
			if kz and N[-1].y < 0.86:  # yamaçlarda kat kat kızıl kaya
				var ky := V[-1].y * 1.15 + sin(x * 0.2) * 0.5
				C[-1] = C[-1].lerp(Color("#7a3a26").lerp(Color("#a8603c"), 0.5 + 0.5 * sin(ky * 2.1)), smoothstep(0.86, 0.6, N[-1].y))
			U.append(Vector2(i, j) * 70.0 / n)
			var yl := yol(x, z)
			h_im.set_pixel(i, j, Color(V[-1].y, 0, 0))
			var sik := clampf(1.05 - yl * 1.9, 0, 1) * smoothstep(0.80, 0.93, N[-1].y) * (0.62 + 0.38 * sin(x * 0.19 + 2 * sin(z * 0.11)) * sin(z * 0.23))
			if kz:
				sik *= 0.45
			if harita == "aldag" and DERE_D(Vector2(x, z)) < 2.2:
				sik = 0
			o_im.set_pixel(i, j, Color(C[-1], sik))
			C[-1].a = yl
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
	var m := ShaderMaterial.new()
	m.shader = load("res://zemin.gdshader")
	m.set_shader_parameter("ren", dok("zemin_r"))
	m.set_shader_parameter("egim", dok("zemin_e"))
	m.set_shader_parameter("kar", 1.0 if kis else 0.0)
	m.set_shader_parameter("kuru", 1.0 if harita == "taht" else (0.35 if kz else 0.0))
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
	engel.append(Vector3(x, z, 4.7))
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
	if harita == "ulukaya":
		ulukaya()
		return
	if harita == "kizilova":
		kizilova()
		return
	if harita == "payitaht":
		payitaht()
		return
	if harita == "taht":
		taht_odasi()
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
	var ilk: String = n[0]
	kac = int(kac * (0.4 if ilk.begins_with("Grass") else (1.7 if ilk.begins_with("Bush") or ilk.begins_with("Fern") else (1.33 if ilk.begins_with("Pine") or ilk.begins_with("Common") else 1.0))))  # yer otu cim_kur'dan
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
	if hal.get("bahar", false):
		serp(["Flower_3_Group"], 380, func(q): return q.length() < 95 and yol(q.x, q.y) < 0.75, 0.2, 0.45)
		serp(["Grass_Common_Short", "Grass_Common_Tall"], 1300, func(q): return absf(q.x) < 45 and q.y > -70 and q.y < 40, 0.28, 0.5)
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
	serp(["Grass_Common_Short", "Grass_Common_Tall", "Grass_Common_Short"], 500 if hal.get("kis", false) else 2300, func(q): return yol(q.x, q.y) < 0.3 and DERE_D(q) > 1.5 and q.length() > 16 and q.length() < 104, 0.28, 0.55)
	if hal.get("bahar", false):
		serp(["Flower_3_Group"], 420, func(q): return yol(q.x, q.y) < 0.2 and DERE_D(q) > 2 and q.length() > 16 and q.length() < 100, 0.2, 0.45)
	# derenin kıyı taşları
	for i in 70:
		var t := zar.randf() * (DERE.size() - 1.001)
		var p: Vector2 = DERE[int(t)].lerp(DERE[int(t) + 1], fmod(t, 1.0))
		var a := zar.randf() * TAU
		p += Vector2(sin(a), cos(a)) * zar.randf_range(1.6, 3.2)
		koy(["Rock_Medium_1", "Rock_Medium_2"][i % 2], p.x, yer(p.x, p.y) - 0.1, p.y, a, zar.randf_range(0.12, 0.4))
	# kamplar: çadır, sandık, bayrak
	var ku: Array = hal.get("koy", [0, 0, 0])
	for k in 3:
		var q: Array = [[-50, 28, 3], [52, -22, 3], [-66, -78, 5]][k]
		if ku[k]:
			for i in 3:
				var a: float = [[0.5, 2.7, 4.6], [0.3, 1.9, 3.4], [2.3, 3.7, 5.3]][k][i]
				ev(q[0] + sin(a) * 11.5, q[1] + cos(a) * 11.5, a + PI, 1 + (i + k) % 2, i != 1)
			for i in 4:
				koy("Prop_WoodenFence_Single", q[0] - 6.4 + i * 2, yer(q[0] - 6.4 + i * 2, q[1] - 5.6), q[1] - 5.6, 0)
			koy("Prop_Wagon", q[0] + 5.5, yer(q[0] + 5.5, q[1] - 1) + 0.7, q[1] - 1, 1.1)
			continue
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


# ---------- kış ----------
func karli(me: Mesh) -> Mesh:  # aynı parça, üstü karlı
	if kar_me.has(me):
		return kar_me[me]
	var y: Mesh = me.duplicate()
	for i in y.get_surface_count():
		var b := me.surface_get_material(i) as BaseMaterial3D
		if b == null or b.resource_name == "MI_WindowGlass":
			continue
		var m := ShaderMaterial.new()
		m.shader = load("res://kar.gdshader")
		m.set_shader_parameter("doku", b.albedo_texture)
		m.set_shader_parameter("renk", b.albedo_color)
		m.set_shader_parameter("esik", 0.45 if b.transparency else 0.0)
		m.set_shader_parameter("bol", 0.55 if b.resource_name.begins_with("Grass") else 1.0)
		y.surface_set_material(i, m)
	kar_me[me] = y
	return y


func kar_kur() -> void:
	kar = CPUParticles3D.new()
	kar.amount = 260
	kar.lifetime = 6.0
	kar.preprocess = 6.0
	kar.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	kar.emission_box_extents = Vector3(15, 0.5, 15)
	kar.direction = Vector3.DOWN
	kar.spread = 20
	kar.initial_velocity_min = 1.0
	kar.initial_velocity_max = 1.7
	kar.gravity = Vector3(0.12, -0.1, 0.06)
	kar.scale_amount_min = 0.5
	kar.scale_amount_max = 1.3
	var q := QuadMesh.new()
	q.size = Vector2(0.045, 0.045)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.95, 0.97, 1.0)
	q.material = m
	kar.mesh = q
	kar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kar)


# ---------- payitaht ----------
var ypr := {}


func kt(k: String, w: float, h: float, d: float, x: float, y: float, z: float, a := 0.0) -> void:
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d)
	ypr[k].append_from(b, 0, Transform3D(Basis(Vector3.UP, a), Vector3(x, y, z)))


func sl(k: String, r0: float, r1: float, h: float, x: float, y: float, z: float, n := 20) -> void:
	var b := CylinderMesh.new()
	b.top_radius = r0
	b.bottom_radius = r1
	b.height = h
	b.radial_segments = n
	b.rings = 1
	ypr[k].append_from(b, 0, Transform3D(Basis.IDENTITY, Vector3(x, y + h / 2, z)))


func kubbe(k: String, r: float, x: float, y: float, z: float, bas := 1.0) -> void:
	var b := SphereMesh.new()
	b.radius = r
	b.height = r * 2 * bas
	b.is_hemisphere = false
	b.radial_segments = 28
	b.rings = 14
	ypr[k].append_from(b, 0, Transform3D(Basis.IDENTITY, Vector3(x, y, z)))
	sl("altin", 0.03 * r, 0.05 * r, 0.32 * r, x, y + r * bas - 0.05, z, 8)


func yapi_ac() -> void:
	ypr = {}
	for k in ["tas", "koyu", "kursun", "ahsap", "bosluk", "altin", "hali", "siva", "isik"]:
		ypr[k] = SurfaceTool.new()


func yapi_bitir(tas: Color, koyu: Color) -> void:
	var duz_m := func(c: Color, me: float, ru: float, isikli := false) -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.metallic = me
		m.roughness = ru
		if isikli:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return m
	var ml := {tas = tas_m("MI_UnevenBrick", tas, 0.3), koyu = tas_m("MI_RockTrim", koyu, 0.3), siva = tas_m("MI_Plaster", tas, 0.25), ahsap = tas_m("MI_WoodTrim", Color("#8a6a50"), 0.5),
		kursun = duz_m.call(Color("#4f6f7c"), 0.35, 0.5), altin = duz_m.call(Color("#d8a848"), 0.8, 0.35), hali = duz_m.call(Color("#7a1a20"), 0.0, 1.0), bosluk = duz_m.call(Color("#1a120e"), 0.0, 1.0, true), isik = duz_m.call(Color("#ffe6b4"), 0.0, 1.0, true)}
	for k in ypr:
		var me: ArrayMesh = ypr[k].commit()
		if me == null or me.get_surface_count() == 0:
			continue
		var d := MeshInstance3D.new()
		d.mesh = me
		d.material_override = ml[k]
		add_child(d)


func payitaht() -> void:
	yapi_ac()
	kutular = [[-70.0, -3.4, -1.8, 1.8, 9.0], [3.4, 70.0, -1.8, 1.8, 9.0]]
	# büyük sur
	for q in [-1, 1]:
		kt("tas", 64, 11, 3, q * 36.5, 4.0, 0)
		kt("koyu", 64, 0.4, 3.6, q * 36.5, 9.3, 0)
		kt("koyu", 64, 1.6, 3.8, q * 36.5, 0.2, 0)
		for i in 36:
			kt("tas", 1.0, 1.1, 0.5, q * (5.6 + i * 1.78), 10.0, -1.5)
		for i in 4:
			var x: float = q * (18.0 + i * 15.5)
			sl("tas", 3.1, 3.4, 15, x, -2, -0.6)
			sl("koyu", 3.7, 3.2, 0.9, x, 12.4, -0.6)
			for j in 10:
				var a := j * TAU / 10
				kt("tas", 1.0, 1.0, 0.45, x + sin(a) * 3.3, 13.8, -0.6 + cos(a) * 3.3, a)
	# kapı: iki kule, kemer, kubbe
	for x in [-6.2, 6.2]:
		sl("tas", 2.7, 3.0, 19, x, -2, -0.4)
		sl("koyu", 3.2, 2.8, 0.8, x, 16.4, -0.4)
		kubbe("kursun", 2.8, x, 17.2, -0.4, 1.15)
	kt("tas", 8.0, 5.2, 3.4, 0, 9.4, 0)
	kt("koyu", 8.2, 0.45, 3.9, 0, 6.8, 0)
	kt("altin", 5.4, 0.3, 0.1, 0, 10.4, -1.75)
	kt("altin", 5.4, 0.3, 0.1, 0, 8.4, -1.75)
	kubbe("kursun", 3.2, 0, 12.0, 0.2, 0.9)
	kapi = Node3D.new()
	add_child(kapi)
	var ks := {}
	for i in 7:
		var b := BoxMesh.new()
		b.size = Vector3(0.96, 6.7, 0.35)
		var d := MeshInstance3D.new()
		d.mesh = b
		d.material_override = tas_m("MI_WoodTrim", Color("#7a5a44"), 0.5)
		d.position = Vector3(-2.94 + i * 0.98, 3.35, -0.6)
		kapi.add_child(d)
	# cadde evleri
	for i in 6:
		var z := 11.0 + i * 9.4
		ev(-13.2, z, PI / 2, 1 + i % 2, i % 3 != 1)
		ev(13.2, z + 1.5, -PI / 2, 2 - i % 2, i % 3 != 0)
	evler.clear()  # cadde sınırı ayrı tutulur
	for q in [[-6.6, 13, PI / 2], [6.6, 28, -PI / 2], [-6.6, 44, PI / 2], [6.7, 12, -PI / 2], [-6.6, 31, PI / 2]]:
		duz("e_tezgah", Vector2(q[0], q[1]), q[2])
	for q in [[-5.4, 21.6], [-2.6, 21.0], [4.4, 21.4], [-4.6, 37.6], [2.4, 37.2], [5.2, 37.8], [-5.4, 53.4], [-1.8, 53.0], [4.8, 53.6]]:
		duz("e_kazik", Vector2(q[0], q[1]), PI)
	for q in [[6.0, 22, 0.3], [5.4, 22.8, 1.0], [-6.0, 38.6, 0.5], [0.2, 38.2, 0.9], [6.2, 54, 0.2], [2.0, 53.8, 0.7]]:
		koy("Prop_Crate", q[0], 0, q[1], q[2], 0.85)
	koy("Prop_Wagon", -5.4, 0.7, 26, 1.4)
	koy("Prop_Wagon", 5.0, 0.7, 47, 0.3)
	for z in [8.0, 24.0, 40.0, 56.0]:
		for x in [-8.2, 8.2]:
			duz("e_sancak", Vector2(x, z), 0.0 if x > 0 else PI, 1.7)
	# saray
	kt("siva", 46, 15, 14, 0, 6.5, 80.5)
	kt("koyu", 47, 1.6, 15, 0, 0.6, 80.5)
	kt("koyu", 47, 0.6, 15, 0, 14.2, 80.5)
	for i in 5:
		kt("koyu", 12 - i * 1.0, 0.22, 3.4 - i * 0.6, 0, 0.1 + i * 0.0, 73.4 + i * 0.0) if i == 0 else null
	for i in 10:
		var x := -20.25 + i * 4.5
		if absf(x) > 3:
			kt("koyu", 1.9, 3.2, 0.3, x, 4.6, 73.5)
			kt("isik", 1.3, 2.6, 0.34, x, 4.6, 73.5)
			kt("koyu", 1.9, 2.8, 0.3, x, 10.4, 73.5)
			kt("isik" if i % 3 else "bosluk", 1.3, 2.2, 0.34, x, 10.4, 73.5)
		sl("tas", 0.42, 0.5, 13, x + 2.25, 0, 73.2, 12)
	kt("koyu", 6.4, 8.2, 0.9, 0, 4.1, 73.2)
	kt("bosluk", 4.2, 6.4, 0.6, 0, 3.2, 73.0)
	kt("ahsap", 3.9, 6.1, 0.3, 0, 3.05, 72.7)
	kt("altin", 4.2, 0.25, 0.3, 0, 6.4, 72.6)
	kubbe("kursun", 8.5, 0, 14.4, 82, 0.95)
	for x in [-14.0, 14.0]:
		kubbe("kursun", 4.6, x, 14.4, 80.5, 0.95)
	for x in [-23.5, 23.5]:
		sl("siva", 1.7, 2.0, 24, x, -0.5, 75)
		sl("koyu", 2.2, 1.8, 0.7, x, 23, 75)
		sl("kursun", 0.0, 2.1, 5.0, x, 23.6, 75)
	yapi_bitir(Color("#d8c8ac"), Color("#a89880"))
	for x in [-3.9, 3.9]:
		var d := MeshInstance3D.new()
		d.mesh = load("res://model/e_flama0.res")
		d.material_override = renkli()
		d.transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.5), Vector3(x, 9.0, 72.6))
		add_child(d)
	# beylerin çadırları
	for q in [[-26, -50, 0.9], [-24, -58, 0.4], [-18, -46, 2.0], [25, -44, -0.8], [17, -42, -2.2], [27, -52, -1.2], [30, -72, -1.4], [28, -80, -1.0], [0, -93, 0.0], [-7.5, -91, 0.3], [7.5, -91, -0.3], [-40, -40, 0.8], [-46, -48, 1.0], [42, -36, -0.9], [-34, -70, 1.2], [44, -62, -1.3]]:
		duz("e_cadir", Vector2(q[0], q[1]), q[2], 1.5 if q[0] == 0 else 1.0)
	for q in [[-20, -55], [18, -50], [22, -76], [3.5, -84], [-3.5, -84]]:
		duz("e_sancak", Vector2(q[0], q[1]), q[0], 1.4)
	var acikt := func(q: Vector2) -> bool: return q.y < -12 and q.length() < 105 and not (absf(q.x) < 32 and q.y > -92)
	serp(["CommonTree_1", "CommonTree_3", "Pine_1"], 90, func(q): return acikt.call(q) and absf(q.x) > 40, 0.8, 1.5)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 30, acikt, 0.4, 1.4)
	serp(["Flower_3_Group"], 200, func(q): return q.y < -8 and yol(q.x, q.y) < 0.3 and q.length() < 95, 0.2, 0.45)
	serp(["Grass_Common_Short", "Grass_Common_Tall"], 2000, func(q): return q.y < -5 and yol(q.x, q.y) < 0.3 and q.length() < 100, 0.28, 0.55)


func taht_odasi() -> void:
	yapi_ac()
	kutular = [[-12.0, -8.6, -22.0, 24.0, 9.0], [8.6, 12.0, -22.0, 24.0, 9.0], [-12.0, 12.0, -22.0, -18.4, 9.0], [-12.0, 12.0, 18.0, 24.0, 9.0], [-1.0, 1.0, 15.9, 18.0, 3.0]]
	for i in 6:
		for x in [-6.4, 6.4]:
			if i != 1 and i != 3:
				kutular.append([x - 0.55, x + 0.55, -14.0 + i * 5.2 - 0.55, -14.0 + i * 5.2 + 0.55, 8.0])
			var z := -14.0 + i * 5.2
			sl("siva", 0.46, 0.5, 6.6, x, 0.5, z, 16)
			sl("koyu", 0.62, 0.75, 0.6, x, 0, z, 16)
			sl("altin", 0.75, 0.48, 0.7, x, 6.9, z, 16)
			kt("koyu", 1.7, 0.5, 1.7, x, 7.8, z)
			kt("siva", 1.0, 0.9, 5.2, x, 8.4, z)
	for q in [-1, 1]:
		kt("siva", 0.6, 11, 42, q * 9.2, 5.0, 0)
		kt("koyu", 0.8, 1.5, 42, q * 9.1, 0.7, 0)
		kt("altin", 0.72, 0.12, 42, q * 9.1, 1.55, 0)
		for i in 5:
			var z := -11.4 + i * 5.2
			kt("koyu", 0.3, 4.0, 2.0, q * 8.85, 5.0, z)
			kt("isik", 0.34, 3.4, 1.4, q * 8.84, 5.0, z)
			for j in 2:
				kt("koyu", 0.38, 3.4, 0.09, q * 8.83, 5.0, z - 0.35 + j * 0.7)
			kt("koyu", 0.38, 0.09, 1.4, q * 8.83, 5.0, z)
	kt("siva", 20, 11, 0.6, 0, 5, -18.8)
	kt("ahsap", 3.6, 5.6, 0.3, 0, 2.8, -18.45)
	kt("koyu", 4.4, 6.2, 0.2, 0, 3.1, -18.5)
	kt("siva", 20, 11, 0.6, 0, 5, 18.6)
	kt("koyu", 20, 0.5, 42, 0, 9.4, 0)
	for i in 9:
		kt("ahsap", 19, 0.45, 0.4, 0, 9.0, -16.0 + i * 4.2)
	# zemin ve halı
	kt("siva", 19, 0.1, 30.4, 0, -0.035, -3.4)
	kt("siva", 19, 0.6, 7.0, 0, 0.165, 15.3)
	kt("altin", 19, 0.06, 0.1, 0, 0.44, 11.78)
	for i in 14:
		for x in [-8.0, 8.0]:
			kt("koyu", 1.1, 0.03, 0.9, x, 0.02, -17.0 + i * 2.1)
	kt("hali", 2.7, 0.03, 30.0, 0, 0.03, -3.2)
	kt("hali", 2.7, 0.03, 5.4, 0, 0.48, 14.6)
	kt("altin", 0.09, 0.035, 30.0, -1.25, 0.032, -3.2)
	kt("altin", 0.09, 0.035, 30.0, 1.25, 0.032, -3.2)
	# tahtın arkası
	kt("koyu", 6.4, 7.6, 0.3, 0, 3.8, 18.3)
	kt("hali", 5.2, 6.6, 0.34, 0, 3.7, 18.28)
	kt("altin", 5.3, 0.14, 0.38, 0, 7.0, 18.26)
	yapi_bitir(Color("#cfcac2"), Color("#8f8a88"))
	for i in 5:
		for q in [-1, 1]:
			var d := MeshInstance3D.new()
			d.mesh = load("res://model/e_flama0.res")
			d.material_override = renkli()
			d.transform = Transform3D(Basis(Vector3.UP, -q * PI / 2).scaled(Vector3.ONE * 0.9), Vector3(q * 6.4 - q * 0.62, 7.4, -14.0 + i * 5.2)) if i % 2 == 0 else Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.1), Vector3(q * 4.2, 7.6, 18.0))
			add_child(d)
	duz("e_tug", Vector2(2.2, 15.4), 0.3, 1.7)


# ---------- Kızılova ----------
func gecit_x(z: float) -> float:  # geçidin ortası
	return 6.0 * sin((z + 60) * 0.055) * smoothstep(-30.0, -46.0, z)


func gecit_g(z: float) -> float:  # yarı genişliği
	return 9.2 + 74 * smoothstep(-47.0, -24.0, z)


func gecit_carp(u: RefCounted) -> void:
	if u.z > 89.2:
		u.z = 89.2
	if u.z < -25:
		var x := gecit_x(u.z)
		var g := gecit_g(u.z)
		u.x = clampf(u.x, x - g, x + g)


var boz_m := {}


func bozkir_m(me: Mesh, ot: bool) -> Material:
	if not boz_m.has(me):
		var m := me.surface_get_material(0).duplicate() as BaseMaterial3D
		m.albedo_color = Color("#ffc27a") if ot else (Color("#a8a070") if m.transparency else Color("#e09070"))
		boz_m[me] = m
	return boz_m[me]


func kizilova() -> void:
	# çit: önü açık değil, yalnız kapıdan girilir
	for i in 8:
		for q in [-1, 1]:
			duz("e_cit", Vector2(q * (7.2 + i * 4.1), 44), 0.0)
	for i in 11:
		for q in [-1, 1]:
			duz("e_cit", Vector2(q * 38, 46 + i * 4.1), PI / 2)
	kutular = [[-39.0, -5.1, 43.6, 44.4, 2.8], [5.1, 39.0, 43.6, 44.4, 2.8], [-38.4, -37.6, 44.0, 92.0, 2.8], [37.6, 38.4, 44.0, 92.0, 2.8]]
	for x in [-9.0, 9.0]:
		duz("e_kule", Vector2(x, 47.5), PI)
		kutular.append([x - 1.6, x + 1.6, 45.9, 49.1, 7.0])
	# çadırlar
	for q in [[-15, 60, 1.3, 1.0], [-22, 60.5, 0.6, 1.0], [-30, 58, 0.9, 1.0], [-22.5, 74.5, PI, 1.15], [-31, 68, 1.6, 1.0], [-31, 80, 1.9, 1.0], [17, 55, -0.7, 1.0], [25, 57, -1.0, 1.0], [32, 64, -1.5, 1.0], [30, 75, -1.8, 1.0], [-13, 77, 2.6, 0.95]]:
		duz("e_cadir", Vector2(q[0], q[1]), q[2], q[3])
		kutular.append([q[0] - 2.1 * q[3], q[0] + 2.1 * q[3], q[1] - 2.1 * q[3], q[1] + 2.1 * q[3], 2.4])
	duz("e_cadir", Vector2(20, 82), -2.4, 2.3)  # Han'ın otağı
	kutular.append([15.2, 24.8, 77.2, 86.8, 5.0])
	for q in [[13.5, 77.5], [15, 74.8], [18, 73.6], [-6.4, 42.8], [6.4, 42.8], [-4.6, 87.4], [4.6, 87.4]]:
		duz("e_sancak", Vector2(q[0], q[1]), q[0], 1.4)
	duz("e_magkapi", ZINDAN, 0.0)
	duz("e_silahlik", Vector2(5.5, 53), 0.2)
	duz("e_silahlik", Vector2(-9, 66), 1.4)
	for q in [[4.4, 65, 0.3], [5.2, 65.6, 1.0], [-19, 56, 0.4], [13, 66, 0.2], [13.8, 66.7, 0.9], [-26, 71, 0.5], [6, 80, 0.7], [27, 68, 0.1]]:
		koy("Prop_Crate", q[0], yer(q[0], q[1]), q[1], q[2], 0.8)
	koy("Prop_Wagon", 14, yer(14, 50) + 0.7, 51, 0.4)
	koy("Prop_Wagon", -33, yer(-33, 50) + 0.7, 50, 1.3)
	# geçit
	for q in [-7.4, 7.4]:
		duz("e_kule", Vector2(gecit_x(-52) + q, -52), PI)
	for q in [[-6.0, -57.5], [-3.6, -56.8], [5.8, -57.2]]:
		duz("e_kazik", Vector2(gecit_x(-57) + q[0], q[1]), PI)
	duz("e_cadir", Vector2(-15, -31), 0.6)
	duz("e_sancak", Vector2(gecit_x(-50) + 4.8, -50), 0.5, 1.4)
	# bozkır
	var ova := func(q: Vector2) -> bool: return q.y > -28 and q.y < 40 and q.length() < 106
	serp(["DeadTree_1", "DeadTree_3"], 26, func(q): return ova.call(q) and absf(q.x) > 9, 0.6, 1.2)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 46, func(q): return ova.call(q) and absf(q.x) > 13, 0.5, 2.6, 0.3)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 44, func(q): return q.y < -34 and absf(absf(q.x - gecit_x(q.y)) - gecit_g(q.y) - 1.8) < 1.1, 0.7, 1.9, 0.4)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 16, func(q): return q.y > 91 and q.y < 94 and absf(q.x) > 5 and absf(q.x) < 45, 0.9, 2.2, 0.4)
	serp(["Grass_Common_Short", "Grass_Common_Tall", "Grass_Common_Tall"], 2300, func(q): return q.length() < 108 and (q.y > -44 and q.y < 42 or absf(q.x - gecit_x(q.y)) < 9 and q.y < -44 or absf(q.x) > 39 and q.y < 88) and yol(q.x, q.y) < 0.45, 0.3, 0.65)

const ZINDAN := Vector2(0, 90.2)


# ---------- Ulukaya ----------
func engel_ekle(ad: String, p: Vector2, s := 1.0) -> void:
	var r: float = {e_cadir = 2.7, e_kule = 1.9, e_kuyu = 1.2, e_tezgah = 1.5, e_kafes = 1.7, e_koc = 2.6}.get(ad, 0.0) * s
	if r > 0:
		engel.append(Vector3(p.x, p.y, r))


func gorunur(a: Vector3, b: Vector3) -> bool:  # a'dan b'ye bakış açık mı
	for i in 7:
		var q := a.lerp(b, i / 7.0)
		if q.y < yer(q.x, q.z) + 0.3 or duvarda(q):
			return false
		for e: Vector3 in engel:
			if Vector2(q.x - e.x, q.z - e.y).length() < e.z:
				return false
	for k in 3:
		for j in 3:
			for g: Vector2 in agac.get(Vector2i(floori(a.x / 4) + k - 1, floori(a.z / 4) + j - 1), []):
				if g.distance_to(Vector2(a.x, a.z)) < 0.9:
					return false
	return true


func duvarda(p: Vector3) -> bool:
	var y0 := yer(0, 34)
	for q in kutular:
		if p.x > q[0] and p.x < q[1] and p.z > q[2] and p.z < q[3] and p.y < y0 + q[4]:
			return true
	return not acik and harita == "ulukaya" and absf(p.x) < 3 and absf(p.z - 34.5) < 0.6 and p.y < y0 + 5


func kutu_carp(u: RefCounted, p: float) -> void:
	if harita == "kizilova" and u.z < 38 or harita == "payitaht" and u.z < -6:
		return
	if harita == "payitaht" and u.z > 2:  # cadde
		u.x = clampf(u.x, -7.4, 7.4) if u.z < 59 else clampf(u.x, -22, 22)
		u.z = minf(u.z, 71.5)
	for q in kutular if acik or harita != "ulukaya" else kutular + [[-3.0, 3.0, 33.9, 35.1, 5.0]] if harita == "ulukaya" else kutular:
		if u.x > q[0] - p and u.x < q[1] + p and u.z > q[2] - p and u.z < q[3] + p:
			var s := [u.x - q[0] + p, q[1] + p - u.x, u.z - q[2] + p, q[3] + p - u.z]
			var m: float = s.min()
			match s.find(m):
				0: u.x -= m
				1: u.x += m
				2: u.z -= m
				3: u.z += m


func kapi_yol(ax: float, az: float, x: float, z: float) -> Vector2:
	var a := az < 34.5
	if a == (z < 34.5) or absf(ax) > 42:
		return Vector2(x, z)
	if absf(ax) < 2.2:
		return Vector2(ax * 0.4, 41 if a else 28)
	return Vector2(0, 30.5 if a else 38.5)


func kamera_engel(b: Vector3, p: Vector3) -> Vector3:  # kamera duvarın içine girmesin
	if kutular.is_empty() and evler.is_empty():
		return p
	for i in range(3, 15):
		var q := b.lerp(p, i / 14.0)
		var en := kutular.size() > 0 and duvarda(q)
		if not en:
			for e in evler:
				if Vector2(q.x, q.z).distance_to(e) < 4.1 and q.y < yer(e.x, e.y) + 5.0:
					en = true
					break
		if en:
			return b.lerp(p, (i - 1.2) / 14.0)
	return p


func kapi_ac(v: bool) -> void:
	acik = v
	kapi.visible = not v
	kapi.rotation = Vector3.ZERO


func kapi_salla(n: int) -> void:
	kapi.rotation.x = 0.03 * n
	var t0 := create_tween()
	t0.tween_property(kapi, "rotation:x", 0.012 * n, 0.25)


func kapi_kir() -> void:
	acik = true
	var t0 := create_tween()
	t0.tween_property(kapi, "rotation:x", PI / 2 - 0.03, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func burc_tugu() -> void:
	var d := MeshInstance3D.new()
	d.mesh = load("res://model/e_tug0.res")
	d.material_override = renkli()
	d.transform = Transform3D(Basis.from_scale(Vector3.ONE * 3.4), Vector3(0, yer(0, 74) + 13.2, 70.6))
	add_child(d)


func tas_m(ad: String, renk: Color, olcu: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	for k in P:
		for q in P[k]:
			var me: Mesh = q[0]
			for i in me.get_surface_count():
				var b := me.surface_get_material(i) as BaseMaterial3D
				if b and b.resource_name == ad:
					m.albedo_texture = b.albedo_texture
					m.normal_enabled = b.normal_enabled
					m.normal_texture = b.normal_texture
	m.albedo_color = renk
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * olcu
	m.roughness = 0.95
	return m


func ulukaya() -> void:
	var y0 := yer(0, 34)
	kutular = [[-28.0, -3.0, 33.0, 36.0, 6.2], [3.0, 28.0, 33.0, 36.0, 6.2], [-28.6, -25.4, 33.0, 80.0, 6.2], [25.4, 28.6, 33.0, 80.0, 6.2], [-28.0, 28.0, 77.4, 80.6, 6.2], [-6.8, 6.8, 69.8, 78.2, 13.0]]
	var tas := tas_m("MI_UnevenBrick", Color("#b4aca2"), 0.34)
	var koyu := tas_m("MI_RockTrim", Color("#8c857e"), 0.3)
	var kiremit := tas_m("MI_RoundTiles", Color("#a8604a"), 0.4)
	var ahsap := tas_m("MI_WoodTrim", Color("#8a6a50"), 0.5)
	var s := {}
	for k in ["tas", "koyu", "kiremit", "ahsap", "bosluk"]:
		s[k] = SurfaceTool.new()
	var kt := func(k: String, w: float, h: float, d: float, x: float, y: float, z: float, a := 0.0):
		var b := BoxMesh.new()
		b.size = Vector3(w, h, d)
		s[k].append_from(b, 0, Transform3D(Basis(Vector3.UP, a), Vector3(x, y0 + y, z)))
	var sl := func(k: String, r0: float, r1: float, h: float, x: float, y: float, z: float, n := 20):
		var b := CylinderMesh.new()
		b.top_radius = r0
		b.bottom_radius = r1
		b.height = h
		b.radial_segments = n
		b.rings = 1
		s[k].append_from(b, 0, Transform3D(Basis.IDENTITY, Vector3(x, y0 + y + h / 2, z)))
	# sur: gövde, yürüyüş yolu, mazgallar. d: dış yüz yönü
	var sur := func(x0: float, z0: float, x1: float, z1: float, d: Vector2):
		var o := Vector2(x0 + x1, z0 + z1) / 2
		var u := Vector2(x0, z0).distance_to(Vector2(x1, z1))
		var a := atan2(-(z1 - z0), x1 - x0)
		kt.call("tas", u, 9.0, 2.5, o.x, 1.5, o.y, a)
		kt.call("koyu", u, 1.4, 3.1, o.x, -0.5, o.y, a)
		kt.call("koyu", u, 0.3, 3.0, o.x, 5.95, o.y, a)
		var y := (Vector2(x1, z1) - Vector2(x0, z0)).normalized()
		kt.call("tas", u, 0.7, 0.45, o.x + d.x * 1.25, 6.4, o.y + d.y * 1.25, a)
		var n := int(u / 1.7)
		for i in n:
			var q := Vector2(x0, z0) + y * (i + 0.5) * u / n + d * 1.25
			kt.call("tas", 0.95, 0.85, 0.45, q.x, 7.1, q.y, a)
	sur.call(-27, 34.5, -4, 34.5, Vector2(0, -1))
	sur.call(4, 34.5, 27, 34.5, Vector2(0, -1))
	sur.call(-27, 79, 27, 79, Vector2(0, 1))
	sur.call(-27, 34.5, -27, 79, Vector2(-1, 0))
	sur.call(27, 34.5, 27, 79, Vector2(1, 0))
	var kule := func(x: float, z: float, r: float, h: float, cati: bool):
		sl.call("tas", r, r * 1.12, h + 3, x, -3, z)
		sl.call("koyu", r * 1.22, r * 1.02, 0.8, x, h - 0.4, z)
		var n := int(r * 3.4)
		for i in n:
			var a := i * TAU / n
			kt.call("tas", 0.8, 0.9, 0.4, x + sin(a) * r * 1.08, h + 0.8, z + cos(a) * r * 1.08, a)
		if cati:
			sl.call("tas", r * 0.8, r * 0.8, 1.4, x, h + 0.2, z)
			sl.call("kiremit", 0.0, r * 1.25, r * 1.5, x, h + 1.6, z)
	for x in [-5.1, 5.1]:
		kule.call(x, 34.0, 2.1, 9.0, true)
	for x in [-27.0, 27.0]:
		for z in [34.5, 79.0]:
			kule.call(x, z, 3.0, 9.6, true)
	for z in [57.0]:
		kule.call(27.0, z, 2.2, 8.0, false)
	# kapı üstü
	kt.call("tas", 7.0, 2.9, 2.7, 0, 6.35, 34.5)
	kt.call("koyu", 7.0, 0.35, 3.1, 0, 4.95, 34.5)
	for i in 4:
		kt.call("tas", 0.9, 0.85, 0.45, -2.6 + i * 1.75, 8.2, 33.3)
	# iç kale
	kt.call("tas", 13.0, 17.0, 8.0, 0, 5.0, 74)
	kt.call("koyu", 13.8, 1.6, 8.8, 0, 0.2, 74)
	kt.call("koyu", 13.7, 0.5, 8.7, 0, 9.0, 74)
	kt.call("koyu", 13.9, 0.6, 8.9, 0, 13.3, 74)
	for i in 8:
		kt.call("tas", 1.0, 0.95, 0.5, -5.95 + i * 1.7, 14.0, 69.75)
		kt.call("tas", 1.0, 0.95, 0.5, -5.95 + i * 1.7, 14.0, 78.25)
	for x in [-6.5, 6.5]:
		for z in [70.0, 78.0]:
			kule.call(x, z, 1.35, 15.4, true)
	kt.call("bosluk", 2.7, 3.7, 0.2, 0, 1.85, 69.93)
	kt.call("ahsap", 2.3, 3.4, 0.2, 0, 1.7, 69.85)
	kt.call("koyu", 3.3, 0.45, 0.6, 0, 3.75, 69.8)
	for x in [-4.0, 0.0, 4.0]:
		for y in [6.6, 10.8]:
			kt.call("koyu", 1.3, 2.0, 0.2, x, y, 69.95)
			kt.call("bosluk", 0.8, 1.5, 0.3, x, y, 69.93)
	# ahır ve iskele
	for i in 5:
		kt.call("ahsap", 0.22, 2.6, 0.22, 21.4, 1.3, 43.0 + i * 3.2)
		kt.call("ahsap", 0.22, 3.2, 0.22, 24.8, 1.6, 43.0 + i * 3.2)
	kt.call("ahsap", 4.4, 0.16, 14.4, 23.0, 3.0, 49.4)
	var isik_m := StandardMaterial3D.new()
	isik_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	isik_m.albedo_color = Color("#1c120c")
	var ml := {tas = tas, koyu = koyu, kiremit = kiremit, ahsap = ahsap, bosluk = isik_m}
	for k in s:
		var d := MeshInstance3D.new()
		d.mesh = s[k].commit()
		d.material_override = ml[k]
		add_child(d)
	# kapı kanatları: alttan menteşeli ki devrilebilsin
	kapi = Node3D.new()
	kapi.position = Vector3(0, y0, 34.5)
	add_child(kapi)
	for i in 6:
		var b := BoxMesh.new()
		b.size = Vector3(0.98, 4.9, 0.3)
		var d := MeshInstance3D.new()
		d.mesh = b
		d.material_override = ahsap
		d.position = Vector3(-2.5 + i, 2.45, 0)
		kapi.add_child(d)
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color("#3c3e46")
	dm.metallic = 0.7
	dm.roughness = 0.5
	for q in [[6.0, 0.3, 0.9], [6.0, 0.3, 2.5], [6.0, 0.3, 4.1], [0.16, 4.9, 2.45]]:
		var b := BoxMesh.new()
		b.size = Vector3(q[0], q[1], 0.42)
		var d := MeshInstance3D.new()
		d.mesh = b
		d.material_override = dm
		d.position = Vector3(0, q[2], 0)
		kapi.add_child(d)
	# avlu
	ev(-19, 46, PI / 2)
	ev(-18.5, 66, PI / 2, 2)
	for q in [[9, 44, 0.3], [10.2, 44.6, 1.1], [9.4, 45.4, 0.6], [22.6, 45, 0.2], [22.8, 52, 0.8], [-10, 39, 0.4], [15, 71, 0.5], [16, 71.6, 1.2]]:
		koy("Prop_Crate", q[0], yer(q[0], q[1]), q[1], q[2], 0.8)
	koy("Prop_Wagon", 13, yer(13, 66), 66, 0.6)
	duz("e_kuyu", Vector2(8, 58), 0.3)
	duz("e_silahlik", Vector2(-9, 41.5), 0.0)
	for x in [-9.5, 9.5]:
		duz("e_sancak", Vector2(x, 31.6), 0.0, 1.5)
	# bizim ordugâh
	for q in [[-15, -34, 0.6], [15, -35, -0.6], [-9, -44, 0.2], [9, -45, -0.2], [21, -26, -1.2], [-21, -25, 1.2]]:
		duz("e_cadir", Vector2(q[0], q[1]), q[2])
	var bos := func(q: Vector2) -> bool: return q.length() < 104 and not (absf(q.x) < 34 and q.y > 6 and q.y < 88) and not (absf(q.x) < 26 and q.y > -56 and q.y < 30) and not (absf(q.y - 17) < 9 and absf(q.x) < 50) and Vector2(q.x + 46, q.y - 57).length() > 9
	serp(["Pine_1", "Pine_3", "Pine_1", "CommonTree_1"], 210, bos, 0.9, 1.7)
	serp(["DeadTree_1", "DeadTree_3"], 10, func(q): return absf(q.x) > 16 and absf(q.x) < 46 and q.y > -20 and q.y < 28, 0.7, 1.0)
	serp(["Rock_Medium_1", "Rock_Medium_2"], 60, func(q): return not (absf(q.x) < 30 and q.y > 8) and absf(q.x) > 8, 0.4, 1.8)
	# kalenin dibindeki büyük kayalar
	for i in 34:
		var a := i / 34.0
		var q: Vector2 = [Vector2(-31, 36 + a * 4 * 46), Vector2(31, 36 + (a - 0.25) * 4 * 46), Vector2(-28 + (a - 0.5) * 2 * 56, 84)][0 if a < 0.25 else (1 if a < 0.5 else 2)]
		if q.distance_to(Vector2(-31, 57)) < 4:
			continue
		koy(["Rock_Medium_1", "Rock_Medium_2"][i % 2], q.x + zar.randf_range(-1, 1), yer(q.x, q.y) - 0.6, q.y, i * 1.7, zar.randf_range(1.2, 2.6))
	serp(["Grass_Common_Short", "Grass_Common_Tall"], 900, func(q): return yol(q.x, q.y) < 0.35 and not (absf(q.x) < 30 and q.y > 30 and q.y < 82) and q.length() < 90, 0.28, 0.55)


# ufukta iki sıra dağ
func daglar() -> void:
	dag_m = ShaderMaterial.new()
	dag_m.shader = load("res://dag.gdshader")
	var gur := FastNoiseLite.new()
	gur.seed = 21
	gur.fractal_octaves = 5
	gur.frequency = 0.9
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var no := 0
	for k in 2:
		var r: float = [300.0, 235.0][k]
		var n := 520
		for i in n + 1:
			var a := i * TAU / n
			var d := Vector2(sin(a), cos(a))
			var h: float = 24 + 62 * absf(gur.get_noise_2d(d.x * 2.6 + k * 9, d.y * 2.6)) + 9 * gur.get_noise_2d(d.x * 8, d.y * 8 + k * 5) + 2.5 * gur.get_noise_2d(d.x * 34, d.y * 34) + (34.0 * maxf(0, cos(a)) if harita == "ulukaya" else 12.0 * maxf(0, cos(a - 0.5)))
			h *= [1.25, 0.72][k]
			for j in 2:
				st.set_uv(Vector2(k, j))
				st.set_uv2(Vector2(a * 40, h))
				st.add_vertex(Vector3(d.x * r, h if j else -20.0, d.y * r))
			if i:
				for t0 in [no - 2, no - 1, no, no, no - 1, no + 1]:
					st.add_index(t0)
			no += 2
	var d := MeshInstance3D.new()
	d.mesh = st.commit()
	d.material_override = dag_m
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.ignore_occlusion_culling = true
	add_child(d)


func duz(ad: String, p: Vector2, a: float, s := 1.0) -> void:
	var d := MeshInstance3D.new()
	d.mesh = load("res://model/%s0.res" % ad)
	d.material_override = renkli()
	d.transform = Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * s), Vector3(p.x, yer(p.x, p.y), p.y))
	engel_ekle(ad, p, s)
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
	var bir := {}  # malzeme + 60 m kare -> SurfaceTool
	var ser := {}
	for n in koyulan:
		if not P.has(n):
			push_warning("parça yok: " + n)
			continue
		if not DOGA.any(func(w): return n.contains(w)):
			for q in P[n]:
				var me: Mesh = karli(q[0]) if hal.get("kis", false) else q[0]
				for i in me.get_surface_count():
					var m: Material = me.surface_get_material(i)
					var az := ma_anahtar(m)
					ser[az] = m
					for x: Transform3D in koyulan[n]:
						var k := [az, floori(x.origin.x / 60), floori(x.origin.z / 60)]
						if not bir.has(k):
							bir[k] = SurfaceTool.new()
						bir[k].append_from(me, i, x * q[1])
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
				mm.mesh = karli(q[0]) if hal.get("kis", false) else q[0]
				mm.instance_count = bol[k].size()
				var o := Vector3(k.x * 40 + 20, 0, k.y * 40 + 20)
				for i in bol[k].size():
					var x: Transform3D = bol[k][i]
					mm.set_instance_transform(i, Transform3D(x.basis, x.origin - o) * q[1])
				var d := MultiMeshInstance3D.new()
				d.multimesh = mm
				d.position = o
				if harita == "kizilova" and not n.begins_with("Prop"):
					d.material_override = bozkir_m(mm.mesh, kucuk)
				d.lod_bias = 0.55
				if kucuk:
					d.visibility_range_end = 62
				elif harita == "meydan":
					d.visibility_range_end = 125
				d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if kucuk else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				add_child(d)
	for k in bir:
		var d := MeshInstance3D.new()
		d.mesh = bir[k].commit()
		d.material_override = ser[k[0]]
		add_child(d)


const DOGA := ["Tree", "Pine", "Grass", "Fern", "Bush", "Flower", "Rock", "Clover", "Plant", "Mushroom"]


func ma_anahtar(m: Material) -> String:  # görünüşü aynı olan malzeme tek sayılır
	if m is ShaderMaterial:
		return "k%s%s%s%s" % [m.get_shader_parameter("doku"), m.get_shader_parameter("renk"), m.get_shader_parameter("esik"), m.get_shader_parameter("bol")]
	if m is BaseMaterial3D:
		return "%s%s%s%s%s%s" % [m.albedo_texture, m.albedo_color, m.normal_texture, m.transparency, m.roughness, m.metallic]
	return "yok"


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
	if kutular.size():
		kutu_carp(h, 0.45)
	if harita == "kizilova":
		gecit_carp(h)
	var s: float = {taht = 60.0, payitaht = 106.0, kizilova = 107.0, ulukaya = 92.0, aldag = 107.0, kamp = 66.0, kavakalti = 75.0, meydan = 112.0, magara = 6.2}[harita]
	var r := Vector2(h.x, h.z).length()
	if r > s:
		h.x *= s / r
		h.z *= s / r


func adim(dt: float, _h: RefCounted) -> void:
	t += dt
	if gk:
		var ka: Vector3 = get_parent().cam.global_position
		gk.position = Vector3(ka.x, 0, ka.z)
		kub_m.set_shader_parameter("flas", flas)
		if not get_parent().kmt.acik:
			var on := Vector2(sin(get_parent().cy), cos(get_parent().cy)) * 12.0
			cim_m.set_shader_parameter("orta", Vector2(_h.x, _h.z) + on)
	if kar:
		kar.position = Vector3(_h.x, yer(_h.x, _h.z) + 8, _h.z) + Vector3(sin(get_parent().cy), 0, cos(get_parent().cy)) * 5
	ates.light_energy = taban * (1 + 0.14 * sin(t * 13) + 0.1 * sin(t * 23))
	sim_t -= dt
	if sim_t < 0:
		sim_t = 9 + randf() * 11
		simsek()
	if flas > 0:
		flas = maxf(0, flas - dt * 2.4)
		var f := flas * (0.4 if randf() < 0.25 else 1.0)
		env.ambient_light_energy = taban_isik * (1 + 3.2 * f)
