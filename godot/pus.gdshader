shader_type spatial;
// Ağaçların arasında gezen pus: yağmur gibi kamerayla gelir, yakında ve uzakta erir
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D bulut : filter_linear_mipmap, repeat_enable;
uniform sampler2D yuk : filter_linear, repeat_disable;
uniform vec3 renk : source_color;
uniform float bol = 0.5;
varying float g;
varying vec2 k;
void vertex() {
	vec2 c = CAMERA_POSITION_WORLD.xz, b = vec2(110.0);
	vec2 p = INSTANCE_CUSTOM.xy * b + vec2(TIME * 0.45, TIME * 0.2) * (0.6 + INSTANCE_CUSTOM.z);
	p = mod(p - c, b) - b * 0.5 + c;
	float u = distance(c, p);
	g = smoothstep(13.0, 26.0, u) * smoothstep(54.0, 40.0, u);
	vec2 t = (p / 240.0 + 0.5);
	vec3 o = vec3(p.x, textureLod(yuk, t, 0.0).r + 1.1, p.y);
	vec3 y = normalize(vec3(c.x - p.x, 0.0, c.y - p.y)), x = vec3(y.z, 0.0, -y.x);
	k = INSTANCE_CUSTOM.zw * 3.0;
	VERTEX = g < 0.01 ? vec3(0.0, -500.0, 0.0) : o + x * VERTEX.x * 21.0 + vec3(0.0, VERTEX.y * 4.6, 0.0);
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float m = texture(bulut, UV * vec2(0.34, 0.11) + k + TIME * 0.004).r * 0.7 + texture(bulut, UV * vec2(0.6, 0.2) - k).g * 0.3;
	ALBEDO = renk;
	ALPHA = clamp((1.0 - q.x * q.x) * smoothstep(1.0, 0.1, abs(q.y)) * smoothstep(0.25, 0.8, m) * g * bol, 0.0, 1.0);
}
