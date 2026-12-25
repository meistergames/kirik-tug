shader_type spatial;
render_mode cull_disabled;
#include "res://kalabalik.gdshaderinc"
uniform float doku = 1.0;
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
void fragment() {
	float dk = sin(ham.y * 520.0) * sin((ham.x + ham.z) * 520.0) * 0.07 + (hh(floor(ham * 46.0)) - 0.5) * 0.1;
	vec3 rk = renk_ac(COLOR.rgb);
	rk = mix(rk, sqrt(rk) * 0.42, 0.26);  // koyu kumaş ve deri simsiyah kalmasın
	ALBEDO = rk * (0.97 + dk * doku);
	RIM = 0.35;
	RIM_TINT = 0.6;
	ROUGHNESS = 0.86;
	SPECULAR = 0.3;
}
