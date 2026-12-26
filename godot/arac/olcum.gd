extends SceneTree
# 6. bölüm dünyasında kare süreleri: ortalama, en kötü, sıçrama anı
var a
var n := 0
var L := []
var P := {}
func ol(ad: String, f: Callable):
	var t := Time.get_ticks_usec(); f.call(); t = Time.get_ticks_usec() - t
	if not P.has(ad): P[ad] = []
	P[ad].append(t); return t
func _initialize() -> void:
	DirAccess.remove_absolute("user://kayit.cfg")
	a = load("res://ana.tscn").instantiate(); root.add_child(a)
func _process(_d) -> bool:
	n += 1
	if n < 4: return false
	a.set_process(false)
	var hk = a.hik; var d3 = hk.d3
	a.kart_kapat(); hk.basla(20); 
	var D = d3.D
	D.merge({g = 8, nam = 400, altin = 500, er = {mizrak = 10, kilic = 10, okcu = 8, atli = 7}, koy = [1, 1, 1], kamp = [1,1,1], al=[1,1,1], haz=[1,1,1], soy=[1,1,1], kale = 1, ayb = 1, div = 4}, true)
	d3.kaydet(); hk.basla(20)
	if hk.ptw: hk.ptw.kill()
	hk.don = false; hk.kon.visible = false; hk.perde.modulate.a = 0
	a.atli = false; a.git = Vector2(0, 1)
	print("asker ", a.ordu.l.size())
	var sic := []
	for i in 60 * 150:
		a.cy += 0.004; a.h.can = 100
		if hk.don: hk.don = false; hk.kon.visible = false; hk.kl.clear()
		var dt := 1.0 / 60
		var bolge := []
		bolge.append(ol("hik", func(): hk.adim(dt)))
		bolge.append(ol("kahraman", func(): a.kahraman(dt)))
		bolge.append(ol("ordu.adim", func(): a.ordu.adim(dt, true)))
		bolge.append(ol("kamera", func(): a.kamera(dt)))
		bolge.append(ol("ordu.ciz", func(): a.ordu.ciz(a.cam.position, a.cy, dt)))
		bolge.append(ol("diger", func(): a.serit_ciz(); a.adim_sesi(); a.agiz_adim(dt)))
		bolge.append(ol("dunya", func(): a.dunya.adim(dt, a.h)))
		var s := 0
		for x in bolge: s += x
		L.append(s)
		if s > 6000: sic.append([i, s, bolge])
	for k in P:
		var q: Array = P[k]; var top := 0
		for x in q: top += x
		q.sort(); print("%-10s ort %5d  %%99 %6d  en kötü %6d us" % [k, top / q.size(), q[int(q.size() * 0.99)], q[-1]])
	L.sort(); print("toplam orta ", L[L.size() / 2], " %99 ", L[int(L.size() * .99)], " en kötü ", L[-1], " asker ", a.ordu.l.size())
	print("sıçrama ", sic.size(), " ", sic.slice(0, 14))
	return true
