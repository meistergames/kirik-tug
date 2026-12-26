extends SceneTree
# İkinci bölümü baştan sona oynar: -- 0 veya -- 1 (seçimler)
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
	var d := p - Vector2(a.h.x, a.h.z); a.cy = atan2(d.x, d.y); a.git = Vector2(0, hiz)
func _process(_d) -> bool:
	k += 1; hk = a.hik
	if k == 5: a.kart_kapat(); hk.yaz({at = sec == 0, sargi = 1 - sec, tuggos = 1}); hk.basla(10)
	if k < 8: return false
	if k > 30 * 1300: print("SÜRE BİTTİ ", hk.as_, " ", hk.gorev, " ", Vector2(a.h.x, a.h.z), " kalan ", hk.b2.kalan().map(func(u): return [u.t, int(u.x), int(u.z), int(u.can)])); return true
	if not hk.acik: print("BİTTİ: halk=", hk.al("halk"), " serbest=", hk.al("serbest"), " bitti=", hk.al("bitti")); return true
	if a.bitti: print("ÖLDÜ sahne ", hk.as_, " dalga ", hk.b2.dalga); return true
	yaz("sahne %d: %s can %d" % [hk.as_, hk.gorev, int(a.h.can / 25) * 25])
	if hk.don:
		if hk.kon.visible and k % 6 == 0:
			if hk.kl.is_empty() and hk.ks != null:
				var s = hk.ks[mini(sec, hk.ks.size() - 1)]; print("      seçim: ", s[0]); hk.ks = null; hk.kon.visible = false; hk.don = false; s[1].call()
			else: hk.ile()
		return false
	a.git = Vector2.ZERO
	var p := Vector2(a.h.x, a.h.z)
	if hk.etk_yakin(): hk.etk_yap(); return false
	var e = null; var m := 1e9
	for u in hk.b2.kalan():
		var d := p.distance_to(Vector2(u.x, u.z))
		if d < m: m = d; e = u
	if e and (hk.as_ != 13 or m < 26):
		git(Vector2(e.x, e.z), 0.5 if e.nobet and m < 16 else 1.0)
		a.kalkan = m < 5 and a.vt <= 0 and not a.atli
		if m < 2.1: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and k % 14 == 0: a.vurus()
		return false
	a.kalkan = false
	var g = hk.etk.p if hk.etk != null else hk.hedp()
	if g != null and hk.as_ != 13 or hk.b2.dik and g != null: git(g)
	return false
