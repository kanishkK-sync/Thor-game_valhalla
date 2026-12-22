shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, particle_trails;
uniform vec4 bolt_color : source_color = vec4(0.08,0.6,1.0,1.0);
uniform float energy = 4.0;
uniform float fade = 1.0;
void fragment() {
	float y = UV.y;
	float phase = TIME*19.0;
	float offset = sin(y*34.0+phase)*0.075 + sin(y*63.0-phase*1.3)*0.035;
	float d = abs(UV.x-0.5-offset);
	float footprint = max(fwidth(UV.x),0.003);
	float core = 1.0-smoothstep(0.018,0.045+footprint,d);
	float halo = exp(-d*d*38.0);
	float ends = smoothstep(0.0,0.035,y)*smoothstep(0.0,0.035,1.0-y);
	ALBEDO = mix(bolt_color.rgb,vec3(0.92,0.97,1.0),core)*energy;
	ALPHA = (core*0.7+halo*0.30)*ends*fade;
}
