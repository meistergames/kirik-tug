shader_type spatial;
render_mode cull_disabled;
#include "res://kalabalik.gdshaderinc"
void vertex() {
	ham = VERTEX;
	mat4 m = poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.x);
	if (INSTANCE_CUSTOM.z < 0.98) { m = m * INSTANCE_CUSTOM.z + poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.y) * (1.0 - INSTANCE_CUSTOM.z); }
	VERTEX = (m * vec4(VERTEX, 1.0)).xyz;
	NORMAL = normalize(mat3(m) * NORMAL);
	// at üstünde belden yukarısı nişana döner
	if (abs(INSTANCE_CUSTOM.w) > 0.01) {
		float u = INSTANCE_CUSTOM.w * COLOR.a, c = cos(u), s = sin(u);
		mat3 d = mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
		VERTEX = d * (VERTEX + vec3(0.0, 0.0, 0.31)) - vec3(0.0, 0.0, 0.31);
		NORMAL = d * NORMAL;
	}
}
float hh(vec3 p) { return fract(sin(dot(p, vec3(12.9, 78.2, 37.7))) * 43758.5); }
global uniform float islak;
void fragment() {
	float ez = hh(floor(ham * vec3(31.0, 23.0, 31.0))) * 0.6 + hh(floor(ham * vec3(190.0, 14.0, 190.0))) * 0.4;  // ezik ve çizik
	ALBEDO = renk_ac(COLOR.rgb) * (0.74 + ez * 0.42);
	ROUGHNESS = mix(0.26 + ez * 0.30, 0.18 + ez * 0.12, islak);
	METALLIC = 0.82;
}
