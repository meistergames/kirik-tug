extends SceneTree
# Hareketleri yandan, eşit aralıklı karelerle gösterir
var n := 0
var a
var hk
const L := ["Tempo_Loop", "Hit_Head", "Hit_Knockback", "Kalkan_Vur", "Savus", "Death02", "Death03", "Zafer_Loop"]
var sat := 0
func _initialize() -> void:
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	if n == 3:
		a.kart_kapat(); hk.basla(12); hk.ptw.kill(); hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear(); hk.kapat()
		a.dunya.ortam("gun"); a.kok.visible = false
		a.set_process(false)
	if n < 4: return false
	if sat >= L.size(): return true
	var o = a.ordu
	o.l.clear(); o.bl.clear(); o.ceset.clear(); a.tug = false; o.at_var = false
	a.h.x = 60; a.h.z = 0
	for i in 8:
		var u = o.kisi(0, ["kilicli", "dusman"][i % 2] if sat > 4 else "yamac", 0, 5.2 - i * 1.5, -20, PI / 2 if sat < 3 else PI * 0.8)
		u.kl = L[sat]; u.s = o.KL[L[sat]][2] * i / (8.0 if sat < 3 or sat == 7 else 7.2); u.mix = 1.0
	a.cam.fov = 40
	a.cam.look_at_from_position(Vector3(-0.05, 1.35, -32.0), Vector3(-0.05, 0.95, -20))
	o.ciz(Vector3(0, 1, -31), 0.0, 0.03)
	if n % 3 == 0:
		root.get_texture().get_image().get_region(Rect2i(0, 95, 844, 200)).save_png("res://../k%d.png" % sat)
		sat += 1
	return false
