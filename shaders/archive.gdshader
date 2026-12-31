shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform bool stone = false;
varying vec3 p;
varying vec3 n;
void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	n = MODEL_NORMAL_MATRIX * NORMAL;
}
float grain(vec2 uv) {
	vec3 a = fract(vec3(uv.xyx)*vec3(.1031,.103,.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void fragment(){
	vec2 uv = vec2(abs(n.x)>.5 ? p.z : p.x,p.y);
	float softness = smoothstep(.005,.06,length(fwidth(uv)));
	if (stone) {
		vec2 cell = uv*vec2(.7,1.56);
		float seam = smoothstep(.0,.02+fwidth(cell.y),abs(fract(cell.y)-.5));
		float grit = grain(floor(uv*vec2(61.,177.)));
		float wash = .74+.17*grain(floor(cell+vec2(0.,.5)))+.14*(grit-.5)*(1.-softness);
		float wet = 1.-smoothstep(.07,.63,p.y);
		ALBEDO = vec3(.67,.52,.37)*wash*mix(.62,1.,seam)*mix(1.,.52,wet);
		ROUGHNESS = mix(.66,.32,wet);
	} else {
		float bay = floor((p.z+23.)/3.6);
		float dim = grain(vec2(bay,floor(p.y/3.86)));
		float shade = smoothstep(.04,.45,fract((p.y-1.59)/3.86));
		float rib = .5+.5*cos(uv.x*108.);
		float sheen = mix(rib,.5,softness);
		ALBEDO = mix(vec3(.008,.027,.039),vec3(.044,.126,.15),shade*dim);
		ROUGHNESS = .22+.075*sheen;
		METALLIC = .47;
		EMISSION = vec3(.35,.154,.046)*step(.72,dim)*shade*(.46+.31*sheen);
	}
}
