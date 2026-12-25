shader_type spatial;
render_mode cull_disabled;
#include "res://kalabalik.gdshaderinc"
void vertex() {
	ham = VERTEX;
	mat4 m = poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.x);
	if (INSTANCE_CUSTOM.z < 0.98) { m = m * INSTANCE_CUSTOM.z + poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.y) * (1.0 - INSTANCE_CUSTOM.z); }
	VERTEX = (m * vec4(VERTEX, 1.0)).xyz;
	NORMAL = normalize(mat3(m) * NORMAL);
}
float hh(vec3 p) { return fract(sin(dot(p, vec3(12.9, 78.2, 37.7))) * 43758.5); }
void fragment() {
	float dk = sin(ham.y * 520.0) * sin((ham.x + ham.z) * 520.0) * 0.07 + (hh(floor(ham * 46.0)) - 0.5) * 0.1;
	ALBEDO = renk_ac(COLOR.rgb) * (0.97 + dk);
	ROUGHNESS = 0.86;
	SPECULAR = 0.3;
}
