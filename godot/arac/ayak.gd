extends SceneTree
# Yerdeki ayağın geri kayma hızı = hareketin doğal yürüme hızı
func _process(_d) -> bool:
	var J = JSON.parse_string(FileAccess.get_file_as_string("res://model/hareket.json")).kisi
	var im: Image = load("res://model/hareket.res").get_image()
	var me: Mesh = load("res://model/kilicli0.res")
	var A = me.surface_get_arrays(0); var V = A[0]; var K = A[Mesh.ARRAY_CUSTOM0]; var W = A[Mesh.ARRAY_CUSTOM1]
	var adim: int = K.size() / V.size()
	var ayak := []
	for i in V.size(): if V[i].y < 0.05: ayak.append(i)
	for ad in ["Walk_Loop", "Tempo_Loop", "Jog_Fwd_Loop", "Sprint_Loop", "Crouch_Fwd_Loop", "Kalkan_Yuru_Loop", "Yay_Yuru_Loop", "Surun_Loop"]:
		var c = J[ad]; var son := {}; var hz := []
		for f in int(c[1]):
			var P := {}; var alt := 9.0
			for i in ayak:
				var p := Vector3.ZERO; var tw := 0.0
				for q in 4:
					var kb: int; var w: float
					if K is PackedByteArray: kb = K[i * 4 + q]; w = W[i * 4 + q] / 255.0
					else: kb = int(round(K[i * 4 + q] * 255)); w = W[i * 4 + q]
					if w < 0.02: continue
					var r := int(c[0]) + f; var v := Vector4(V[i].x, V[i].y, V[i].z, 1)
					var a := im.get_pixel(kb * 3, r); var b := im.get_pixel(kb * 3 + 1, r); var d := im.get_pixel(kb * 3 + 2, r)
					p += Vector3(v.dot(Vector4(a.r, a.g, a.b, a.a)), v.dot(Vector4(b.r, b.g, b.b, b.a)), v.dot(Vector4(d.r, d.g, d.b, d.a))) * w; tw += w
				P[i] = p / maxf(tw, 0.01); alt = minf(alt, P[i].y)
			if f: for i in ayak: if P[i].y < alt + 0.015 and son[i].y < alt + 0.03: hz.append((son[i].z - P[i].z) * c[3])
			son = P
		hz.sort(); print(ad, " doğal hız ", snappedf(hz[hz.size() / 2], 0.01), " (", snappedf(hz[hz.size() / 4], 0.01), "-", snappedf(hz[hz.size() * 3 / 4], 0.01), ")")
	return true
