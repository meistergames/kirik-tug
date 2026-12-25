extends SceneTree
# Altıncı bölüm: -- 0 beylik + kazık planı, -- 1 yalnız savaş + pusu planı
var a
var hk
var d
var sec := 0
var k := 0
var son := ""
func _initialize() -> void:
	sec = int(OS.get_cmdline_user_args()[0])
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func yaz(m): if m != son: son = m; print("%6.1f sn  %s" % [k / 30.0, m])
func git(p: Vector2, hiz := 1.0):
	var v := p - Vector2(a.h.x, a.h.z); a.cy = atan2(v.x, v.y); a.git = Vector2(0, hiz)
func _process(_d) -> bool:
	k += 1; hk = a.hik; d = hk.d3
	if k == 5:
		a.kart_kapat()
		if sec: hk.yaz({togrul = "rehin"}); hk.basla(50)
		else:
			d.yukle(); var D = d.D
			D.g = 7 if OS.get_cmdline_user_args().size() < 2 else 9; D.koy = [1, 1, 1] if D.g == 9 else [0, 0, 0]; D.nam = 320; D.altin = 420; D.er = {mizrak = 10, kilic = 8, okcu = 6, atli = 0 if D.g == 7 else 10}; D.kamp = [1, 1, 1]; D.al = [1, 1, 1]; D.haz = [1, 1, 1]; D.soy = [1, 1, 1]; D.kale = 1; D.kilic = 2; D.yay = 1; D.zirh = 2
			hk.cfg.set_value("dunya", "D", D); hk.basla(20)
	if k < 8: return false
	if k > 30 * 1300: print("SÜRE BİTTİ ", hk.as_, " ", hk.gorev, Vector2(a.h.x, a.h.z), " ", d.D if hk.as_ == 20 else hk.k6.kalan().map(func(u): return [u.t, int(u.x), int(u.z), int(u.can)])); return true
	if not hk.acik: print("BİTTİ: plan=", hk.al("plan"), " han=", hk.al("han"), " bitti=", hk.al("bitti"), " g=", d.D.g, " er=", d.D.er, " altın=", d.D.altin); return true
	if a.bitti: print("ÖLDÜ sahne ", hk.as_, " ", hk.gorev, " dost ", d.er_say()); return true
	yaz("%d: %s | asker %d can %d" % [hk.as_, hk.gorev.left(44).split("(")[0].split(" · ")[0], d.er_say() / 4 * 4, int(a.h.can / 50) * 50])
	if hk.don:
		if hk.kon.visible and k % 6 == 0:
			if hk.kl.is_empty() and hk.ks != null:
				var i := mini(sec, hk.ks.size() - 1)
				if hk.kon_ad.text == "Er meydanı":
					i = hk.ks.size() - 1 if d.er_say() >= 36 or d.D.altin < 35 else (3 if d.say("atli") < 8 and d.D.koy[0] else 0)
				if hk.kon_ad.text == "Kadınlar": i = 1
				var s = hk.ks[i]; hk.ks = null; hk.kon.visible = false; hk.don = false; s[1].call()
			else: hk.ile()
		return false
	a.git = Vector2.ZERO; a.kalkan = false
	var p := Vector2(a.h.x, a.h.z)
	if hk.as_ == 20 and d.D.g == 8 and d.D.altin < 60: d.D.altin += 60; print("   (altın eklendi)")
	var e = null; var m := 1e9
	for u in a.ordu.l:
		if u.tak and u.olu == 0 and u.sabit == "":
			var q := p.distance_to(Vector2(u.x, u.z))
			if q < m and (not u.nobet or q < 14): m = q; e = u
	if e and m < (34.0 if hk.as_ == 20 or hk.k6.yaya else (7.0 if a.h.can > 45 else 3.0)):
		git(Vector2(e.x, e.z))
		a.kalkan = a.h.can < 70 and m < 4 and a.vt <= 0 and k % 90 < 45
		if m < 2.2: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and not a.kalkan and k % 12 == 0: a.vurus()
		return false
	var g = hk.hedp()
	if hk.etk_yakin() and g != null and hk.etk.p.distance_to(g) < 1: hk.etk_yap(); return false
	if hk.as_ > 50 and e:
		if e.z < -14 and not hk.k6.yaya:
			for b in a.ordu.bl: if b.tak == 0 and b.emir == "tut" and not (sec and b.tip == 3 and hk.as_ == 51): a.ordu.emir(b, "saldir")
		return false
	if hk.as_ > 50: for b in a.ordu.bl: if b.tak == 0 and b.emir == "saldir": a.ordu.emir(b, "tut")
	if g != null: git(g, 1.0 if p.distance_to(g) > 4 else 0.5)
	return false
