shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float s(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(n(i), n(i + vec2(1, 0)), f.x), mix(n(i + vec2(0, 1)), n(i + 1.0), f.x), f.y); }
void fragment() {
	vec2 u = vec2(UV.x * 3.0, UV.y * 1.6 - TIME * 0.8);
	float a = s(u * 2.0) * 0.6 + s(u * 5.0 + 3.0) * 0.4, k = abs(UV.x);
	ALBEDO = mix(vec3(0.05, 0.1, 0.11), vec3(0.5, 0.56, 0.55), smoothstep(0.66, 0.8, a) * 0.5 + smoothstep(0.62, 0.8, k + a * 0.15) * 0.25);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(s(u * 3.0) - 0.5, 0.0, s(u * 3.0 + 9.0) - 0.5, 0.0)).xyz * 0.35);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
	ALPHA = 0.8 * smoothstep(1.0, 0.72, k);
}
