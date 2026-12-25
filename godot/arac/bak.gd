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
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	match n:
		5: sahne(64); a.h.z = 13; hk.k7.otur(); git(30)
		8: kaydet("k0"); hk.kon.visible = false; hk.don = false; sahne(62); hk.k7.engel_kur(); a.h.z = 17; for i in 60: a._process(0.03); if i % 14 == 3: a.vurus()
		11: kaydet("k1"); return true
	return false
