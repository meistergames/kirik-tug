extends SceneTree
# her haritanın çizim yükü
var n := 0
var a
var i := -1
const S := [1, 7, 10, 20, 30, 41, 50, 60, 63]
func _process(_d) -> bool:
	n += 1
	if n == 1:
		DirAccess.remove_absolute("user://kayit.cfg")
		a = load("res://ana.tscn").instantiate(); root.add_child(a); return false
	if n < 6: return false
	if (n - 6) % 5 == 0:
		i += 1
		if i >= S.size(): return true
		a.kart_kapat()
		if S[i] == 20: a.hik.d3.deneme_kur()
		a.hik.basla(S[i])
		if a.hik.ptw: a.hik.ptw.kill()
		a.hik.perde.modulate.a = 0
	if (n - 6) % 5 == 4:
		print("s", S[i], " çizim ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " nesne ", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), " üçgen ", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000), "b doku MB ", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576), " tampon MB ", int(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576), " ", a.dunya.ortam_ad)
		root.get_texture().get_image().save_png("res://../k%d.png" % i)
	return false
