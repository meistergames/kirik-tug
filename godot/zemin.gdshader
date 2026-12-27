shader_type spatial;
// Zemin: ot, toprak ve kar bir arada; eğimli yüzey, ıslaklık ve su birikintisi
uniform sampler2D ren : filter_linear_mipmap_anisotropic, repeat_enable;   // toprak, ot, kar, yükseklik
uniform sampler2D egim : filter_linear_mipmap, repeat_enable;              // toprak eğimi, ot eğimi
uniform float kar = 0.0;
uniform float kuru = 0.0;   // bozkır: ot yerine çatlak toprak
global uniform float islak;
varying vec3 yer;
varying vec3 wn;
void vertex() {
	yer = VERTEX;
	wn = NORMAL;
}
vec3 ac(vec3 c) { return pow(c, vec3(2.2)); }
vec2 halka(vec2 p, float z) {  // damla halkası
	vec2 i = floor(p), f = fract(p) - 0.5;
	float r = fract(sin(dot(i, vec2(12.9, 78.2))) * 43758.5), w = fract(z + r), l = length(f - (vec2(r, fract(r * 7.3)) - 0.5) * 0.4);
	return normalize(f + 0.001) * sin((l - w * 0.45) * 44.0) * smoothstep(0.07, 0.0, abs(l - w * 0.45)) * (1.0 - w);
}
void fragment() {
	vec2 u = yer.xz * 0.23;
	vec4 r = texture(ren, u), b = texture(ren, yer.xz * 0.037 + 0.37);
	vec4 e = texture(egim, u) * 2.0 - 1.0;
	float iz = smoothstep(0.30, 0.62, COLOR.a + (r.a - 0.5) * 0.62 + (b.a - 0.5) * 0.35);  // yol kenarı dokuyla karışır
	iz = max(iz, kuru * 0.85);
	float dik = smoothstep(0.93, 0.78, wn.y);
	float par = mix(mix(r.g, r.r, iz), mix(r.b, r.r * 0.9, iz * 0.6), kar);
	vec3 c = ac(COLOR.rgb) * (0.50 + par * 1.20) * (1.0 + iz * 0.35 * (1.0 - kar)) * (0.80 + b.g * 0.18 + b.a * 0.26);
	c *= mix(vec3(1.0), mix(vec3(0.86, 0.95, 0.80), vec3(1.12, 1.04, 0.86), b.r), (1.0 - iz) * (1.0 - kar) * 0.8);
	vec2 k = mix(e.zw * 0.85, e.xy, max(iz, kar * 0.35)) * mix(1.0, 0.45, kar * (1.0 - iz));
	float puruz = mix(0.96, 0.72, kar);
	float isl = islak * (1.0 - kar);
	float su = 0.0;
	if (isl > 0.01) {
		float nem = isl * mix(0.55, 1.0, iz);
		c *= mix(1.0, 0.66, nem);
		puruz = mix(puruz, 0.42 + r.r * 0.22, nem);
		su = smoothstep(0.0, 0.10, isl * 0.52 - (r.a * 0.40 + b.a * 0.62) + iz * 0.10) * smoothstep(0.965, 0.99, wn.y);
		if (su > 0.01) {
			vec2 dm = halka(yer.xz * 1.9, TIME * 0.9) + halka(yer.xz * 2.7 + 5.3, TIME * 1.15 + 0.4);
			k = mix(k, dm * 0.16, su);
			c = mix(c, c * 0.6, su);
			puruz = mix(puruz, 0.06, su);
		}
	}
	vec3 n = normalize(wn + vec3(k.x, 0.0, k.y) * 0.85);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c * mix(1.0, 0.86, dik);
	ROUGHNESS = puruz;
	SPECULAR = mix(0.22, 0.55, max(isl * 0.8, su));
}
