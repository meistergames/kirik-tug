extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func sahne(s): a.kart_kapat(); hk.basla(s); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; git(10)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: sahne(30)
		8: kaydet("k0"); sahne(31); hk.k4.kz = 14.0; hk.k4.dalga = 2; a.h.x = 5; a.h.z = 6; a.cy = -0.15; git(20)
		11: kaydet("k1"); a.kmt.ac(true); a.kmt.x = 0; a.kmt.z = 22; a.kmt.d = 38; a.kmt.p = 0.55; git(3)
		14: kaydet("k2"); a.kmt.ac(false); sahne(32); a.h.x = -21; a.h.z = 52; hk.k4.ic = true; a.cy = 1.9; git(6)
		17: kaydet("k3"); sahne(33); a.h.x = 1; a.h.z = 39; git(40); a.cp = 0.02
		20: kaydet("k4"); sahne(34); a.h.z = 59; hk.k4.bekle = false; hk.k4.duello = true; hk.boss = hk.k4.al; hk.k4.al.sabit = ""; hk.k4.al.b.emir = "saldir"; git(35)
		23: kaydet("k5"); hk.k4.burc(); git(4)
		26: kaydet("k6"); hk.yaz({n = 20}); a.kart_kapat(); hk.basla(20); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; a.h.x = 0; a.h.z = 40; a.cy = 0.4; a.cp = 0.02; git(8)
		29: kaydet("k7"); return true
	return false
