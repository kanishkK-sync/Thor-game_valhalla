shader_type sky;
render_mode use_half_res_pass;
uniform float storm_charge : hint_range(0.0, 1.0) = 0.5;
uniform float lightning_flash : hint_range(0.0, 2.0) = 0.0;
uniform vec3 lightning_direction = vec3(0.5,0.2,-0.8);

float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1,0)), f.x),
		mix(hash21(i + vec2(0,1)), hash21(i + vec2(1,1)), f.x), f.y);
}
float fbm(vec2 p) {
	float sum = 0.0;
	float weight = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += noise2(p) * weight;
		p = mat2(vec2(1.6,1.2), vec2(-1.2,1.6)) * p + 13.4;
		weight *= 0.5;
	}
	return sum;
}
void sky() {
	if (AT_HALF_RES_PASS || AT_CUBEMAP_PASS) {
		vec2 p = EYEDIR.xz / (abs(EYEDIR.y) + 0.28) * 2.2;
		vec2 wind = vec2(TIME * 0.018, TIME * 0.007);
		float low = fbm(p + wind);
		float high = fbm(p * 2.3 - wind * 1.6 + low * 1.5);
		float cover = smoothstep(0.22, 0.8, low * 0.7 + high * 0.3 + storm_charge * 0.18);
		float horizon = pow(1.0 - abs(EYEDIR.y), 5.0);
		vec3 base = mix(vec3(0.035,0.065,0.12), vec3(0.24,0.32,0.38), horizon);
		vec3 clouds = mix(vec3(0.22,0.28,0.34), vec3(0.018,0.027,0.05), cover);
		clouds *= 1.0 - storm_charge * 0.45;
		COLOR = mix(base, clouds, smoothstep(0.12,0.6,cover));
		float distant_flash = 0.15 + pow(max(dot(EYEDIR,normalize(lightning_direction)),0.0),12.0);
		COLOR += vec3(0.32,0.48,0.72) * lightning_flash * cover * (0.35 + high) * distant_flash;
		ALPHA = 1.0;
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
}
