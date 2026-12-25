extends SceneTree
# Deneme kaydı asıl kaydı bozmasın
var a; var hk; var k := 0
func bas(m): for b in a.kart.find_children("*", "Button", true, false): if b.text == m: b.pressed.emit(); return
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	k += 1; hk = a.hik
	if k == 5: hk.d3.yukle(); hk.d3.D.g = 3; hk.d3.D.altin = 77; hk.cfg.set_value("dunya", "D", hk.d3.D); bas("6")
	if k == 90: print("6: sahne ", hk.as_, " g ", hk.d3.D.g, " kış ", a.dunya.hal, " asker ", hk.d3.er_say()); hk.kapat(); a.menu()
	if k == 95: bas("3")
	if k == 180: print("3: sahne ", hk.as_, " g ", hk.d3.D.g, " altın ", hk.d3.D.altin, " hal ", a.dunya.hal); return true
	return false
