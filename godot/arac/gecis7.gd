extends SceneTree
var a; var hk; var k := 0; var d
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	k += 1; hk = a.hik; d = hk.d3
	if k == 5: a.kart_kapat(); hk.basla(20)
	if k == 10:
		d.D.g = 10; d.D.koy = [1, 1, 1]; d.D.kale = 1; d.D.nam = 210; d.D.altin = 300; d.D.er = {mizrak = 12, kilic = 10, okcu = 6, atli = 6}; d.D.kamp = [1, 1, 1]; d.D.al = [1, 1, 1]; d.D.kilic = 2; d.D.yay = 2; d.D.zirh = 2; d.D.haz = [1, 1, 1]
		hk.cfg.set_value("dunya", "D", d.D.duplicate(true)); hk.basla(20)
	if k == 40:
		hk.don = false; hk.kon.visible = false
		print("görev ", d.simdiki()); a.h.x = -4; a.h.z = 102
	if k == 60:
		print("etki ", hk.etk_yakin(), " ", hk.etk.ad if hk.etk != null else "yok"); hk.etk_yap()
	if k == 200:
		print("sahne ", hk.as_, " deneme ", hk.k7.deneme, " asker ", d.er_say(), " D.er ", d.D.er)
		hk.don = false; hk.kon.visible = false; hk.basla(64)
	if k == 260: hk.k7.son()
	if k == 330: print("açık ", hk.acik, " ", hk.al("n"), " D: g ", d.D.g, " kale ", d.D.get("kale"), " nam ", d.D.nam, " altın ", d.D.altin, " er ", d.D.er); a.kart_kapat(); hk.basla(20)
	if k == 380: print("dönüş ", hk.as_, " ", d.simdiki(), " rütbe ", d.rutbe(), " asker ", d.er_say()); return true
	return false
