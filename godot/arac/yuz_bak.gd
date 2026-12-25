extends SceneTree
# Yüzlere yakından bakar
var a; var n := 0; var i := 0
const T := ["tilbe", "elcin", "demir", "yamac", "nine", "bey", "aybike", "kilicli", "vezir", "dusman", "koylu", "alagun"]
func _initialize() -> void:
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	if n == 3:
		a.kart_kapat(); a.hik.basla(12); a.hik.kapat(); a.hik.perde.modulate.a = 0; a.dunya.ortam("gun"); a.kok.visible = false; a.set_process(false)
	if n < 4: return false
	if i >= 3: return true
	var o = a.ordu; o.l.clear(); o.bl.clear(); a.h.x = 60; a.h.z = 0; o.at_var = false
	for k in 4:
		var u = o.kisi(0, T[i * 4 + k], 0, 0.78 - k * 0.52, -20, PI + 0.25)
		u.kl = "Idle_Loop"; u.s = 0.6 * k; u.boy = 1.0
	a.cam.fov = 22
	a.cam.look_at_from_position(Vector3(0, 1.66, -22.9), Vector3(0, 1.6, -20))
	o.ciz(Vector3(0, 1.6, -24.0), 0.0, 0.03)
	if n % 3 == 0: root.get_texture().get_image().save_png("res://../k%d.png" % i); i += 1
	return false
