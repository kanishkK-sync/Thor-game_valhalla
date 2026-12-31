shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D aggregate : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D wear : filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 q=p.xz/3.;
	vec3 tar=texture(aggregate,q).rgb;
	float broad=texture(wear,p.zx*.073).r;
	float porous=texture(wear,q).r;
	float lane=abs(mod(abs(p.x)+.55,3.5)-1.75);
	float wheel=smoothstep(.14,.56,abs(lane-.88));
	float damp=smoothstep(.7,.92,1.-broad*.6-porous*.4);
	ALBEDO=clamp(tar*.59,vec3(.016),vec3(.19))*vec3(.95,1.,1.04)*(.72+.32*broad+.13*wheel-.21*damp);
	ROUGHNESS=clamp(.44+.32*porous+.085*wheel-.24*damp,.37,.92);
	SPECULAR=.32;
	NORMAL_MAP=texture(relief,q).rgb;
	NORMAL_MAP_DEPTH=.67;
}
