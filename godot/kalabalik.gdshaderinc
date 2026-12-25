// Hareketler dokudan okunur: her satır bir an, her kemik üç nokta.
uniform sampler2D hareket : filter_nearest, repeat_disable;
varying vec3 ham;
mat4 kemik(int b, int r) {
	vec4 p = texelFetch(hareket, ivec2(b * 3, r), 0), q = texelFetch(hareket, ivec2(b * 3 + 1, r), 0), s = texelFetch(hareket, ivec2(b * 3 + 2, r), 0);
	return mat4(vec4(p.x, q.x, s.x, 0.0), vec4(p.y, q.y, s.y, 0.0), vec4(p.z, q.z, s.z, 0.0), vec4(p.w, q.w, s.w, 1.0));
}
mat4 poz(vec4 ki, vec4 kw, float satir) {
	int r = int(satir + 0.5);
	ivec4 k = ivec4(ki * 255.0 + 0.5);
	mat4 m = kemik(k.x, r) * kw.x;
	if (kw.y > 0.01) { m += kemik(k.y, r) * kw.y; }
	if (kw.z > 0.01) { m += kemik(k.z, r) * kw.z; }
	if (kw.w > 0.01) { m += kemik(k.w, r) * kw.w; }
	return m * (1.0 / max(kw.x + step(0.01, kw.y) * kw.y + step(0.01, kw.z) * kw.z + step(0.01, kw.w) * kw.w, 0.01));
}
vec3 renk_ac(vec3 c) { return pow(c, vec3(2.2)); }
