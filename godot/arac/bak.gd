extends SceneTree
var n := 0
var a
func _initialize() -> void:
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f)
func git(k): for i in k: a._process(0.03)
func yan(x, y, z, hy := 1.1):
	a.set_process(false)
	a.cam.position = Vector3(a.h.x + x, a.dunya.yer(a.h.x, a.h.z) + y, a.h.z + z); a.cam.look_at(Vector3(a.h.x, a.dunya.yer(a.h.x, a.h.z) + hy, a.h.z))
	if a.atli: a.binici()
	a.ordu.ciz(a.cam.position, 0, 0.0); a.canlar.visible = false
func _process(_d) -> bool:
	n += 1
	match n:
		4: a.secilen = 40; a.savas(); a.h.z -= 6; a.silah_deg(); a.cy = 0; a.bas(); git(30); yan(2.4, 1.6, 1.0)
		6: kaydet("k0"); a.birak(); git(20); a.silah_deg(); a.kalkan = true; git(14); yan(1.6, 1.6, 2.2)
		8: kaydet("k1"); a.kalkan = false; a.h.x = a.ordu.ax; a.h.z = a.ordu.az; a.binis(); git(20); yan(3.2, 1.9, 1.6, 1.3)
		10: kaydet("k2"); a.silah_deg(); a.cy = a.h.a + 1.4; a.bas(); git(30); yan(4.0, 2.1, 1.2, 1.4)
		12: kaydet("k3"); a.birak(); a.silah_deg(); a.set_process(true); a.git = Vector2(0, 1); a.canlar.visible = true
		50: kaydet("k4"); a.vurus(); git(5); yan(3.2, 2.0, -1.6, 1.3)
		52: kaydet("k5"); return true
	return false
