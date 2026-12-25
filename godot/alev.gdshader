shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float s(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(n(i), n(i + vec2(1, 0)), f.x), mix(n(i + vec2(0, 1)), n(i + 1.0), f.x), f.y); }
void vertex() { // yalnız dik eksende kameraya döner
	vec3 y = normalize(vec3(CAMERA_POSITION_WORLD.x - MODEL_MATRIX[3].x, 0.0, CAMERA_POSITION_WORLD.z - MODEL_MATRIX[3].z));
	mat4 m = mat4(vec4(cross(vec3(0, 1, 0), y), 0.0), vec4(0, 1, 0, 0), vec4(y, 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * m;
}
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float g = s(vec2(u.x * 2.6, u.y * 2.8 - TIME * 2.3)) * 0.6 + s(vec2(u.x * 5.5 + 7.0, u.y * 6.0 - TIME * 4.2)) * 0.4;
	float e = 0.62 * (1.0 - u.y * 0.85) * smoothstep(0.0, 0.12, u.y + 0.04);
	float a = smoothstep(0.0, 0.42, e - abs(u.x + (g - 0.5) * 0.7 * u.y) + (g - 0.55) * 0.55);
	a *= smoothstep(1.0, 0.55, u.y);
	ALBEDO = mix(vec3(1.0, 0.2, 0.03), vec3(1.0, 0.8, 0.35), smoothstep(0.25, 0.95, a)) * a * 1.7;
}
