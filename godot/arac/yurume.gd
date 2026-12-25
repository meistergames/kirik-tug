extends SceneTree
# Sol parmak ileri itilirken hafif sola kayınca kamera ve yürüyüş yönü dönmemeli
var a
var n := 0
func _initialize() -> void: a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	if n == 2: root.size = Vector2i(844, 390)
	if n < 5: return false
	for q in [[-8.0, "hafif sola kayma"], [-20.0, "belirgin çapraz"], [-44.0, "tam sol"]]:
		a.secilen = 40; a.savas(); a.h.z = -60
		var e := InputEventScreenTouch.new(); e.pressed = true; e.position = a.kok.get_transform() * Vector2(120, 250); a._input(e)
		var d := InputEventScreenDrag.new(); d.position = a.kok.get_transform() * Vector2(120 + q[0], 250 - (44 if q[0] > -40 else 0)); a._input(d)
		for i in 60: a._process(0.033)
		print(a.kok.size, " ", q[1], ": kamera ", snappedf(rad_to_deg(a.cy), 0.1), "°, yürüyüş ", snappedf(rad_to_deg(a.h.a), 0.1), "°")
	return true
