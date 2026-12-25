extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func yer(x, z, y, p := 0.16): a.h.x = x; a.h.z = z; a.cy = y; a.h.a = y; a.cp = p; git(6)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: a.kart_kapat(); hk.yaz({serbest = 0, halk = 1}); hk.basla(20); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; a.dokunmatik = false; git(10); yer(1.0, -15.0, PI)
		8: kaydet("k0"); hk.don = false; a.dokunmatik = true; hk.d3.D.t = 60.0; hk.d3.gok(); for i in 4: hk.d3.er_ekle("mizrak", 0, -10); hk.d3.er_ekle("kilic", 0, -10); hk.d3.er_ekle("okcu", 0, -10)
		9: a.h.x = a.ordu.ax; a.h.z = a.ordu.az; git(1); a.binis(); git(2); a.ordu.ax = -22; a.ordu.az = 20; yer(-22, 20, -1.35); a.git = Vector2(0, 1); git(30); a.cp = 0.3; a.yakin = 1.5
		11: kaydet("k1"); a.git = Vector2.ZERO; for u in a.ordu.l: if u.nobet: u.gor_m = 0.1
		12: a.ordu.ax = -36; a.ordu.az = 25; yer(-36, 25, -1.35); git(20)
		14: kaydet("k2"); a.yakin = 1.0; hk.d3.D.t = 170.0; hk.d3.gok(); a.binis(); yer(-59, -69, -2.4); git(3)
		17: kaydet("k3"); hk.d3.D.t = 110.0; hk.d3.gok(); yer(-82, -10, -2.1)
		20: kaydet("k4"); hk.d3.D.soy = [1, 1, 0]; hk.d3.D.g = 5; hk.d3.harita()
		23: kaydet("k5"); hk.d3.kapat_harita(); hk.don = false; hk.d3.D.t = 20.0; hk.d3.gok(); yer(0, -20, 0); a.kmt.ac(true); git(3)
		26: kaydet("k6"); a.kmt.ac(false); a.menu()
		29: kaydet("k7"); return true
	return false
