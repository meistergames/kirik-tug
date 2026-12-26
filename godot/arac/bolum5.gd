extends SceneTree
# Beşinci bölümü oynar: -- 0 Tilbe, -- 1 Yamaç
var a
var hk
var sec := 0
var k := 0
var son := ""
const YOL := [Vector2(1.5, 48.5), Vector2(3.5, 52), Vector2(-3.4, 56.4), Vector2(-11, 57), Vector2(-11.2, 64), Vector2(-11.2, 72.6), Vector2(-17, 72.4)]
const YOL2 := [Vector2(-11.2, 72.6), Vector2(-5, 73), Vector2(3, 74), Vector2(4, 79)]
var yi := 0
func _initialize() -> void:
	sec = int(OS.get_cmdline_user_args()[0])
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func yaz(m): if m != son: son = m; print("%5.1f sn  %s" % [k / 30.0, m])
func git(p: Vector2, hiz := 1.0):
	var v := p - Vector2(a.h.x, a.h.z); a.cy = atan2(v.x, v.y); a.git = Vector2(0, hiz)
func dost(): return a.ordu.l.filter(func(u): return u.tak == 0 and u.olu == 0 and u.ad != "köylü").size()
func _process(_d) -> bool:
	k += 1; hk = a.hik
	if k == 5: a.kart_kapat(); hk.yaz({alg = ["yanina", "surgun"][sec]}); hk.basla(40)
	if k < 8: return false
	if k > 30 * 1300: print("SÜRE BİTTİ ", hk.as_, " ", hk.gorev, Vector2(a.h.x, a.h.z), hk.k5.kalan(true).map(func(u): return [u.t, int(u.x), int(u.z), int(u.can)])); return true
	if not hk.acik: print("BİTTİ: es=", hk.al("es"), " togrul=", hk.al("togrul"), " bitti=", hk.al("bitti")); return true
	if a.bitti: print("ÖLDÜ sahne ", hk.as_, " dost ", dost()); return true
	yaz("sahne %d: %s | can %d dost %d kılık %d" % [hk.as_, hk.gorev.left(34).split(":")[0], int(a.h.can / 25) * 25, dost() / 3 * 3, a.kilik])
	if hk.don:
		if hk.kon.visible and k % 6 == 0:
			if hk.kl.is_empty() and hk.ks != null:
				var s = hk.ks[mini(sec if hk.as_ != 41 else 0, hk.ks.size() - 1)]; hk.ks = null; hk.kon.visible = false; hk.don = false; s[1].call()
			else: hk.ile()
		return false
	a.git = Vector2.ZERO; a.kalkan = false
	var p := Vector2(a.h.x, a.h.z)
	if hk.etk_yakin(): yi = 0; hk.etk_yap(); return false
	var g = hk.etk.p if hk.etk != null else hk.hedp()
	if hk.as_ == 43:
		if g: git(Vector2(a.dunya.gecit_x(p.y - 14), p.y - 14))
		return false
	var e = null; var m := 1e9
	for u in hk.k5.kalan():
		var d := p.distance_to(Vector2(u.x, u.z))
		if d < m and not u.nobet: m = d; e = u
	if e and m < 30 and not (hk.as_ == 44 and e.z > -50 and m > 6):
		git(Vector2(e.x, e.z))
		a.kalkan = a.h.can < 60 and m < 4 and a.vt <= 0 and k % 90 < 40
		if m < 2.2: a.git = Vector2.ZERO; a.h.a = a.cy; if a.vt <= 0 and not a.kalkan and k % 14 == 0: a.vurus()
		return false
	if hk.as_ == 40 and hk.gorev != "" and hk.k5.kalan(true).size():  # kuledekilere ok
		var u = hk.k5.kalan(true)[0]
		if hk.k5.kalan().is_empty(): u.can -= 0.05; if u.can < 0: a.ordu.oldur(u)
	if hk.as_ == 41 and hk.k5.sordu:
		var Y: Array = YOL2 if hk.k5.anahtar else YOL
		if yi < Y.size():
			git(Y[yi]); if p.distance_to(Y[yi]) < 0.8: yi += 1
			return false
	if hk.as_ == 40 and hk.gorev != "": g = Vector2(a.dunya.gecit_x(-50), -50)
	if g != null and p.distance_to(g) > 1.2: git(g)
	return false
