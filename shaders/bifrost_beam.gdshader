shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform float power = 1.0;
uniform float layer = 0.0;

void fragment() {
	float phase = UV.x * 6.283185 + UV.y * (2.0 + layer) + TIME * 2.3;
	vec3 spectrum = 0.55 + 0.45 * cos(phase * 3.0 + vec3(0.0, 2.1, 4.2));
	float filaments = pow(max(0.0, cos(phase * 19.0 + sin(UV.y * 18.0 - TIME * 22.0))), 9.0);
	vec3 tint = mix(vec3(0.18,0.85,1.0), vec3(1.0,0.58,0.12), layer * 0.5);
	ALBEDO = mix(tint, spectrum, layer * 0.32) * (.82 + 1.8 * filaments);
	float near_fade = smoothstep(1.5, 5.5, -VERTEX.z);
	ALPHA = near_fade * power * (0.57 / (1.0 + layer * 2.9) + filaments * 0.23) * smoothstep(0.0,0.4,UV.y);
}
