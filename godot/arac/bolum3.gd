extends SceneTree
# Serbest dünyayı görev sırasıyla oynar (kahraman güçlendirilmiş)
var a
var hk
var d
var k := 0
var son := ""
var gorunen := {}
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func yaz(m): if m != son: son = m; print("%6.1f sn  %s" % [k / 30.0, m])
func git(p: Vector2):
	var v := p - Vector2(a.h.x, a.h.z); a.cy = atan2(v.x, v.y); a.git = Vector2(0, 1)
func _process(_d) -> bool:
	k += 1; hk = a.hik; d = hk.d3
	if k == 5: a.kart_kapat(); hk.yaz({serbest = 0, halk = 1, at = true, sargi = 1}); hk.basla(20)
	if k < 8: return false
	if a.bitti: print("ÖLDÜ ", d.D); return true
	if k > 30 * 1500 or d.D.g == 5 and d.hazirlik().all(func(q): return q[1]): print("SON ", d.D, " birlikler ", a.ordu.bl.filter(func(b): return b.tak == 0 and b.sag).map(func(b): return [b.ad, b.tip, b.sag])); return true
	a.kG = 2.5; a.zG = 0.25
	if hk.don:
		if hk.kon.visible and k % 6 == 0:
			if hk.kl.is_empty() and hk.ks != null:
				var i := 0
				if hk.kon_ad.text == "Er meydanı" and (d.er_say() >= d.rutbe()[2] or d.D.altin < 30): i = 3
				if hk.kon_ad.text == "Ayça Nine" and hk.ks.size() > 1 and d.D.altin < 10: i = 1
				if hk.kon_ad.text == "Koca Demir": i = hk.ks.size() - 1
				var s = hk.ks[i]; hk.ks = null; hk.kon.visible = false; hk.don = false; s[1].call()
			else: hk.ile()
		return false
	yaz("%s | altın %d nam %d asker %d gün %d" % [hk.gorev.left(46), d.D.altin / 20 * 20, d.D.nam / 10 * 10, d.er_say(), d.D.gun])
	a.git = Vector2.ZERO
	var p := Vector2(a.h.x, a.h.z)
	if hk.etk_yakin() and (hk.etk.ad != "Asker tut" or d.er_say() < d.rutbe()[2] and d.D.altin >= 30) and hk.etk.ad != "Demirci" and (hk.etk.ad != "Konuş" or hk.hed is Vector2 and hk.hed == d.NINE):
		hk.etk_yap(); return false
	var e = null; var m := 1e9
	for u in a.ordu.l:
		if u.tak and u.olu == 0:
			var q := p.distance_to(Vector2(u.x, u.z))
			if q < m and (not u.nobet or q < 16): m = q; e = u
	if e and m < 34:
		git(Vector2(e.x, e.z))
		if m < 2.2: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and k % 8 == 0: a.vurus()
		return false
	var g = hk.hedp()
	if g == null:
		for q in d.cete: for u in d.canli(q): g = Vector2(u.x, u.z)
	if g != null:
		for q in 3: if g.distance_to(d.HAZ[q].p) < 8: g = d.HAZ[q].p
		git(g)
	return false
