shader_type spatial;
varying vec3 world;
float hash(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p=world.xz;
	float fade=1.-smoothstep(16.,72.,distance(world,CAMERA_POSITION_WORLD));
	vec2 grid=p/vec2(1.25,2.5);
	vec2 border=abs(fract(grid)-.5);
	float joint=smoothstep(.486,.498,max(border.x,border.y))*fade;
	float tone=hash(floor(grid));
	float grain=(hash(floor(p*92.))-.5)*fade;
	float wear=sin(p.x*6.+p.y*.73+sin(p.y*2.1))*.03;
	ALBEDO=vec3(.107,.127,.14)*(.78+.2*tone+grain*.34+wear-.41*joint);
	ROUGHNESS=.54+.18*tone-.08*grain+.11*joint;
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(grain,0.,wear)*.12);
}
