extends SceneTree
var n := 0
var a
func _initialize() -> void:
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func _process(_d) -> bool:
	n += 1
	match n:
		4: a.secilen = 100; a.savas(); git(20)
		6: kaydet("k0"); a.kmt.ac(true); git(5)
		8:
			kaydet("k1")
			var q = a.cam.unproject_position(Vector3(4, 0, -36)); a.kmt.dokun(q, a.ic(q)); print("emir ", a.ordu.bl.map(func(b): return [b.emir, int(b.hx), int(b.hz)])); git(170)
		10: kaydet("k2"); a.kmt.emir("saldir"); git(90); a.kmt.d = 15; a.kmt.p = 0.5; a.kmt.y = 1.0; git(2)
		12: kaydet("k3"); a.kmt.sec = a.kmt.kendi()[-1]; a.kmt.d = 12; var o = a.ordu.orta(a.kmt.sec); a.kmt.x = o.x; a.kmt.z = o.y; a.kmt.p = 0.3; git(1)
		14: kaydet("k4"); a.kmt.ac(false); git(40)
		16: kaydet("k5"); return true
	return false
