extends SceneTree
# Birinci bölümü baştan sona oynar: -- 0 (at) veya -- 1 (orman)
var a
var hk
var sec := 0
var k := 0
var son := ""
var ates := 0
func _initialize() -> void:
	sec = int(OS.get_cmdline_user_args()[0])
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func yaz(m): if m != son: son = m; print("%5.1f sn  %s" % [k / 30.0, m])
func git(p: Vector2, hiz := 1.0):
	var d := p - Vector2(a.h.x, a.h.z); a.cy = atan2(d.x, d.y); a.git = Vector2(0, hiz)
func _process(_d) -> bool:
	k += 1; hk = a.hik
	if k == 5: a.kart_kapat(); hk.basla(1)
	if k < 8: return false
	if k > 30 * 420: print("SÜRE BİTTİ ", hk.as_, " ", hk.gorev, " ", Vector2(a.h.x, a.h.z)); return true
	if not hk.acik: print("BİTTİ: menü, at=", hk.al("at"), " sargı=", hk.al("sargi"), " bitti=", hk.al("bitti")); return true
	if a.bitti: print("ÖLDÜ sahne ", hk.as_); return true
	yaz("sahne %d: %s can %d" % [hk.as_, hk.gorev, int(a.h.can / 10) * 10])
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
	for u in a.ordu.l:
		if u.tak and u.olu == 0:
			var d := p.distance_to(Vector2(u.x, u.z))
			if d < m and (not u.nobet or u == hk.n1 or u == hk.n2): m = d; e = u
	if hk.as_ == 5 and e and e.nobet:
		if a.silah != "yay": a.silah_deg()
		if m > 17 and ates == 0: git(Vector2(e.x, e.z), 0.55); return false
		var q: Vector3 = Vector3(e.x, a.dunya.yer(e.x, e.z) + 1.2, e.z) - a.cam.position
		a.cy = atan2(q.x, q.z); a.cp = -asin(q.normalized().y); ates += 1
		if ates == 5: a.bas()
		if ates == 45: a.birak(); print("      ok: ", a.okum); ates = 1
		return false
	ates = 0
	if e and hk.as_ != 6 and (not e.nobet or hk.as_ == 3):
		if a.silah == "yay": a.silah_deg()
		git(Vector2(e.x, e.z), 0.5 if e.nobet else 1.0)
		if m < 2.1: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and k % 8 == 0: a.vurus()
		return false
	var g = hk.etk.p if hk.etk != null else hk.hedp()
	if g != null: git(g, 1.0 if hk.as_ != 6 or hk.bin else (0.55 if hk.fark_var() else 1.0))
	return false
