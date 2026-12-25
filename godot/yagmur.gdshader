shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
varying float yk;
void vertex() {
	vec3 k = CAMERA_POSITION_WORLD, b = vec3(22.0, 15.0, 22.0);
	vec3 p = INSTANCE_CUSTOM.xyz * b * 7.0;
	p.y -= TIME * (19.0 + INSTANCE_CUSTOM.w * 5.0);
	p.x += TIME * 1.6;
	p = mod(p - k, b) - b * 0.5 + k;
	vec3 y = normalize(vec3(0.08, -1.0, 0.0)), x = normalize(cross(y, k - p));
	yk = smoothstep(1.2, 4.0, distance(k, p));
	VERTEX = p + x * VERTEX.x * 0.011 + y * VERTEX.y * 0.62;
}
void fragment() { ALBEDO = vec3(0.62, 0.7, 0.88); ALPHA = 0.26 * yk; }
