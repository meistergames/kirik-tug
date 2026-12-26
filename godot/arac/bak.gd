extends SceneTree
# Konuşma sırasında kalabalık: hareket ediyor mu, kadrajı dolduruyor mu
var n := 0
var a
var hk
var i := -1
var once := {}
const S := [[31, "Koca Demir"], [44, "Elçin"], [62, "Tilbe"], [64, "Sen"]]
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func git(k): for q in k: a._process(0.03)
func _process(_d) -> bool:
	n += 1
	hk = a.hik
	if n < 4: return false
	match n % 5:
		0:
			i += 1
			if i >= S.size(): return true
			a.kart_kapat(); hk.basla(S[i][0]); if hk.ptw: hk.ptw.kill()
			hk.perde.modulate.a = 0; hk.don = false; hk.isler.clear()
			for b in a.ordu.bl: if b.tak == 0: a.ordu.emir(b, "izle")
			a.git = Vector2(0, 1); git(50); a.git = Vector2.ZERO
			hk.konus([[S[i][1], "Kalabalık dağılsın, sözümüz var."]]); git(40)
			once = {}
			for u in a.ordu.l: once[u] = Vector2(u.x, u.z)
			git(30)
			var oy := 0; var kl := {}
			for u in a.ordu.l:
				if once.has(u) and once[u].distance_to(Vector2(u.x, u.z)) > 0.01: oy += 1
				if u.olu == 0: kl[u.kl] = kl.get(u.kl, 0) + 1
			print("sahne ", S[i][0], " asker ", a.ordu.l.size(), " kıpırdayan ", oy, " ", kl)
		3: root.get_texture().get_image().save_png("res://../k%d.png" % i); hk.kon.visible = false; hk.don = false
	return false
