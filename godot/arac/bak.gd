extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func sahne(s): a.kart_kapat(); hk.basla(s); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear(); git(6)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		3: kaydet("k0")
		5: sahne(40); a.h.z = -72; a.h.x = a.dunya.gecit_x(-72); git(8)
		8: kaydet("k1"); sahne(41)
		11: kaydet("k2"); hk.k5.sordu = true; a.h.x = -4; a.h.z = 52; a.cy = 0.1; git(5)
		14: kaydet("k3"); a.h.x = 2; a.h.z = 78; git(4)
		17: kaydet("k4"); sahne(42)
		20: kaydet("k5"); sahne(43); a.git = Vector2(0, 1); a.cy = PI; git(70)
		23: kaydet("k6"); sahne(44); hk.k5.dalga = 2; hk.k5.dalga_cik(); hk.k5.nefes = false; git(60)
		26: kaydet("k7"); hk.k5.han_gel(); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear(); git(4)
		29: kaydet("k8"); a.h.x = 0; a.h.z = 0; a.cy = 2.6; git(3)
		32: kaydet("k9"); return true
	return false
