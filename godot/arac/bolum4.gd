extends SceneTree
# Kuşatmayı oynar: -- 0 koçbaşı, -- 1 gece
var a
var hk
var sec := 0
var k := 0
var son := ""
func _initialize() -> void:
	sec = int(OS.get_cmdline_user_args()[0])
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func yaz(m): if m != son: son = m; print("%5.1f sn  %s" % [k / 30.0, m])
func git(p: Vector2, hiz := 1.0):
	if a.dunya.harita == "ulukaya": p = a.dunya.kapi_yol(a.h.x, a.h.z, p.x, p.y) if hk.as_ >= 33 else p
	var v := p - Vector2(a.h.x, a.h.z); a.cy = atan2(v.x, v.y); a.git = Vector2(0, hiz)
func _process(_d) -> bool:
	k += 1; hk = a.hik
	if k == 5: a.kart_kapat(); hk.basla(30)
	if k < 8: return false
	if k > 30 * 1300: print("SÜRE BİTTİ ", hk.as_, " ", hk.gorev, Vector2(a.h.x, a.h.z), " kz ", hk.k4.kz, hk.k4.kalan().map(func(u): return [u.t, int(u.x), int(u.z), int(u.can)])); return true
	if not hk.acik: print("BİTTİ: yol=", hk.al("yol"), " alg=", hk.al("alg"), " bitti=", hk.al("bitti")); return true
	if a.bitti: print("ÖLDÜ sahne ", hk.as_, " dost ", a.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0).size()); return true
	yaz("sahne %d: %s can %d dost %d" % [hk.as_, hk.gorev.left(30).split('%')[0], int(a.h.can / 25) * 25, a.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0 and u.ad != "köylü").size()])
	if hk.don:
		if hk.kon.visible and k % 6 == 0:
			if hk.kl.is_empty() and hk.ks != null:
				var s = hk.ks[mini(sec, hk.ks.size() - 1)]; hk.ks = null; hk.kon.visible = false; hk.don = false; s[1].call()
			else: hk.ile()
		return false
	a.git = Vector2.ZERO; a.kalkan = false
	var p := Vector2(a.h.x, a.h.z)
	if hk.etk_yakin(): hk.etk_yap(); return false
	var e = null; var m := 1e9
	for u in hk.k4.kalan():
		var d := p.distance_to(Vector2(u.x, u.z))
		if d < m: m = d; e = u
	if e and m < (9.0 if hk.as_ == 31 else (4.0 if hk.as_ == 32 and e.nobet else 30.0)):
		git(Vector2(e.x, e.z), 0.5 if e.nobet else 1.0)
		a.kalkan = a.h.can < 60 and m < 4 and a.vt <= 0 and k % 90 < 40
		if m < 2.2: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and not a.kalkan and k % 14 == 0: a.vurus()
		return false
	var g = hk.etk.p if hk.etk != null else hk.hedp()
	if hk.as_ == 31: g = Vector2(3.4, hk.k4.kz - 2)
	if g != null and p.distance_to(g) > 1.5: git(g, 0.55 if hk.as_ == 32 and hk.k4.ic else 1.0)
	return false
