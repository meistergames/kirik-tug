extends SceneTree
# ham.json (tarayıcı denemesinden) -> Godot modelleri
func f(s: String) -> PackedFloat32Array: return Marshalls.base64_to_raw(s).to_float32_array()
func _init() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://../ham.json"))
	var im := Image.create_from_data(int(j.nb) * 3, int(j.n), false, Image.FORMAT_RGBAF, Marshalls.base64_to_raw(j.tex))
	im.convert(Image.FORMAT_RGBAH)
	ResourceSaver.save(ImageTexture.create_from_image(im), "res://model/hareket.res", ResourceSaver.FLAG_COMPRESS)
	var kl := {}
	for a in j.kl: kl[a] = [int(j.kl[a].o), int(j.kl[a].f), float(j.kl[a].d)]
	FileAccess.open("res://model/hareket.json", FileAccess.WRITE).store_string(JSON.stringify(kl))
	for t in j.m:
		for L in j.m[t].size():
			var m := ArrayMesh.new()
			for u in j.m[t][L]:
				var A := []; A.resize(Mesh.ARRAY_MAX)
				var p := f(u.position); var no := f(u.normal); var c := f(u.color); var si := f(u.skinIndex); var sw := f(u.skinWeight)
				var ix := Marshalls.base64_to_raw(u.i).to_int32_array(); var n := p.size() / 3
				var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var B := PackedByteArray(); var W := PackedByteArray()
				for i in n:
					V.append(Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])); N.append(Vector3(no[i * 3], no[i * 3 + 1], no[i * 3 + 2]))
					C.append(Color(pow(c[i * 3], 1 / 2.2), pow(c[i * 3 + 1], 1 / 2.2), pow(c[i * 3 + 2], 1 / 2.2)))
					for k in 4: B.append(int(si[i * 4 + k])); W.append(int(round(sw[i * 4 + k] * 255)))
				for i in range(0, ix.size(), 3): var q := ix[i + 1]; ix[i + 1] = ix[i + 2]; ix[i + 2] = q
				A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_CUSTOM0] = B; A[Mesh.ARRAY_CUSTOM1] = W; A[Mesh.ARRAY_INDEX] = ix
				m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
			ResourceSaver.save(m, "res://model/%s%d.res" % [t, L], ResourceSaver.FLAG_COMPRESS)
	print("tamam"); quit()
