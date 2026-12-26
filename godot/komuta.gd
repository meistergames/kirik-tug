extends RefCounted
# Komutan modu: yukarıdan kamera, birlik seçme, emir verme.

const AD := ["Kılıçlılar", "Mızraklılar", "Okçular", "Atlılar"]
var ana: Node
var acik := false
var sec = null  # null = bütün ordu
var x := 0.0
var z := 0.0
var d := 30.0
var y := 0.0
var p := 0.8
var dok := {}
var son_t := -9.0
var son_p := Vector2.ZERO
var son_i := []
var imlec := 0.0
var ix := 0.0
var iz := 0.0
var fare := 0


func ac(v: bool) -> void:
	acik = v
	dok.clear()
	fare = 0
	ana.parmak.clear()
	ana.git = Vector2.ZERO
	ana.geriyor = false
	ana.kalkan = false
	ana.basili = 0
	if v:
		x = ana.h.x + sin(ana.cy) * 2
		z = ana.h.z + cos(ana.cy) * 2
		y = ana.cy
		d = 30
		p = 0.8
		sec = null
		ana.haber("Dokun: yürü · İki kez dokun: koş")
	ana.dunya.uzak_bak(v)


func kendi() -> Array:
	return ana.ordu.bl.filter(func(b): return b.tak == 0 and b.sag > 0 and b.u.size() > 0 and not b.kac and b.u[0].sabit != "Idle_Loop" and not b.u[0].ad in ["köylü", "gönüllü"])


func secili() -> Array:
	return kendi() if sec == null or not (sec in kendi()) else [sec]


# ---------- düğmeler ----------
func dugmeler() -> Array:
	var l := [["Hücum", 44], ["Tut", 44], ["Peşimden", 44], ["Dövüş" if acik else "Komuta", 44]]
	if ana.hik.acik:
		if not ana.hik.emirli:
			return []
		if ana.hik.as_ < 20 or ana.hik.as_ in [32, 41, 42, 43, 50, 60, 62, 63, 64] or not acik and ana.hik.d3.er_say() < 8:
			l.pop_back()
		if ana.hik.as_ == 20 and not acik:
			l.append(["Harita", 44])
	var r := []
	var sx: float = ana.kok.size.x - 14
	for i in range(l.size() - 1, -1, -1):
		sx -= l[i][1]
		r.push_front([Rect2(sx, 12, l[i][1], 38), l[i][0]])
		sx -= 6
	return r


func kartlar() -> Array:
	var r := []
	if not acik:
		return r
	var l := kendi()
	var g := minf(96.0, (ana.kok.size.x - 82) / maxf(1, l.size()) - 6)
	var sx: float = ana.kok.size.x / 2 - (l.size() * (g + 6) + 62) / 2
	r.append([Rect2(sx, ana.kok.size.y - 50, 56, 40), null])
	sx += 62
	for b in l:
		r.append([Rect2(sx, ana.kok.size.y - 50, g, 40), b])
		sx += g + 6
	return r


func dugme_bas(q: Vector2) -> bool:
	for b in dugmeler():
		if b[0].grow_individual(3, 12, 3, 8).has_point(q):
			match b[1]:
				"Hücum": emir("saldir")
				"Tut": emir("tut")
				"Peşimden": emir("izle")
				"Harita": ana.hik.d3.harita()
				_: ac(not acik)
			return true
	for k in kartlar():
		if k[0].grow_individual(3, 6, 3, 10).has_point(q):
			sec = k[1]
			ana.cal("savur", 0, 0, -14)
			return true
	return false


func emir(e: String) -> void:
	if e == "saldir" and kendi().reduce(func(a, b): return a + b.sag, 0) >= 6:
		ana.cal("nara", 0, 0, 1)
	ana.hik.ip_bit("emir")
	if e == "saldir" and ana.hik.acik:  # hücum, yakındaki habersiz düşmanı da uyandırır
		for u in ana.ordu.l:
			if u.nobet and u.olu == 0 and Vector2(u.x - ana.h.x, u.z - ana.h.z).length() < 32:
				ana.ordu.uyandir(u)
	for b in secili() if acik else kendi():
		ana.ordu.emir(b, e)
	ana.cal("boru", 0, 0, -3)
	ana.haber({saldir = "Hücum!", tut = "Yerinizi tutun!", izle = "Peşimden!"}[e])


# ---------- giriş ----------
func giris(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var q: Vector2 = ana.ic(e.position)
		if e.pressed:
			if dugme_bas(q):
				return
			dok[e.index] = {b = q, s = q, t = Time.get_ticks_msec(), ham = e.position, tek = dok.is_empty()}
			if dok.size() > 1:
				for k in dok:
					dok[k].tek = false
		elif dok.has(e.index):
			var k: Dictionary = dok[e.index]
			dok.erase(e.index)
			if k.tek and q.distance_to(k.b) < 12 and Time.get_ticks_msec() - k.t < 400:
				dokun(k.ham, q)
	elif e is InputEventScreenDrag and dok.has(e.index):
		var q: Vector2 = ana.ic(e.position)
		var k: Dictionary = dok[e.index]
		if dok.size() == 2:
			var o: Dictionary = dok[dok.keys().filter(func(i): return i != e.index)[0]]
			var a: float = k.s.distance_to(o.s)
			var b := q.distance_to(o.s)
			if a > 10 and b > 10:
				d = clampf(d * a / b, 9, 60)
		elif q.distance_to(k.b) > 10 or not k.tek:
			surukle(q - k.s, k.b.x > ana.kok.size.x * 0.5)
		k.s = q
	elif e is InputEventMouse and e.device != InputEvent.DEVICE_ID_EMULATION:
		var q: Vector2 = ana.ic(e.position)
		if e is InputEventMouseButton:
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				d = maxf(9, d * 0.9)
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				d = minf(60, d * 1.1)
			elif e.pressed:
				if e.button_index == MOUSE_BUTTON_LEFT and dugme_bas(q):
					return
				fare = e.button_index
				son_i = [q, e.position]
			else:
				if fare == MOUSE_BUTTON_LEFT and son_i.size() and q.distance_to(son_i[0]) < 6:
					dokun(e.position, q)
				fare = 0
		elif fare:
			surukle(e.relative / ana.kok.scale.x, fare == MOUSE_BUTTON_RIGHT)


func surukle(v: Vector2, don: bool) -> void:
	if don:
		y -= v.x * 0.0055
		p = clampf(p + v.y * 0.004, 0.18, 1.35)
	else:
		var o := d * 0.0024
		var s := sin(y)
		var c := cos(y)
		x += (v.x * c + v.y * s * 1.3) * o
		z += (-v.x * s + v.y * c * 1.3) * o
		var g := Vector2(x, z).limit_length(105) if ana.hik.acik else Vector2(clampf(x, -55, 55), clampf(z, -85, 20))
		x = g.x
		z = g.y


func yer_bul(ham: Vector2) -> Vector3:
	var a: Vector3 = ana.cam.project_ray_origin(ham)
	var f: Vector3 = ana.cam.project_ray_normal(ham)
	for i in 400:
		a += f * 0.35
		if a.y < ana.dunya.yer(a.x, a.z):
			return a
	return Vector3.INF


func dokun(ham: Vector2, q: Vector2) -> void:
	var a := yer_bul(ham)
	if a == Vector3.INF:
		return
	var cift := Time.get_ticks_msec() / 1000.0 - son_t < 0.42 and q.distance_to(son_p) < 40
	son_t = Time.get_ticks_msec() / 1000.0
	son_p = q
	if cift:
		for b in secili():
			b.kos = true
		ana.haber("Koş!")
		return
	var en := 1.3 + d * 0.035
	var u = null
	for v in ana.ordu.l:
		if v.olu > 0 or v.kacti:
			continue
		var m := Vector2(v.x - a.x, v.z - a.z).length()
		if m < en:
			en = m
			u = v
	if u and u.tak == 0 and u.b:
		sec = u.b
		ana.cal("savur", 0, 0, -14)
		return
	ix = a.x
	iz = a.z
	imlec = 1.2
	var l := secili()
	if u and u.tak:
		if u.nobet:
			ana.ordu.uyandir(u)
		for b in l:
			ana.ordu.emir(b, "saldir")
			b.hed = u.b
		ana.cal("boru", 0, 0, -6)
		return
	# birden çok birlik yan yana dizilir
	var ox := 0.0
	var oz := 0.0
	for b in l:
		ox += b.x / l.size()
		oz += b.z / l.size()
	var f := atan2(a.x - ox, a.z - oz)
	var gen := 0.0
	for b in l:
		gen += b.genis() + 1.5
	var s := -gen / 2
	l.sort_custom(func(m, n): return (m.x - ox) * cos(f) - (m.z - oz) * sin(f) < (n.x - ox) * cos(f) - (n.z - oz) * sin(f))
	for b in l:
		var o: float = s + (b.genis() + 1.5) / 2 if l.size() > 1 else 0.0
		s += b.genis() + 1.5
		var ge := -4.0 if b.tip == 2 and l.size() > 1 else 0.0
		ana.ordu.emir(b, "yuru")
		b.hx = a.x + cos(f) * o + sin(f) * ge
		b.hz = a.z - sin(f) * o + cos(f) * ge
		b.fa = f
	ana.cal("savur", 0, 0, -10)


func kamera(dt: float) -> void:
	imlec -= dt
	var g := Vector2(float(Input.is_physical_key_pressed(KEY_A)) - float(Input.is_physical_key_pressed(KEY_D)), float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S)))
	if g != Vector2.ZERO:
		surukle(g * dt * 420, false)
	var s := sin(y)
	var c := cos(y)
	var f := Vector3(s * cos(p), -sin(p), c * cos(p))
	var sag := Vector3(-c, 0, s)
	var k := Vector3(x, ana.dunya.yer(x, z) + 1, z) - f * d
	k.y = maxf(k.y, ana.dunya.yer(k.x, k.z) + 1.2)
	ana.kamera_koy(k, f, sag)


# ---------- çizim ----------
func ciz(cn: Control, f: Font) -> void:
	var l := secili()
	for b in dugmeler():
		var v := false
		var tum: Array = l if acik else kendi()
		for m in tum:
			if {"Hücum": "saldir", "Tut": "tut", "Peşimden": "izle"}.get(b[1], "") == m.emir:
				v = true
		cn.draw_style_box(ana.kutu(Color("#c79a4a") if b[1] in ["Komuta", "Dövüş", "Harita"] else (Color(0.5, 0.17, 0.18, 0.9) if v else Color(0.2, 0.14, 0.16, 0.75)), 6, 0), b[0])
		ana.simge({"Hücum": "hucum", "Tut": "tut", "Peşimden": "izle", "Komuta": "komuta", "Dövüş": "kilic", "Harita": "harita"}[b[1]], b[0].get_center(), 27, Color("#2a1a20") if b[1] in ["Komuta", "Dövüş", "Harita"] else Color.WHITE)
	for k in kartlar():
		var r: Rect2 = k[0]
		var v: bool = sec == k[1] or (sec == null and k[1] != null)
		cn.draw_style_box(ana.kutu(Color(0.36, 0.24, 0.16, 0.94) if v else Color(0.17, 0.1, 0.13, 0.8), 6, 0), r)
		if sec == k[1]:
			cn.draw_rect(Rect2(r.position + Vector2(6, 0), Vector2(r.size.x - 12, 2)), Color("#e0b060"))
		if k[1] == null:
			cn.draw_string(f, r.position + Vector2(0, 25), "Hepsi", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13)
			continue
		cn.draw_string(f, r.position + Vector2(7, 16), (k[1].ad if k[1].ad != "" else AD[k[1].tip]), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 22, 12 if r.size.x > 84 else 10)
		cn.draw_string(f, r.position + Vector2(0, 16), str(k[1].sag), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 7, 12, Color("#e0c080"))
		var w := r.size.x - 14
		for i in 2:
			var o: float = clampf((k[1].mor if i == 0 else 100 - k[1].yor) / 100.0, 0, 1)
			cn.draw_rect(Rect2(r.position + Vector2(7, 23 + i * 7), Vector2(w, 4)), Color(0, 0, 0, 0.5))
			cn.draw_rect(Rect2(r.position + Vector2(7, 23 + i * 7), Vector2(w * o, 4)), [Color("#c9a24e"), Color("#6fa86a")][i] if o > 0.35 else Color("#c9503e"))
