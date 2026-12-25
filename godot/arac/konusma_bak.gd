extends SceneTree
# Bölümlerin açılış konuşmalarından kareler
var a; var hk; var n := 0; var i := 0
const S := [7, 10, 30, 40, 50, 60]
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1; hk = a.hik
	if n < 4: return false
	if i >= S.size(): return true
	match n % 4:
		0:
			a.kart_kapat(); hk.basla(S[i]); if hk.ptw: hk.ptw.kill()
			hk.isler.clear() if S[i] == 7 else null
			hk.perde.modulate.a = 0; hk.don = false
			for k in 12: a._process(0.04)
			if S[i] == 7: a.h.z = 0.0; hk.tilbe_konus(); hk.ile()
			elif S[i] == 10: hk.b2.konus_nine()
			else:
				for q in hk.isler.duplicate(): hk.isler.erase(q); q[1].call()
			hk.isler.clear(); hk.don = true
			for k in 6: a._process(0.04)
		3: root.get_texture().get_image().save_png("res://../k%d.png" % i); i += 1
	return false
