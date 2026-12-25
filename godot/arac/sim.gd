extends SceneTree
var n := 0
var a
func _initialize() -> void: a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	if n < 3: return false
	for i in 8:
		var w: int = [40, 60, 100, 100][i % 4]
		if a.kart == null: a.menu()
		a.secilen = w; a.savas(); a.git = Vector2.ZERO; a.kmt.emir("saldir"); var t := 0.0; var us := Time.get_ticks_usec(); var k := 0
		while not a.bitti and t < 400:
			if a.ordu.h.can > 0 and i < 4:
				var e = null; var m := 1e9
				for u in a.ordu.l:
					if u.tak and u.olu == 0:
						var d = Vector2(u.x - a.h.x, u.z - a.h.z).length()
						if d < m: m = d; e = u
				if e:
					a.cy = atan2(e.x - a.h.x, e.z - a.h.z); a.git = Vector2(0, 1 if m > 1.6 else 0)
					if m < 2.2: a.h.a = a.cy; if a.vt <= 0 and randf() < 0.1: a.vurus()
			a._process(0.033); t += 0.033; k += 1
		print("dovusen " if i < 4 else "seyreden ", w, " asker: sure ", int(t), " mavi ", a.ordu.mavi, " kizil ", a.ordu.kizil, " can ", int(a.h.can), " dusurulen ", a.dusen, " hesap ms ", (Time.get_ticks_usec() - us) / 1000.0 / k)
	return true
