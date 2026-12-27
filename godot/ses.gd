extends Node
# Müzik, ortam ve savaş uğultusu. Duruma göre parça seçer, yumuşak geçer.

const MUZIK := ["meydan", "yol", "gece", "cenk", "culus"]
const ORTAM := ["ruzgar", "kuslar", "gece_ses", "ates_ses"]
var ana: Node
var acik := true
var par := {}  # ad -> çalar
var hed := {}  # ad -> hedef ses düzeyi (0..1)
var duz := {}
var cenk_t := 0.0
var bak := 0.0


func _ready() -> void:
	for ad in MUZIK + ORTAM + ["cenk_ses"]:
		var p := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load("res://ses/muzik/%s.ogg" % ad)
		s.loop = true
		p.stream = s
		p.volume_db = -60
		add_child(p)
		par[ad] = p
		hed[ad] = 0.0
		duz[ad] = 0.0


func isit(l: Array) -> void:  # parça ilk çalışta oyunu dondurmasın diye karanlıkta açılır
	if not OS.has_feature("web"):
		return
	for q in ana.ses.values():  # kısa sesler de
		if not AudioServer.is_stream_registered_as_sample(q):
			AudioServer.register_stream_as_sample(q)
	for ad in l:
		if not AudioServer.is_stream_registered_as_sample(par[ad].stream):
			AudioServer.register_stream_as_sample(par[ad].stream)


func sec() -> void:
	var hik = ana.hik
	var n := 0
	var nob := false
	for u in ana.ordu.l:
		if u.tak and u.olu == 0 and not u.kacti:
			var d := Vector2(u.x - ana.h.x, u.z - ana.h.z).length()
			if u.nobet:
				nob = nob or d < 42
			elif u.sabit == "" and d < 48:
				n += 1
	if n and (ana.basla or hik.acik) and not ana.bitti:
		cenk_t = 5.0
	var m := "yol"
	if ana.kilik == 3 or hik.acik and hik.as_ == 64:
		m = "culus"
	elif not hik.acik and not ana.basla:
		m = "meydan"
	elif cenk_t > 0:
		m = "cenk"
	elif nob or hik.acik and hik.as_ in [1, 3, 5, 7, 32, 41, 42]:
		m = "gece"
	elif hik.acik and hik.as_ in [10, 12, 30, 44, 50, 60, 62, 63]:
		m = "meydan"
	var kon: bool = hik.acik and hik.kon.visible
	for a in MUZIK:
		hed[a] = 0.0
	if acik:
		hed[m] = 0.45 if kon else 1.0
	var o := ""
	var D = ana.dunya
	if D.harita in ["magara", "taht"]:
		o = "ates_ses"
	elif D.yagmur.visible:
		o = "ruzgar"
	elif D.hal.get("kis", false) or D.harita == "kizilova" and D.ortam_ad != "kuru":
		o = "ruzgar"
	elif D.ortam_ad in ["kuru", "gece"] or D.ortam_ad == "" and D.gunes.light_energy < 1.05:
		o = "gece_ses"
	else:
		o = "kuslar"
	for a in ORTAM:
		hed[a] = 0.0
	hed[o] = 0.35 if m == "cenk" else 1.0
	hed.cenk_ses = 0.0 if n < 6 else clampf(n / 26.0, 0.3, 1.0)


func _process(dt: float) -> void:
	if ana == null or ana.h == null or ana.dunya == null:
		return
	cenk_t -= dt
	bak -= dt
	if bak < 0:
		bak = 0.4
		sec()
	for a in par:
		var hiz := 0.9 if a == "cenk" else 0.45
		duz[a] = move_toward(duz[a], hed[a], dt * hiz)
		var p: AudioStreamPlayer = par[a]
		if duz[a] < 0.01:
			if p.playing:
				p.stop()
			continue
		if not p.playing:
			p.play()
		p.volume_db = linear_to_db(duz[a]) + (-9.0 if a in MUZIK else (-13.0 if a == "cenk_ses" else -19.0))
