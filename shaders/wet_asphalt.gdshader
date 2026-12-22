shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color;
uniform float puddle_coverage = 0.47;
// SSR cannot resolve transparent additive shafts. Mirror their vertical axes analytically.
uniform vec4 shafts[8];
varying vec3 world;
float hash(vec2 p) {
	vec3 a = fract(p.xyx * vec3(.1031,.103,.0973));
	a += dot(a,a.yzx + 33.33);
	return fract((a.x+a.y)*a.z);
}
float noise2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f *= f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.0),f.x),f.y);
}
vec2 rain(vec2 p) {
	vec2 cell = floor(p);
	float seed = hash(cell);
	vec2 v = fract(p)-.5 + (vec2(seed,hash(cell+29.0))-.5)*.36;
	float t = fract(TIME*1.35+seed*13.0);
	float r = length(v);
	float wave = r-.32*t;
	return v/max(.01,r)*sin(wave*115.0)*exp(-abs(wave)*32.0)*(1.0-t)*smoothstep(0.0,.08,t);
}
void vertex(){world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec2 p = world.xz;
	float footprint = length(fwidth(p));
	float pool = .55*noise2(p*.24+noise2(p*.56))+.27*noise2(p*.09)+.13*noise2(p*1.7)+.05*noise2(p*6.0);
	float water = smoothstep(.92-puddle_coverage,1.08-puddle_coverage,pool);
	float grain = (noise2(p*67.0)-.5)*(1.0-smoothstep(.006,.04,footprint));
	float chips = noise2(p*11.0)-.5;
	vec2 stone = vec2(grain, chips)*.23;
	vec2 ripples = (rain(p*1.7)+rain(p*2.1+9.0))*.045*(1.0-smoothstep(.02,.12,footprint));
	vec2 slope = mix(stone,ripples+stone*.055,water);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(slope.x,0,slope.y));
	ROUGHNESS = mix(.68,.06,water);
	ALBEDO = base_color.rgb*(.95+grain*.65+chips*.32)*mix(1.0,.43,water);
	SPECULAR = mix(.36,.57,water);
	vec3 ray = reflect(normalize(world-CAMERA_POSITION_WORLD), normalize(vec3(slope.x,1,slope.y)));
	vec3 glint = vec3(0.0);
	for(int i=0;i<8;i++){
		vec4 s = shafts[i];
		if(abs(s.w)<.001){continue;}
		vec2 delta = s.xz-p;
		float d = dot(ray.xz,delta)/max(dot(ray.xz,ray.xz),.001);
		float height = world.y+d*ray.y-s.y;
		float width = (i<3 ? .16 : .95)+max(d,0.0)*.014;
		float a = length(delta-d*ray.xz)/width;
		vec3 tint = s.w<0.0 ? vec3(1,.025,.05) : vec3(.26,.75,1);
		glint += tint*abs(s.w)*exp(-a*a)*smoothstep(-.25,.25,height)*step(0.0,d)/(1.0+abs(d)*.05);
	}
	EMISSION = glint*water*.6;
}
