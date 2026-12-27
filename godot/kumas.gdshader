shader_type spatial;
render_mode cull_disabled;
#include "res://kalabalik.gdshaderinc"
uniform float doku = 1.0;
uniform vec2 konusan = vec2(9999.0);  // konuşanın yeri
uniform float agiz = 0.0;
varying flat float kirp;
global uniform float islak;
const float BAS = 1.5687;
void vertex() {
	ham = VERTEX;
	kirp = step(0.968, fract(TIME * 0.27 + fract(float(INSTANCE_ID) * 0.618)));
	if (agiz > 0.0 && ham.y > BAS - 0.12 && distance(MODEL_MATRIX[3].xz, konusan) < 0.35 && ham.z > 0.02) {  // çene iner
		VERTEX.y -= agiz * 0.0125 * smoothstep(BAS + 0.0475, BAS + 0.0445, ham.y) * (1.0 - 0.75 * smoothstep(0.018, 0.06, abs(ham.x))) * smoothstep(0.02, 0.07, ham.z);
	}
	mat4 m = poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.x);
	if (INSTANCE_CUSTOM.z < 0.98) { m = m * INSTANCE_CUSTOM.z + poz(CUSTOM0, CUSTOM1, INSTANCE_CUSTOM.y) * (1.0 - INSTANCE_CUSTOM.z); }
	VERTEX = (m * vec4(VERTEX, 1.0)).xyz;
	NORMAL = normalize(mat3(m) * NORMAL);
	// at üstünde belden yukarısı nişana döner
	if (abs(INSTANCE_CUSTOM.w) > 0.01) {
		float u = INSTANCE_CUSTOM.w * COLOR.a, c = cos(u), s = sin(u);
		mat3 d = mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
		VERTEX = d * (VERTEX + vec3(0.0, 0.0, 0.31)) - vec3(0.0, 0.0, 0.31);
		NORMAL = d * NORMAL;
	}
}
float hh(vec3 p) { return fract(sin(dot(p, vec3(12.9, 78.2, 37.7))) * 43758.5); }
void fragment() {
	float dk = sin(ham.y * 520.0) * sin((ham.x + ham.z) * 520.0) * 0.07 + (hh(floor(ham * 46.0)) - 0.5) * 0.1;
	vec3 rk = renk_ac(COLOR.rgb);
	rk = mix(rk, sqrt(rk) * 0.42, 0.26);  // koyu kumaş ve deri simsiyah kalmasın
	float yz = smoothstep(BAS - 0.06, BAS - 0.02, ham.y) * step(length(vec2(ham.x / 0.1, (ham.z - 0.0) / 0.14)), 1.0);  // baş: dokuma izi yok
	ALBEDO = rk * (0.97 + dk * doku * (1.0 - 0.85 * yz));
	if (kirp > 0.5 && ham.z > 0.06 && abs(abs(ham.x) - 0.0315) < 0.0168 && abs(ham.y - BAS - 0.1265) < 0.0125) {
		ALBEDO = vec3(0.36, 0.19, 0.11);
	}
	// kullanılmış deri ve kumaş: eteklerde çamur, sırtta aşınma; yağmurda ıslanır
	float leke = hh(floor(ham * 19.0)) * 0.5 + hh(floor(ham * 41.0)) * 0.5;
	float cam = smoothstep(0.52, 0.06, ham.y + (leke - 0.5) * 0.30) * (0.45 + 0.4 * islak);
	ALBEDO = mix(ALBEDO, vec3(0.075, 0.052, 0.036), cam);
	ALBEDO *= mix(1.0, 0.84, islak * (1.0 - yz * 0.5));
	RIM = 0.35;
	RIM_TINT = 0.6;
	ROUGHNESS = mix(0.86, 0.46, islak);
	SPECULAR = mix(0.3, 0.5, islak);
}
