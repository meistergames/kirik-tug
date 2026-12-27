shader_type spatial;
// Kahramanla gelen ot örtüsü: tek çizim. Yer, renk ve sıklık haritadan okunur, uzaklaşan ot öbür yanda yeniden biter
render_mode cull_disabled, shadows_disabled;
uniform sampler2D yuk : filter_linear, repeat_disable;    // yükseklik
uniform sampler2D ort : filter_linear, repeat_disable;    // renk + ot sıklığı
uniform vec2 orta;
uniform float r = 22.0;
uniform float boy = 1.0;
uniform float kar = 0.0;
global uniform float islak;
varying float uc;
varying vec3 renk;
void vertex() {
	vec2 p = INSTANCE_CUSTOM.xy * 2.0 * r;
	p = mod(p - orta, 2.0 * r) - r + orta;
	vec2 u = (p / 240.0 + 0.5) * (150.0 / 151.0) + 0.5 / 151.0;
	vec4 o = textureLod(ort, u, 0.0);
	float s = INSTANCE_CUSTOM.z, f = distance(p, orta) / r;
	float v = smoothstep(s * 0.85, s * 0.85 + 0.18, o.a) * smoothstep(1.0, 0.72, f);
	float a = INSTANCE_CUSTOM.w * 6.283, c = cos(a), n = sin(a);
	vec3 q = VERTEX * vec3(1.0, boy * (0.65 + 0.75 * fract(s * 7.31)), 1.0) * v;
	q.xz = vec2(c * q.x + n * q.z, -n * q.x + c * q.z);
	uc = UV.y;
	float rz = sin(TIME * 1.7 + p.x * 0.35 + p.y * 0.22) * 0.6 + sin(TIME * 3.9 + p.x * 1.3) * 0.25 + 0.3;
	q.xz += vec2(0.8, 0.5) * rz * uc * uc * 0.085 * v;
	VERTEX = vec3(p.x, texture(yuk, u).r - 0.015, p.y) + q;
	if (v < 0.02) VERTEX = vec3(p.x, -400.0, p.y);
	NORMAL = normalize(vec3(0.0, 1.0, 0.0) + vec3(q.x, 0.0, q.z) * 0.8);
	vec3 t = pow(o.rgb, vec3(2.2));
	renk = mix(t, vec3(t.g * 0.95, t.g * 1.02, t.g * 0.42), 0.5 * (1.0 - kar)) * (1.05 + 0.65 * fract(s * 3.17));
	renk = mix(renk, vec3(0.42, 0.36, 0.22), kar * 0.75);
}
void fragment() {
	ALBEDO = renk * mix(0.42, 1.45, uc) * mix(1.0, 0.62, islak);
	ROUGHNESS = mix(0.92, 0.5, islak);
	SPECULAR = 0.2;
	NORMAL = normalize((FRONT_FACING ? 1.0 : 1.0) * NORMAL);
}
