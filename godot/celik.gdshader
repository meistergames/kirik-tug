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
void fragment() {
	ALBEDO = renk_ac(COLOR.rgb);
	ROUGHNESS = 0.36;
	METALLIC = 0.82;
}
