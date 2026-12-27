extends SceneTree
# Yükleme oyununun görüntüleri: manzara, okçu kareleri, hedef. ok_resim.sh çalıştırır
var n := 0
var a
var vp: SubViewport
var c := Camera3D.new()
var hdf: Node3D
var o: Vector3
var i := 0
const KARE := [["Yay_Cek", 0.02], ["Yay_Cek", 0.12], ["Yay_Cek", 0.22], ["Yay_Cek", 0.32], ["Yay_Cek", 0.42], ["Yay_Cek", 0.52], ["Yay_Cek", 0.61], ["Yay_At", 0.03], ["Yay_At", 0.10], ["Yay_At", 0.28], ["Yay_At", 0.42]]
func kaydet(ad: String) -> void: vp.get_texture().get_image().save_png("res://../ok_%s.png" % ad)
func _process(_d) -> bool:
	n += 1
	if n == 1:
		DirAccess.remove_absolute("user://kayit.cfg")
		a = load("res://ana.tscn").instantiate(); root.add_child(a); return false
	if n == 5:
		a.kart_kapat(); a.hik.basla(30)
		return false
	if n == 9:
		a.set_process(false)
		o = Vector3(a.h.x, 0, a.h.z); o.y = a.dunya.yer(o.x, o.z)
		vp = SubViewport.new(); vp.size = Vector2i(2000, 900); vp.world_3d = root.world_3d; vp.msaa_3d = Viewport.MSAA_8X
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp); vp.add_child(c); c.current = true; c.fov = 50; c.far = 420
		c.position = o + Vector3(-0.85, 1.95, -3.3)
		c.basis = Basis.looking_at(Vector3(0, -0.045, 1), Vector3.UP)
		a.cam.global_position = c.position
		a.ordu.visible = false
		a.dunya.cim_m.set_shader_parameter("orta", Vector2(o.x, o.z + 13))
		a.dunya.cim.multimesh.visible_instance_count = -1
		a.dunya.gk.position = Vector3(c.position.x, 0, c.position.z)
		var l := []
		for z in range(0, 90, 2): l.append(snappedf(a.dunya.yer(o.x, o.z + z) - o.y, 0.01))
		print("YER ", l)
	if n == 13:
		kaydet("man")
		for k in a.dunya.get_children():
			if k is Node3D and not k is Light3D: k.visible = false
		var e: Environment = a.dunya.env
		e.background_mode = Environment.BG_CLEAR_COLOR; e.fog_enabled = false
		vp.transparent_bg = true
		vp.size = Vector2i(1000, 1200)
		a.ordu.visible = true
		c.keep_aspect = Camera3D.KEEP_HEIGHT
		var y := c.position; var u := o + Vector3(0, 1.0, 0) - y
		c.basis = Basis.looking_at(u, Vector3.UP)
		c.fov = 40
		print("OKCU merkez ", u, " açı 40 ")
	if n >= 13 and i < KARE.size():
		if (n - 13) % 4 == 0:
			for u in a.ordu.l: u.x = 9999
			a.silah = "yay"; a.h.a = 0; a.h.bel = 0; a.h.kl = KARE[i][0]; a.h.s = KARE[i][1]; a.h.don = false; a.h.mix = 1; a.ordu.at_var = false; a.tug = false
			a.ordu.ciz(c.position, 0, 0.016)
			for mm in a.ordu.dugum: 
				if mm != a.ordu.kume_y: a.ordu.dugum[mm].visible = false
		if (n - 13) % 4 == 3:
			kaydet("k%02d" % i); i += 1
			if i == KARE.size(): n = 1000
	if n == 1000:
		a.ordu.visible = false
		hdf = Node3D.new(); a.dunya.add_child(hdf); hdf.position = o + Vector3(0, 0, 0)
		var st := StandardMaterial3D.new(); st.albedo_texture = ImageTexture.create_from_image(Image.load_from_file("res://arac/hedef_yuz.png")); st.roughness = 1
		var q := QuadMesh.new(); q.size = Vector2(1.3, 1.3)
		var sm := ShaderMaterial.new(); sm.shader = Shader.new()
		sm.shader.code = "shader_type spatial;render_mode cull_disabled;uniform sampler2D t:source_color,filter_linear_mipmap;void fragment(){vec2 q=UV*2.0-1.0;float r=length(q);if(r>1.0)discard;ALBEDO=texture(t,UV).rgb;NORMAL=normalize(NORMAL+(vec3(q.x,-q.y,0.0))*0.25);ROUGHNESS=1.0;}"
		var im: Image = st.albedo_texture.get_image(); im.generate_mipmaps(); sm.set_shader_parameter("t", ImageTexture.create_from_image(im))
		var y := MeshInstance3D.new(); y.mesh = q; y.material_override = sm; y.position = Vector3(0, 1.3, -0.1); y.rotation = Vector3(0, PI, 0); hdf.add_child(y)
		var sa := StandardMaterial3D.new(); sa.albedo_color = Color("#8a6a3c"); sa.roughness = 1
		for k in 4:
			var t := TorusMesh.new(); t.inner_radius = 0.60; t.outer_radius = 0.68; t.rings = 60
			var d := MeshInstance3D.new(); d.mesh = t; d.material_override = sa; d.position = Vector3(0, 1.3, -0.09 + k * 0.06); d.rotation.x = PI / 2; hdf.add_child(d)
		var ag := StandardMaterial3D.new(); ag.albedo_texture = load("res://model/dunya_Bark_NormalTree.webp"); ag.albedo_color = Color("#b08a68"); ag.uv1_scale = Vector3(1, 3, 1); ag.roughness = 1
		for k in [[-0.62, -0.05, -0.12, 0.12, 2.35], [0.62, -0.05, 0.12, 0.12, 2.35], [0.0, 1.0, 0.0, 0.3, 2.3]]:
			var z := CylinderMesh.new(); z.top_radius = 0.035; z.bottom_radius = 0.052; z.radial_segments = 14
			var p0 := Vector3(k[0], 0, k[1]); var p1 := Vector3(k[2], k[4], k[3])
			z.height = p0.distance_to(p1)
			var d := MeshInstance3D.new(); d.mesh = z; d.material_override = ag
			var yy := (p1 - p0).normalized(); var xx := yy.cross(Vector3.BACK).normalized()
			d.transform = Transform3D(Basis(xx, yy, xx.cross(yy)), (p0 + p1) / 2); hdf.add_child(d)
		for k in 7:  # tepedeki ip sargısı
			var t := TorusMesh.new(); t.inner_radius = 0.07; t.outer_radius = 0.092
			var d := MeshInstance3D.new(); d.mesh = t; d.material_override = sa; d.position = Vector3(0, 2.02 + k * 0.022, 0.13); d.rotation = Vector3(randf_range(-0.12, 0.12), 0, randf_range(-0.12, 0.12)); hdf.add_child(d)
		vp.size = Vector2i(1000, 1200); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.64
		c.position = o + Vector3(0, 1.22, -6); c.basis = Basis.looking_at(Vector3.BACK, Vector3.UP)
	if n == 1005:
		kaydet("hedef"); return true
	return false
