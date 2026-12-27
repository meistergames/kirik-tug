shader_type sky;
// Yalnız metal yansıması için; görünen gök kubbe.gdshader. Değişince ekran kartı bütün yansımayı baştan hesaplar, seyrek değiştir.
uniform vec3 a : source_color;
uniform vec3 b : source_color;
uniform vec3 g : source_color;
uniform vec3 d;
void sky() {
	vec3 q = EYEDIR; float h = max(q.y, 0.0), t = max(dot(q, normalize(d)), 0.0);
	vec3 c = mix(a, b, pow(h, 0.55)) + g * (pow(t, 8.0) * 0.35 + pow(t, 40.0) * 0.8);
	COLOR = mix(c, a * 0.45, smoothstep(0.05, -0.25, q.y));
}
