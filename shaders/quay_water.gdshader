shader_type spatial;
uniform float chop = 1.;
varying vec3 world;
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=sin(world.x*.39+TIME)*.08+sin(world.z*.53+TIME*.8)*.09;
}
void fragment() {
	vec2 p=world.xz;
	vec2 wind=vec2(sin(p.x*1.7+p.y+TIME),cos(p.y*4.1+sin(p.x*2.3+TIME)+TIME));
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(wind.x,0.,wind.y)*.087*chop);
	ALBEDO=vec3(.012,.065,.097);
	METALLIC=.36;
	ROUGHNESS=.18;
}
