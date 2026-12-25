extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func sahne(s): a.kart_kapat(); hk.basla(s); hk.perde.modulate.a = 0; hk.don = false; git(12)
func yan(x, y, z, hy):
	a.set_process(false); a.canlar.visible = false
	a.cam.position = Vector3(a.h.x + x, a.dunya.yer(a.h.x, a.h.z) + y, a.h.z + z); a.cam.look_at(Vector3(a.h.x, a.dunya.yer(a.h.x, a.h.z) + hy, a.h.z)); a.ordu.ciz(a.cam.position, atan2(-x, -z), 0.0)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: sahne(1); a.h.x = 0; a.h.z = -29; a.git = Vector2(0, 1); git(16); yan(2.6, 1.0, 0.6, 0.3)
		8: kaydet("k0"); a.canlar.visible = true; a.set_process(true); a.git = Vector2.ZERO; sahne(6); a._process(0.03)
		11: kaydet("k1"); hk.ks[0][1].call(); hk.kon.visible = false; hk.don = false; hk.ks = null; a.h.x = -9; a.h.z = 44.5; git(2); hk.etk_yap(); a.cy = 1.0; a.git = Vector2(0, 1); git(50); a.cy = 2.4; a.git = Vector2(0, 0)
		14: kaydet("k2"); a.atli = false; a.h.yy = 0; a.h.x = -31; a.h.z = -80; a.cy = PI; a.h.a = PI; git(10)
		17: kaydet("k3"); sahne(7); a.git = Vector2(0, 0.8); git(24); a.git = Vector2.ZERO; hk.ile(); a._process(0.03)
		20: kaydet("k4"); hk.til.sabit = "Diz_Loop"; hk.kon.visible = false; git(20)
		23: kaydet("k5"); return true
	return false
