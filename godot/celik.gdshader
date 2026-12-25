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
void fragment() {
	ALBEDO = renk_ac(COLOR.rgb);
	ROUGHNESS = 0.36;
	METALLIC = 0.82;
}
