shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float hash(vec2 uv){
	vec3 a=fract(uv.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void fragment(){
	vec3 pigment=COLOR.rgb;
	vec2 uv=vec2(abs(n.x)>.7?p.z:p.x,p.y);
	float window=step(pigment.r*2.,pigment.b)*step(pigment.g*1.34,pigment.b);
	float fixture=step(.97,pigment.r);
	float gold=step(.49,pigment.r)*(1.-step(.14,pigment.b));
	float fleck=(hash(floor(uv*128.))-.5)*(1.-smoothstep(.014,.046,length(fwidth(uv))));
	vec2 cell=floor(uv/vec2(2.6,3.6));
	float lamp=hash(cell);
	vec3 incident=normalize(p-CAMERA_POSITION_WORLD);
	vec2 inside=uv+incident.zy*.53;
	float drape=step(.13,fract(inside.x*.78))*.81+.19;
	float slats=smoothstep(.63,.64,fract(inside.y/3.6))*(1.-smoothstep(.3,.55,length(fwidth(uv))));
	vec3 room=vec3(.11,.085,.055)*slats*drape*(.25+.75*lamp);
	vec3 tint=mix(vec3(.016,.026,.029),vec3(.04,.109,.144),lamp);
	ALBEDO=mix(pigment*(.88+.128*fleck),tint+room,window);
	ROUGHNESS=mix(.65-.32*gold+.091*fleck,.19+.063*lamp,window);
	METALLIC=.05+.51*window+.68*gold;
	EMISSION=fixture*vec3(1.,.59,.26)*1.6+window*step(.78,lamp)*drape*vec3(.192,.105,.039);
}
