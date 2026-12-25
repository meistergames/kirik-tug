shader_type sky;
uniform vec3 a : source_color;
uniform vec3 b : source_color;
uniform vec3 g : source_color;
uniform vec3 d;
float n(vec2 p) { return fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5); }
float s(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(n(i), n(i + vec2(1, 0)), f.x), mix(n(i + vec2(0, 1)), n(i + 1.0), f.x), f.y); }
void sky() {
	vec3 q = EYEDIR; float h = max(q.y, 0.0);
	vec3 c = mix(a, b, pow(h, 0.55)); float t = max(dot(q, normalize(d)), 0.0);
	c += g * (pow(t, 8.0) * 0.35 + pow(t, 60.0) * 0.5 + (AT_CUBEMAP_PASS ? 0.0 : smoothstep(0.9985, 0.9992, t) * 2.5));
	vec2 p = q.xz / (h + 0.12) * 1.6; float k = s(p) * 0.55 + s(p * 2.3) * 0.3 + s(p * 5.0) * 0.15;
	c = mix(c, mix(a * 1.15, g, 0.35) + 0.04, smoothstep(0.5, 0.85, k) * smoothstep(0.02, 0.25, h) * 0.55);
	COLOR = c;
}
