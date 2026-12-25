extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func ac(): hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false
func sahne(s): a.kart_kapat(); hk.basla(s); ac(); git(10)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: hk.yaz({at = true, halk = 1, sargi = 1}); sahne(10); a.h.x = 1.0; a.h.z = -11; a.atli = false; a.h.yy = 0; git(4)
		8: kaydet("k0"); sahne(11); a.h.x = -1.0; a.h.z = -13; a.cy = 0.15; git(4)
		11: kaydet("k1"); a.h.x = 5.0; a.h.z = 1.5; a.cy = 0.45; git(3)
		14: kaydet("k2"); sahne(12); git(20); a._process(0.01)
		17: kaydet("k3"); hk.kon.visible = false; hk.ks = null; hk.kl = []; sahne(13); hk.b2.dalga = 1; hk.b2.ara = 0; a.h.z = 14; git(150); a.cp = 0.25
		20: kaydet("k4"); hk.b2.dalga = 2; for u in hk.b2.kalan(): u.kacti = true
		21: hk.b2.nefes = true; hk.b2.ara = 0; git(130)
		23: kaydet("k5"); hk.b2.tug_dik(); a.h.x = 1; a.h.z = -8; a.cy = 0; git(5)
		26: kaydet("k6"); a.menu("Aldağ düşmedi", "Dört yoldaşın ve bir köyün var."); ac()
		29: kaydet("k7"); return true
	return false
