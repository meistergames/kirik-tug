shader_type spatial;
render_mode cull_disabled;
uniform sampler2D doku : source_color, filter_linear_mipmap;
uniform vec4 renk : source_color = vec4(1.0);
uniform float esik = 0.0;
uniform float bol = 1.0;
varying float ust;
varying vec3 yer;
void vertex() {
	ust = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	yer = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 c = texture(doku, UV) * renk;
	if (esik > 0.0 && c.a < esik) discard;
	float g = sin(yer.x * 2.3 + yer.z * 1.7) * sin(yer.z * 3.1 - yer.y * 2.0) * 0.14;
	float k = smoothstep(0.18, 0.62, ust + g) * bol;
	ALBEDO = mix(c.rgb, vec3(0.56, 0.60, 0.68), k);
	ROUGHNESS = 1.0;
	SPECULAR = 0.2;
}
