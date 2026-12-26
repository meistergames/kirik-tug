extends SceneTree
# Kalkan ve yayla geri/yan yürüyüş, beylik sayaçları
var n := 0
var a
var i := -1
const S := [["kilic", 0, -1], ["kilic", 1, 0], ["yay", 0, -1], ["yay", -1, 0], ["kilic", 0, 1], ["yok", 0, 1]]
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	var hk = a.hik
	if n == 5:
		a.kart_kapat(); hk.basla(20)
		hk.d3.D.merge({g = 8, nam = 400, altin = 87, er = {mizrak = 6, kilic = 5, okcu = 3, atli = 0}, koy = [1, 1, 0], kamp = [1,1,1], al=[1,1,1], haz=[1,1,1], soy=[1,1,1], kale = 1, ayb = 1, div = 4, t = 190.0}, true)
		hk.d3.kaydet(); hk.basla(20); hk.ptw.kill(); hk.don = false; hk.perde.modulate.a = 0
	if n < 8: return false
	if (n - 8) % 4 == 0:
		i += 1
		if i >= S.size(): return true
		var q = S[i]
		a.atli = false; a.silah = "yay" if q[0] == "yay" else "kilic"; a.okum = 9; a.cp = 0.1
		a.h.x = 6; a.h.z = 14; a.cy = 0.6; a.h.a = 0.6; a.git = Vector2(q[1], q[2])
		a.kalkan = q[0] == "kilic"; a.geriyor = q[0] == "yay"; a.ger = 0.6
		if i == 5: hk.d3.D.altin += 40
		var x0 := Vector2(a.h.x, a.h.z)
		for k in 40: a._process(0.03)
		var v := Vector2(a.h.x, a.h.z) - x0
		print(q, " gidilen yön ", snappedf(angle_difference(a.cy, atan2(v.x, v.y)), .1), " bacak ", snappedf(angle_difference(a.cy, a.h.a), .1), " gövde ", snappedf(angle_difference(a.cy, a.h.a + a.h.bel), .1), " tempo ", snappedf(a.h.hiz, .1), " ", a.h.kl)
	if (n - 8) % 4 == 2: root.get_texture().get_image().save_png("res://../k%d.png" % i)
	return false
