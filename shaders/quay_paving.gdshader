shader_type spatial;
uniform sampler2D concrete : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D trowel : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D porosity : filter_linear_mipmap_anisotropic;
varying vec3 p;
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz; }
float hash(vec2 uv) {
	vec3 a = fract(uv.xyx*vec3(.1031,.103,.0973));
	return fract((a.x+a.y)*a.z*41.76);
}
float value_noise(vec2 v){
	vec2 i = floor(v);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),
		mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 uv = p.xz/vec2(.76,1.14);
	uv.y += .5*mod(floor(uv.x),2.);
	vec2 line = abs(fract(uv+.5)-.5);
	float joint = smoothstep(.003,.011+min(.04,fwidth(uv.y)),min(line.x,line.y));
	float grain = hash(floor(p.xz*167.))*(1.-smoothstep(.004,.021,length(fwidth(p.xz))));
	float water = smoothstep(.41,.84,value_noise(p.xz*.61+31.)*.68+value_noise(p.xz*2.7)*.22+.1*value_noise(p.xz*13.)) * smoothstep(-14.,-9.,p.x);
	float inset = 1.-smoothstep(.009,.022+fwidth(p.x),abs(abs(p.x+10.)-.095));
	float shadow = smoothstep(-13.15,-11.9,-abs(p.x));
	if(p.x<0. && abs(p.z+23.)<3.8) shadow = smoothstep(-16.8,-14.8,p.x);
	if(abs(p.x)>180.){
		vec2 kerb=vec2(abs(mod(abs(p.x)-180.+72.,144.)-72.)-8.,abs(mod(p.z,108.)-54.)-6.5);
		float curb=min(kerb.x,kerb.y);
		shadow=1.-smoothstep(5.,10.4,curb);
		inset=1.-smoothstep(.028,.052+fwidth(curb),abs(curb-.85));
	}
	vec3 slate = vec3(.19,.19,.18)*(.82+hash(floor(uv))*.31+.09*grain);
	vec2 sample_uv=p.xz*.45;
	slate*=mix(vec3(.47),texture(concrete,sample_uv).rgb*2.,.76);
	NORMAL_MAP=texture(trowel,sample_uv).rgb;
	NORMAL_MAP_DEPTH=.61;
	ALBEDO = mix(slate,vec3(.54,.25,.074),inset)*(.42+.58*joint)*(.63+.37*shadow)*(1.-.32*water);
	ROUGHNESS = mix(.52+.24*texture(porosity,sample_uv).r,.39,water)*(.85+.15*joint);
	METALLIC = .04+.59*inset;
}
