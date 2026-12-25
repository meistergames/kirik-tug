extends SceneTree
var n := 0
var a
var hk
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func sahne(s): a.kart_kapat(); hk.basla(s); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear(); git(5)
func muz(ad): a.sesci.cenk_t = 0.0 if ad != "savaş" else a.sesci.cenk_t; a.sesci.sec(); print(ad, " → ", a.sesci.MUZIK.filter(func(q): return a.sesci.hed[q] > 0), a.sesci.ORTAM.filter(func(q): return a.sesci.hed[q] > 0.9), " uğultu ", a.sesci.hed.cenk_ses)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: muz("menü"); kaydet("k0"); sahne(12); muz("köy"); hk.konus([["Koca Demir", "Kafesi açan eli unutmam. Çekicim de mızrağım da senin."]], [["Tamam", func(): pass]]); git(3); a.ordu.kumas_m.set_shader_parameter("agiz", 1.0)
		8: kaydet("k1"); hk.konus([["Tilbe", "Biz beş kişiyiz. Bir şey düşünmemiz lazım."]], [["Tamam", func(): pass]]); git(3); a.ordu.kumas_m.set_shader_parameter("agiz", 0.0)
		11: kaydet("k2"); hk.kon.visible = false; hk.don = false; sahne(41); muz("gizli"); sahne(51); hk.k6.dusman([[3, 9, -4.0]], -8); a.atli = true; a.ordu.ax = 0; a.ordu.az = -40; a.h.z = -40; a.git = Vector2(0, 1); git(34); muz("savaş"); a.vurus(); git(6)
		14: kaydet("k3"); git(14); a.vurus(); git(5)
		17: kaydet("k4"); a.git = Vector2.ZERO; a.at_birak(); sahne(64); muz("cülus"); hk.basla(20); hk.d3.D.g = 3; muz("serbest"); hk.k7.kur(63)
		20: git(4); a.h.z = 10; a.cy = 0; git(2); kaydet("k5"); return true
	return false
