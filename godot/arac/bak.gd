extends SceneTree
var n := 0
var a
func _initialize() -> void:
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func kaydet(f): root.get_texture().get_image().save_png("res://../%s.png" % f); print(f, " cizim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ucgen ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func _process(_d) -> bool:
	n += 1
	if n == 4: kaydet("k0"); a.secilen = 100; a.savas()
	if n == 6: kaydet("k1"); for i in 130: a._process(0.03)
	if n == 9:
		a.h.x = 1.0; a.h.z = -38.0
		for i in 25: a._process(0.03)
		a.vurus(); for i in 6: a._process(0.03)
	if n == 11: kaydet("k2"); a.dunya.isik(true); a.cp = 0.5; a.cd = 11.0
	if n == 13: kaydet("k3"); print("mavi ", a.ordu.mavi, " kizil ", a.ordu.kizil, " can ", a.h.can); return true
	return false
