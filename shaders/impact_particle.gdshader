shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform bool metal = false;
uniform bool ember = false;
void fragment(){
	vec2 p = UV*2.0-1.0;
	float taper = max(0.1,1.0-p.y*p.y);
	float d = p.x*p.x/(taper*taper)+p.y*p.y;
	float envelope = 1.0-smoothstep(0.15,1.0,d);
	vec3 tint = ember ? vec3(0.8,0.23,0.055) : mix(vec3(0.17,0.63,1.0),vec3(0.9,0.96,1.0),envelope);
	if(metal){tint = mix(vec3(.95,.26,.05),vec3(1.,.8,.45),envelope);}
	ALBEDO = tint*(ember ? 1.2 : 2.3);
	ALPHA = envelope*COLOR.a;
}
