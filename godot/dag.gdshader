shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 sis : source_color;
uniform vec3 ufuk : source_color;
varying float boy;
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float s(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(n(i), n(i + vec2(1, 0)), f.x), mix(n(i + vec2(0, 1)), n(i + 1.0), f.x), f.y); }
void vertex() { boy = VERTEX.y; }
void fragment() {
	float kat = UV.x, y = boy / 90.0;
	vec3 hava = mix(sis, ufuk, 0.55);
	float g = s(vec2(UV2.x * 1.3, boy * 0.1)) * 0.55 + s(vec2(UV2.x * 3.3, boy * 0.26)) * 0.45;
	vec3 tas = hava * mix(vec3(0.70, 0.74, 0.84), vec3(0.56, 0.62, 0.70), kat) * (0.9 + g * 0.2);
	float kar = smoothstep(0.0, 0.22, y - 0.55 + (g - 0.5) * 0.45) * (1.0 - kat);
	tas = mix(tas, hava * 1.06, kar * 0.7);
	ALBEDO = mix(tas, hava, clamp(0.8 - y * mix(0.9, 1.7, kat), 0.12, 0.8));
}
