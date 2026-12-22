shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float fade = 1.0;
void fragment() {
	vec2 p = UV*2.0-1.0;
	float r = length(p);
	float angle = atan(p.y,p.x);
	float irregular = sin(angle*11.0)*0.005+sin(angle*21.0)*0.003;
	float d = abs(r-0.91-irregular);
	float width = max(0.006,fwidth(r));
	float crest = exp(-d/width);
	float scatter = exp(-d*42.0)*0.22;
	ALBEDO = mix(vec3(0.16,0.48,0.66),vec3(0.74,0.93,1.0),crest)*1.8;
	ALPHA = (crest+scatter)*fade*(0.65+0.35*sin(angle*5.0+0.45));
}
