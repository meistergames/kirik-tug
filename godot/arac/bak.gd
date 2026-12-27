extends SceneTree
# Kliplere önden bakış
var n := 0
var a
const S := ["Walk_Loop", "Tempo_Loop", "Jog_Fwd_Loop", "Yay_Cek", "Yay_Yuru_Loop", "At_Loop", "Diz_Loop", "Boru", "Zafer_Loop", "Kalkan_Yuru_Loop"]
func _process(_d) -> bool:
	n += 1
	if n == 1:
		DirAccess.remove_absolute("user://kayit.cfg")
		a = load("res://ana.tscn").instantiate(); root.add_child(a)
	if n < 6: return false
	a.set_process(false); a.kart_kapat(); a.canlar.visible = false
	var i := (n - 6) / 3
	if i >= S.size(): return true
	a.h.kl = S[i]; a.h.s = 0.6; a.h.don = true; a.h.mix = 1; a.h.bel = 0; a.h.a = 0; a.silah = "yay" if "Yay" in S[i] else "kilic"
	a.cam.position = Vector3(a.h.x + 1.6, a.dunya.yer(a.h.x, a.h.z) + 1.3, a.h.z + 2.2)
	a.cam.look_at(Vector3(a.h.x, a.dunya.yer(a.h.x, a.h.z) + 0.95, a.h.z))
	a.dunya.gunes.light_energy = 2.5
	a.ordu.ciz(a.cam.position, PI, 0.016)
	a.cam.fov = 60
	if (n - 6) % 3 == 2: root.get_texture().get_image().save_png("res://../k%d.png" % i)
	return false
