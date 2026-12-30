shader_type sky;
// Static radiance for the dry interval after a shower. Fog uses the same horizon hue.
float hash(vec2 p) {
	vec3 a = fract(p.xyx*vec3(.1031,.103,.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float noise(vec2 p) {
	vec2 f=fract(p),i=floor(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky() {
	vec3 ray=EYEDIR;
	float h=max(.0,ray.y);
	float sun=clamp(dot(ray,normalize(vec3(-.48,.28,-.84))),0.,1.);
	vec3 horizon=mix(vec3(.26,.43,.74),vec3(1.55,.53,.21),pow(sun,5.));
	vec3 air=mix(horizon,vec3(.016,.075,.198),pow(smoothstep(0.,.63,h),.53));
	vec2 q=ray.xz/(h+.085)*vec2(1.4,3.8);
	float n=noise(q)*.5+noise(q*2.18)*.27+noise(q*5.07)*.15+noise(q*11.3)*.08;
	float layer=smoothstep(.43,.76,n)*smoothstep(.0,.14,h);
	vec3 cloud=mix(vec3(.136,.195,.373),vec3(1.03,.49,.29),pow(sun,6.))*(1.25-.56*n);
	COLOR=mix(air,cloud,layer)+vec3(1.,.65,.36)*(.78*pow(sun,32.)+2.8*pow(sun,610.)+9.*smoothstep(.99984,.99991,sun))*(1.-layer*.8);
}
