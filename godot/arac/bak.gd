extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func ac(): hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear()
func sahne(s): a.kart_kapat(); hk.basla(s); ac(); git(6)
func veri(g, k):
	hk.d3.yukle(); var D = hk.d3.D
	D.g = g; D.nam = 320; D.altin = 250; D.er = {mizrak = 10, kilic = 8, okcu = 8, atli = 8 if k[0] else 0}; D.kamp = [1, 1, 1]; D.al = [1, 1, 1]; D.haz = [1, 1, 1]; D.soy = [1, 1, 1]; D.kale = 1; D.koy = k
	hk.cfg.set_value("dunya", "D", D)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		3: veri(7, [0, 0, 0]); sahne(20); a.cy = 0.2; git(4)
		6: kaydet("k0"); veri(8, [1, 1, 0]); hk.d3.D.yer = [-50.0, 29.0]; hk.cfg.set_value("dunya", "D", hk.d3.D); sahne(20); a.cy = -0.3; git(4)
		9: kaydet("k1"); a.h.x = 18; a.h.z = 74; a.cy = 0.0; hk.k6.duello_bas(); git(30)
		12: kaydet("k2"); hk.k6.duello = false; hk.boss = null; hk.d3.harita()
		15: kaydet("k3"); hk.d3.kapat_harita(); sahne(52); hk.k6.han_cik(); hk.k6.attan_dus()
		45: hk.ptw.kill(); hk.perde.modulate.a = 0; hk.kon.visible = false; hk.don = false; hk.kl = []; git(6)
		48: kaydet("k4"); return true
	return false
