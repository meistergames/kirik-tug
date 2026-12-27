shader_type spatial;
// Gök kubbe: iki kat bulut, güneşe bakan yanı aydınlık, altı koyu; gece yıldız, fırtınada alçak kara bulut
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D bulut : filter_linear_mipmap, repeat_enable;
uniform vec3 a : source_color;   // ufuk
uniform vec3 b : source_color;   // tepe
uniform vec3 g : source_color;   // güneş çevresi
uniform vec3 ac : source_color;  // bulutun aydınlık yüzü
uniform vec3 ko : source_color;  // bulutun karanlık yüzü
uniform vec3 d;
uniform float ort = 0.5;   // kapalılık
uniform float yil = 0.0;   // yıldız
uniform float flas = 0.0;
varying vec3 q;
void vertex() { q = VERTEX; }
float yog(vec2 p) {
	float k = texture(bulut, p * 0.055 + vec2(TIME * 0.0011, TIME * 0.0004)).r;
	float l = texture(bulut, p * 0.17 + vec2(TIME * 0.0026, 0.0)).g;
	return k * 0.74 + l * 0.26;
}
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5); }
void fragment() {
	vec3 e = normalize(q), y = normalize(d);
	float h = max(e.y, 0.0), t = max(dot(e, y), 0.0);
	vec3 c = mix(a, b, pow(h, 0.5));
	c += g * (pow(t, 5.0) * 0.22 + pow(t, 40.0) * 0.45);
	float dsk = smoothstep(0.9987, 0.9993, t);
	if (yil > 0.01 && h > 0.05) {
		vec2 u = e.xz / (1.0 + e.y) * 90.0, i = floor(u);
		float r = n(i);
		c += vec3(0.8, 0.88, 1.0) * yil * step(0.93, r) * smoothstep(0.16 + r * 0.05, 0.0, length(fract(u) - 0.5 - (vec2(n(i + 3.1), n(i + 7.7)) - 0.5) * 0.6)) * smoothstep(0.05, 0.4, h) * (0.6 + 0.4 * sin(TIME * 2.0 + r * 90.0));
	}
	vec2 p = e.xz / (h + 0.16);
	float tuy = texture(bulut, p * vec2(0.07, 0.11) + 0.3).b;
	c = mix(c, mix(ac, a, 0.4), smoothstep(0.55, 1.0, tuy) * smoothstep(0.03, 0.3, h) * 0.34 * (1.0 - ort));
	float es = mix(0.70, 0.22, ort), k = yog(p);
	float m = smoothstep(es, es + 0.20, k) * smoothstep(0.015, 0.16, h);
	float isik = clamp(0.5 + (k - yog(p + y.xz / (max(y.y, 0.25) + 0.16) * 0.22 + 0.05 * normalize(y.xz + 0.001))) * 2.6, 0.0, 1.0);
	float kal = smoothstep(es, es + 0.62, k);
	vec3 r = mix(ko, ac, clamp(isik * 0.95 + (1.0 - kal) * 0.30 - kal * 0.25, 0.0, 1.0));
	r += g * pow(t, 6.0) * 0.5 * (1.0 - kal * 0.8) + vec3(0.65, 0.72, 0.95) * flas * (0.35 + kal);
	r = mix(r, a, smoothstep(0.30, 0.03, h) * 0.75);
	c = mix(c + dsk * g * 2.4, r, m * 0.96);
	ALBEDO = c;
}
